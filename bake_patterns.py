"""Build ForceField clips with Python 3.14 and NumPy. One Zstd frame per sample."""
from pathlib import Path
from compression import zstd
import struct
import numpy as np

OUT = Path(__file__).resolve().parent / 'patterns'
OUT.mkdir(exist_ok=True)
N = 101
W,H = 480,576
X = ((np.arange(W,dtype='f')+.5)/96-2.5)*.86
Y = (2.5-(np.arange(H,dtype='f')[:,None]+.5)/96)*.86+1.2
R = np.hypot(X,Y-1.2)
seed = 718
grid = np.empty(48**3,dtype='f')
for i in range(grid.size):
    seed = (1664525*seed+1013904223)%2**32
    grid[i] = seed/2**32

def noise(x,y,z):
    i,j = np.floor(x).astype('i'),np.floor(y).astype('i')
    u,v = x-i.astype('f'),y-j.astype('f')
    u,v = u*u*(3-2*u),v*v*(3-2*v)
    idx = ((i+24)%47)+48*((j+24)%47)+2304*((z+24)%47)
    return (1-v)*((1-u)*grid[idx]+u*grid[idx+1])+v*((1-u)*grid[idx+48]+u*grid[idx+49])

def field(x,y,z=0):
    return sum((8//s)*noise(x*s,y*s,z*s) for s in (1,2,4,8))/15

def line(a,k):
    # Limit broad cloudy patches and keep steep slopes legible at distance.
    dy,dx = np.gradient(a)
    width = np.clip(.92*np.hypot(dx,dy),k*.24,k*1.65)
    return np.exp(-(np.sin(a*.5)/width)**2)

def render(name,ph):
    u,v = .35*np.sin(ph),.35*np.cos(ph)
    if name=='contour':
        return line(field(X*.9+u,Y*.9+v)*44-3*ph,.2)
    if name=='open':
        return line(field(X*.6+u,Y*.6+v)*24-2*ph,.13)
    if name=='rising':
        return line(field(X*1.5+u*.5,Y*.45+v*.5)*40+3*Y-3*ph,.18)
    if name=='double':
        return (line(field(X*.8+u,Y*.8+v)*30-2*ph,.13)
                +.45*line(field(X*.8+5-u,Y*.8+5-v,5)*30+2*ph,.13))
    if name=='radial':
        return line(R*4+field(X*1.1+u,Y*1.1+v)*22-3*ph,.18)
    return line(field(X*.9+u*.4,Y*.9+v*.4)*44,.18)*(.25+np.exp(-(np.sin(.8*Y-ph)/.3)**2))

for name in ['contour','open','rising','double','radial','sweep']:
    path=OUT/(name+'.ff')
    with path.open('wb') as f:
        f.write(struct.pack('<4sHHI',b'FF01',W,H,N))
        for frame in range(N):
            alpha=render(name,np.float32(frame*2*np.pi/N))
            rgba=np.empty((H,W,4),dtype='u1')
            rgba[:,:,:3]=255
            rgba[:,:,3]=np.rint(255*(np.rint(np.minimum(1,alpha)*30)/30)**.6)
            block=zstd.compress(rgba.tobytes(),level=5)
            f.write(struct.pack('<I',len(block)))
            f.write(block)
    print(name,path.stat().st_size,flush=True)
