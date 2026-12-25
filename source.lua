--[[

    esp-lib.lua
    A library for creating esp visuals in roblox using drawing.
    Provides functions to add boxes, health bars, names and distances to instances.
    Written by tul (@.lutyeh).

]]

-- // table
local options = ... or {}
local esplib = options.settings or (not options.isolated and getgenv().esplib)
if not esplib then
    esplib = {
        box = {
            enabled = true,
            type = "normal", -- normal, corner
            padding = 1.04,
            fill = Color3.new(1,1,1),
            outline = Color3.new(0,0,0),
        },
        healthbar = {
            enabled = true,
            fill = Color3.new(0,1,0),
            outline = Color3.new(0,0,0),
        },
        name = {
            enabled = true,
            fill = Color3.new(1,1,1),
            size = 13,
        },
        distance = {
            enabled = true,
            fill = Color3.new(1,1,1),
            size = 13,
        },
        tracer = {
            enabled = false,
            fill = Color3.new(1,1,1),
            outline = Color3.new(0,0,0),
            from = "mouse", -- mouse, head, top, bottom, center
        },
    }
    if not options.isolated then getgenv().esplib = esplib end
end

local espinstances = {}
local espfunctions = {}

-- // services
local run_service = game:GetService("RunService")
local players = game:GetService("Players")
local user_input_service = game:GetService("UserInputService")
local camera = workspace.CurrentCamera

-- // functions
-- Cache direct body parts; accessories/tools need not distort player bounds.
local bodycache = setmetatable({}, { __mode = "k" })
local signs = {
    Vector3.new(-1,-1,-1), Vector3.new(-1,-1,1),
    Vector3.new(-1,1,-1), Vector3.new(-1,1,1),
    Vector3.new(1,-1,-1), Vector3.new(1,-1,1),
    Vector3.new(1,1,-1), Vector3.new(1,1,1)
}
local function get_bounding_box(instance, profile)
    local esplib = profile or esplib
    local parts, root
    if instance:IsA("BasePart") then
        parts, root = { instance }, instance
    elseif instance:IsA("Model") then
        local cached = bodycache[instance]
        if not cached or os.clock() >= cached.nextScan then
            cached = { parts = {}, surfaces = {}, byName={}, joints={}, nextScan = os.clock() + 0.5 }
            for _, part in ipairs(instance:GetChildren()) do
                if part:IsA("BasePart") then
                    cached.byName[part.Name]=part
                    cached.parts[#cached.parts + 1] = part
                    table.insert(cached.surfaces,part)
                elseif part:IsA("Accessory") then
                    local handle = part:FindFirstChild("Handle")
                    if handle and handle:IsA("BasePart") then
                        table.insert(cached.surfaces,handle)
                        if not options.excludeAccessories then table.insert(cached.parts,handle) end
                    end
                end
            end
            bodycache[instance] = cached
        end
        parts = cached.parts
        root = instance:FindFirstChild("HumanoidRootPart") or instance.PrimaryPart or parts[1]
    end
    if not root or not root.Parent then return Vector2.zero, Vector2.zero, false end
    -- Project actual part corners. Empty corners of a combined 3D box
    -- can pull one side outward when the camera is close or off-axis.
    -- Transform each part once, then project its eight corners in camera space.
    local view=camera.ViewportSize
    local focal=view.Y/(2*math.tan(math.rad(camera.FieldOfView)*0.5))
    local eye=camera.CFrame
    local x0,y0,x1,y1=math.huge,math.huge,-math.huge,-math.huge
    for _,part in ipairs(parts) do
        if not part.Parent then continue end
        local frame=eye:ToObjectSpace(part.CFrame)
        local half=part.Size*0.5
        for _,sign in ipairs(signs) do
            local p=frame*(half*sign)
            if p.Z>=-0.1 then return Vector2.zero,Vector2.zero,false end
            local k=focal/-p.Z
            local x,y=p.X*k,-p.Y*k
            x0,y0=math.min(x0,x),math.min(y0,y)
            x1,y1=math.max(x1,x),math.max(y1,y)
        end
    end
    if x0==math.huge then return Vector2.zero,Vector2.zero,false end
    local min,max=view*0.5+Vector2.new(x0,y0),view*0.5+Vector2.new(x1,y1)
    local margin = (max - min) * (math.max(1, esplib.box.padding or 1) - 1) * 0.5
    local offset = esplib.offset or Vector2.zero
    min, max = min - margin + offset, max + margin + offset
    return min, max, max.X >= 0 and max.Y >= 0 and min.X <= view.X and min.Y <= view.Y
end

local rgb, vec, round = Color3.fromRGB, Vector2.new, math.round
local white, black = rgb(246,246,250), rgb(7,7,12)
local ui, window, keyConnection, renderKey
local style = {
    enabled = true, thickness=1, scale=100, alpha=100, armor=false, skeleton=false, visibleOnly=false, team = false, range = 0, font = "Pixel", stroke = true,
    gap = 4, leading = 2, barGap = 3, width = 2, dynamic = true,
    weapon = false, state = options.showSettings == true, display = false, units = "Meters",
    adaptive=true, material="Satin", rimStrength=75, accessories=true, boneColor=white, boneWidth=2, boneOutline=true,
    highlight = options.showSettings == true, opacity = 72, rim = true, shade = 0,
    accent = rgb(148,191,255), tint = rgb(107,158,247), weaponColor = white,
    flagColor = white, dead = false, flagSize = 11,
}
esplib.style = style
esplib.offset = esplib.offset or Vector2.zero
local teammates = {style=table.clone(style), offset=esplib.offset}
for _,key in ipairs({"box","healthbar","name","distance","tracer"}) do
    teammates[key] = table.clone(esplib[key])
end
esplib.teammates = teammates
local previewProfile = esplib
local fonts = {System = 0, UI = 1, Pixel = 2, Monospace = 3}
-- Keep registration separate from allocation. Hidden features cost no drawings
-- until first use. Sweep unused objects after a style change.
for _, feature in ipairs({"box","healthbar","name","distance","tracer"}) do
    espfunctions["add_" .. feature] = function(instance)
        if not instance then return end
        local data = espinstances[instance] or {objects = {}, frame = 0}
        espinstances[instance] = data
        data[feature] = true
    end
end

local function draw(data, key, kind, color, z, alpha)
    local entry = data.objects[key]
    if not entry then
        entry = {object = Drawing.new(kind)}
        data.objects[key] = entry
        entry.object.ZIndex = z
    end
    entry.frame = data.frame
    local object = entry.object
    local opacity=(alpha or 1)*data.profile.style.alpha/100
    if entry.color~=color then entry.color=color; object.Color=color end
    if entry.alpha~=opacity then entry.alpha=opacity; object.Transparency=opacity end
    if not entry.visible then entry.visible=true; object.Visible=true end
    return object,entry
end

local function sweep(data)
    for _,entry in pairs(data.objects) do
        if entry.visible and entry.frame~=data.frame then
            entry.visible=false
            entry.object.Visible=false
        end
    end
end

local function rect(data,key,pos,size,color,z,filled,thickness,alpha)
    local r,c=draw(data,key,"Square",color,z,alpha)
    if c.pos~=pos then c.pos=pos; r.Position=pos end
    if c.size~=size then c.size=size; r.Size=size end
    if c.filled~=filled then c.filled=filled; r.Filled=filled end
    if c.width~=thickness then c.width=thickness; r.Thickness=thickness end
end

local function line(data,key,a,b,color,width,z)
    local l,c=draw(data,key,"Line",color,z)
    if c.a~=a then c.a=a; l.From=a end
    if c.b~=b then c.b=b; l.To=b end
    if c.width~=width then c.width=width; l.Thickness=width end
end

local function label(data,key,value,color,size,x,y,above,left)
    local style=data.profile.style
    size=round(size*style.scale/100)
    local t,c=draw(data,key,"Text",color,6)
    if c.font~=style.font or c.size~=size or c.value~=value then
        c.font,c.size,c.value=style.font,size,value
        t.Font,t.Size,t.Text=fonts[style.font],size,value
        c.height=math.ceil(t.TextBounds.Y)
    end
    if c.stroke~=style.stroke or c.center~=not left then
        c.stroke,c.center=style.stroke,not left
        t.Center,t.Outline,t.OutlineColor=c.center,c.stroke,black
    end
    local h=c.height>0 and c.height or size
    if data.clipStart then
        local w = t.TextBounds.X
        local minX = data.clipStart.X + (left and 0 or w/2)
        local maxX = data.clipEnd.X - (left and w or w/2)
        x = round(math.clamp(x,minX,math.max(minX,maxX)))
        y = math.clamp(above and y-h or y,data.clipStart.Y,math.max(data.clipStart.Y,data.clipEnd.Y-h))
    elseif above then y-=h end
    if c.x~=x or c.y~=y then c.x,c.y=x,y; t.Position=vec(x,y) end
    return h
end

local function box(data, a, b)
    local esplib,style = data.profile,data.profile.style
    local cfg, size = esplib.box, b - a
    if style.shade > 0 then
        rect(data, "shade", a, size, cfg.fill, 1, true, 1, style.shade/100)
    end
    if cfg.type ~= "corner" or options.disableCorners then
        rect(data, "border", a, size, cfg.outline, 3, false, style.thickness+2)
        rect(data, "edge", a, size, cfg.fill, 4, false, style.thickness)
        return
    end
    local n = math.max(1, round(math.min(size.X, size.Y)/4))
    for i = 0, 3 do
        local sx, sy = if i%2 == 0 then 1 else -1, if i < 2 then 1 else -1
        local p = vec(sx == 1 and a.X or b.X, sy == 1 and a.Y or b.Y)
        for j = 1, 2 do
            local q = p + (j == 1 and vec(sx*n,0) or vec(0,sy*n))
            local k = i*2+j
            line(data, "outer"..k, p, q, cfg.outline, style.thickness+2, 3)
            line(data, "inner"..k, p, q, cfg.fill, style.thickness, 4)
        end
    end
end

local function origin(esplib)
    local view, from = camera.ViewportSize, esplib.tracer.from
    if from == "mouse" then return user_input_service:GetMouseLocation() end
    if from == "head" then
        local char = players.LocalPlayer.Character
        local head = char and char:FindFirstChild("Head")
        if head then
            local p, visible = camera:WorldToViewportPoint(head.Position)
            if visible then return vec(p.X,p.Y) end
        end
    end
    return vec(view.X/2, from == "top" and 0 or from == "center" and view.Y/2 or view.Y)
end

-- Only local, non-interactive geometry is parented to the camera.
local function surface(part)
    local original=part.Archivable
    if not original then part.Archivable=true end
    local ok,copy=pcall(part.Clone,part)
    if not original then part.Archivable=false end
    if not ok then return end
    if not copy then return end
    for _,child in ipairs(copy:GetChildren()) do
        if child:IsA("SpecialMesh") then
            child:ClearAllChildren()
            child.TextureId = ""
            child.VertexColor = Vector3.one
        else
            child:Destroy()
        end
    end
    if copy:IsA("MeshPart") then copy.TextureID = "" end
    copy.Anchored,copy.CanCollide,copy.CanTouch,copy.CanQuery = true,false,false,false
    copy.CastShadow,copy.LocalTransparencyModifier,copy.Reflectance = false,0,0
    return copy
end

local function clearChams(data)
    if data.shell then
        data.shell:Destroy()
        data.shell,data.meshes=nil,nil
    end
end

-- Project an enlarged copy behind the real part. The opaque avatar masks
-- its interior, leaving a screen-size rim instead of a second wash of color.
local function expand(copy,part,factor)
    copy.Size=part.Size*factor
    local mesh=copy:FindFirstChildOfClass("SpecialMesh")
    if mesh and mesh.MeshType==Enum.MeshType.FileMesh then
        local original=part:FindFirstChildOfClass("SpecialMesh")
        if original then mesh.Scale=original.Scale*factor end
    end
end

-- Baked palettes use the existing fill and rim. No extra geometry or lights.
local finishes={
    ["Pearl Glow"]={
        material=Enum.Material.Neon,reflectance=0,glow=rgb(164,109,255),
        head=rgb(157,136,235),body=rgb(120,103,200),limb=rgb(131,112,218),
        leg=rgb(112,94,194),rim=rgb(248,224,255)
    },
    ["Liquid Sky"]={
        material=Enum.Material.Neon,reflectance=0,glow=rgb(0,166,255),
        head=rgb(68,173,236),body=rgb(5,91,212),limb=rgb(24,122,225),
        leg=rgb(12,69,188),rim=rgb(196,255,255)
    }
}
-- A single immutable cloud map shared by the preview and all close-up fills.
local skyImage,skyContent,skyAttempted
local function bakeSky()
    local n=128
    local pixels=buffer.create(n*n*4)
    for y=0,n-1 do
        local v=y/(n-1)
        for x=0,n-1 do
            local u=x/(n-1)
            local a=math.cos(u*math.pi*2)
            local b=math.sin(u*math.pi*2)
            local h=v+0.08*math.noise(a*0.6,b*0.6,v*2+2.7)
            local noise=math.noise(a*0.38,b*0.38,h*5.4)
                +0.52*math.noise(a*0.95,b*0.95,h*12)
                +0.24*math.noise(a*2.4,b*2.4,h*26)
                +0.12*math.noise(a*5,b*5,h*56)
            local mist=math.clamp(0.43+noise*1.18+0.28*math.cos(h*10)-v*0.44,0,1)
            local shine=math.exp(-v*14)+0.24*math.exp(-math.min(u,1-u)*26)
            local t=math.clamp(mist+shine,0,1)
            local i=(y*n+x)*4
            buffer.writeu8(pixels,i,round(8+247*t*t))
            buffer.writeu8(pixels,i+1,round(81+174*math.sqrt(t)))
            buffer.writeu8(pixels,i+2,255)
            buffer.writeu8(pixels,i+3,round(224*t))
        end
    end
    skyImage=game:GetService("AssetService"):CreateEditableImage({Size=vec(n,n)})
    skyImage:WritePixelsBuffer(Vector2.zero,vec(n,n),pixels)
    return Content.fromObject(skyImage)
end

local skyFaces={Enum.NormalId.Front,Enum.NormalId.Back,Enum.NormalId.Left,Enum.NormalId.Right}
local pearlMap,pearlContent,pearlTried
local function bakePearl()
    local pixels=buffer.create(96*96*4)
    for y=0,95 do
        for x=0,95 do
            local u,v=x/95,y/95
            local edge=math.min(u,1-u,v,1-v)
            local strip=math.exp(-((v-0.055)/0.034)^2-((u-0.35)/0.32)^4)
            local shine=math.min(1,0.82*math.exp(-edge*35)+strip+0.24*math.exp(-v*5))
            buffer.writeu32(pixels,(y*96+x)*4,16777215+round(shine*255)*16777216)
        end
    end
    pearlMap=game:GetService("AssetService"):CreateEditableImage({Size=vec(96,96)})
    pearlMap:WritePixelsBuffer(Vector2.zero,vec(96,96),pixels)
    return Content.fromObject(pearlMap)
end
local function surfaceMap(part,active,opacity,pearl)
    -- Face decals do not wrap a rounded head and leave a hard seam.
    if part.Name=="Head" then return end
    local first=part:FindFirstChild("SkyMist")
    if not active then
        if first then
            for _,v in ipairs(part:GetChildren()) do
                if v.Name=="SkyMist" then v:Destroy() end
            end
        end
        return
    end
    if pearl and not pearlTried then
        pearlTried=true
        local ok,content=pcall(bakePearl)
        if ok then pearlContent=content end
    elseif not pearl and not skyAttempted then
        skyAttempted=true
        local ok,content=pcall(bakeSky)
        if ok then skyContent=content end
    end
    local content=if pearl then pearlContent else skyContent
    if not content then return end
    local fade=1-opacity*(pearl and 0.92 or part.Name:find("Leg") and 0.44 or 1)
    if first then
        if math.abs(first.Transparency-fade)>0.001 or first.TextureContent~=content then
            for _,v in ipairs(part:GetChildren()) do
                if v.Name=="SkyMist" then v.Transparency=fade; v.TextureContent=content end
            end
        end
        return
    end
    for _,face in ipairs(skyFaces) do
        local decal=Instance.new("Decal")
        decal.Name="SkyMist"
        decal.Face=face
        decal.TextureContent=content
        decal.Transparency=fade
        decal.Parent=part
    end
end

-- Shared soft edge for the preview and nearby bodies. No global bloom changes.
local glowMap,glowContent,glowTried
local function glowTexture()
    if glowTried then return glowContent end
    glowTried=true
    local ok,result=pcall(function()
        local n=96
        local pixels=buffer.create(n*n*4)
        for y=0,n-1 do
            for x=0,n-1 do
                local dx=math.max(0,math.abs(x-47.5)-21)
                local dy=math.max(0,math.abs(y-47.5)-21)
                local d=math.sqrt(dx*dx+dy*dy)
                local a=math.exp(-d*d/145)
                buffer.writeu32(pixels,(y*n+x)*4,16777215+round(a*255)*16777216)
            end
        end
        glowMap=game:GetService("AssetService"):CreateEditableImage({Size=vec(n,n)})
        glowMap:WritePixelsBuffer(Vector2.zero,vec(n,n),pixels)
        return Content.fromObject(glowMap)
    end)
    if ok then glowContent=result end
    return glowContent
end
local function glowLabel(parent)
    local content=glowTexture()
    if not content then return end
    local label=Instance.new("ImageLabel")
    label.BackgroundTransparency=1
    label.ImageContent=content
    label.Size=UDim2.fromScale(1,1)
    label.Parent=parent
    return label
end

local function finish(style,name)
    local preset=finishes[style.material]
    if preset then
        local color=preset.body
        if name=="Head" or name=="Handle" then color=preset.head
        elseif name:find("Leg") or name:find("Foot") then color=preset.leg
        elseif name:find("Arm") or name:find("Hand") then color=preset.limb end
        return preset.material,color,preset.reflectance
    end
    if style.material~="Satin" then return Enum.Material[style.material],style.tint,0 end
    local color=style.tint
    if name=="Head" or name=="Handle" then
        color=color:Lerp(style.accent,0.32)
    elseif name:find("Leg") or name:find("Foot") then
        color=color:Lerp(black,0.24)
    end
    return Enum.Material.SmoothPlastic,color,0.12
end

local function chams(instance,data,style,height)
    local cache=bodycache[instance]
    if not cache then return end
    if not data.shell then
        data.shell=Instance.new("Folder")
        data.shell.Name="AtlantaChams"
        data.meshes={}
    end
    if data.shell.Parent~=camera then data.shell.Parent=camera end
    data.lit=true
    -- Hysteresis prevents repeated cloning at detail boundaries.
    local fast=style.adaptive
    data.detail=not fast or height>(data.detail and 62 or 74)
    local preset=finishes[style.material]
    data.rims=not fast or height>(data.rims and 24 or 31)
    local edge=preset and preset.rim or style.accent
    local rimAlpha=math.min(1,style.rimStrength/100*(preset and 1.35 or 1))*style.alpha/100
    local alpha=style.alpha*style.opacity/10000
    local eye=camera.CFrame.Position
    local pixel=2*math.tan(math.rad(camera.FieldOfView)*0.5)/math.max(1,camera.ViewportSize.Y)
    for _,part in ipairs(cache.surfaces) do
        if not part.Parent or part.Name=="HumanoidRootPart" or part.Transparency>=1 then continue end
        if not style.accessories and part.Parent:IsA("Accessory") then continue end
        local mesh=data.meshes[part]
        if not mesh then
            local fill=surface(part)
            if not fill then continue end
            mesh={fill=fill}
            data.meshes[part]=mesh
            fill.Parent=data.shell
        end
        mesh.frame=data.frame
        local fill=mesh.fill
        local cf=part.CFrame
        local resized=mesh.size~=part.Size
        if resized then
            mesh.size=part.Size
            mesh.radius=math.max(0.1,mesh.size.Magnitude*0.5)
            expand(fill,part,part.Name=="Handle" and 1.055 or 1.035)
        end
        local moved=mesh.cf~=cf
        -- Bias the shell slightly toward the viewer to cover coplanar surfaces.
        if moved or mesh.fillEye~=eye then
            mesh.cf,mesh.fillEye=cf,eye
            local delta=eye-cf.Position
            fill.CFrame=cf+delta*(0.025/math.max(delta.Magnitude,1))
        end
        if mesh.detail~=data.detail or mesh.alpha~=alpha or mesh.color~=style.tint or mesh.material~=style.material or mesh.accent~=style.accent then
            mesh.alpha,mesh.color,mesh.material,mesh.accent=alpha,style.tint,style.material,style.accent
            mesh.detail=data.detail
            fill.Material,fill.Color,fill.Reflectance=finish(style,part.Name)
            fill.Transparency=1-alpha
            surfaceMap(fill,preset and data.detail and part.Name~="Handle",alpha,style.material=="Pearl Glow")
        end
        -- Only one soft halo per visible character, depth tested with the scene.
        if preset and style.rim and rimAlpha>0 and (part.Name=="Torso" or part.Name=="UpperTorso") then
            if not mesh.halo and glowTexture() then
                local gui=Instance.new("BillboardGui")
                gui.Name="SoftRim"
                gui.Adornee=fill
                gui.Size=UDim2.new(6.4,9,8.2,9)
                gui.StudsOffsetWorldSpace=Vector3.new(0,-0.45,0)
                gui.LightInfluence=0
                gui.AlwaysOnTop=false
                mesh.halo=glowLabel(gui)
                gui.Parent=fill
            end
            if mesh.halo and (mesh.glow~=preset or mesh.strength~=rimAlpha) then
                mesh.glow,mesh.strength=preset,rimAlpha
                mesh.halo.ImageColor3=preset.glow
                mesh.halo.ImageTransparency=1-0.48*rimAlpha
            end
        elseif mesh.halo then
            mesh.halo.Parent:Destroy()
            mesh.halo,mesh.glow=nil,nil
        end
        if data.rims and style.rim and style.rimStrength>0 and (data.detail or part.Name~="Handle") then
            if not mesh.rim then
                mesh.rim=fill:Clone()
                local duplicate=mesh.rim:FindFirstChild("SoftRim")
                if duplicate then duplicate:Destroy() end
                surfaceMap(mesh.rim,false,0)
                mesh.rim.Material=preset and Enum.Material.Neon or Enum.Material.SmoothPlastic
                mesh.rim.Reflectance=0
                mesh.rim.Parent=data.shell
            end
            if mesh.rimPreset~=preset then
                mesh.rimPreset=preset
                mesh.rim.Material=preset and Enum.Material.Neon or Enum.Material.SmoothPlastic
                mesh.scale=nil
            end
            if mesh.scale and not moved and not resized and mesh.eye==eye and mesh.pixel==pixel and mesh.edge==edge and mesh.edgeAlpha==rimAlpha then continue end
            mesh.eye,mesh.pixel=eye,pixel
            local ray=cf.Position-eye
            local depth=math.max(0.1,ray.Magnitude)
            local shift=1+mesh.radius*1.15/depth
            local scale=shift*(1.018+math.clamp(pixel*depth*(preset and 2.7 or 1.8)/mesh.radius,0.025,0.19))
            if resized or not mesh.scale or math.abs(scale-mesh.scale)>0.002 then
                expand(mesh.rim,part,scale)
                mesh.scale=scale
            end
            mesh.rim.CFrame=cf+ray*(shift-1)
            if mesh.edge~=edge then mesh.edge=edge; mesh.rim.Color=edge end
            local opacity=rimAlpha
            if mesh.edgeAlpha~=opacity then mesh.edgeAlpha=opacity; mesh.rim.Transparency=1-opacity end
        elseif mesh.rim then
            mesh.rim:Destroy()
            mesh.rim,mesh.scale,mesh.edge,mesh.edgeAlpha=nil,nil,nil,nil
        end
    end
    for part,mesh in pairs(data.meshes) do
        if mesh.frame~=data.frame then
            mesh.fill:Destroy()
            if mesh.rim then mesh.rim:Destroy() end
            data.meshes[part]=nil
        end
    end
end

-- R6 uses a straight axis per limb, with slight separation in profile.
local function skeleton(model,data,style)
    local function project(point)
        if data.project then return data.project(point) end
        local p=camera:WorldToViewportPoint(point)
        if p.Z>0 then return vec(p.X,p.Y)+data.profile.offset end
    end
    local cache=bodycache[model]
    local function get(name)
        local p=cache and cache.byName[name] or model:FindFirstChild(name)
        if p and p:IsA("BasePart") then return p end
    end
    local torso=get("UpperTorso")
    local r15=torso~=nil
    torso=torso or get("Torso")
    if not torso then return end
    local eye=data.eye or camera.CFrame.Position
    local view=eye-torso.Position
    local sideAmount=math.abs(torso.CFrame.RightVector:Dot(view))/math.max(view.Magnitude,0.01)
    local spread=sideAmount*sideAmount*0.095
    local function point(part,y,z)
        if not part then return end
        return project(part.CFrame*Vector3.new(0,y*part.Size.Y,z*part.Size.Z))
    end
    local function joint(name,part,y)
        if not part then return end
        local attachment=cache and cache.joints[part]
        if attachment==nil then
            attachment=part:FindFirstChild(name.."RigAttachment") or false
            if cache then cache.joints[part]=attachment end
        end
        if attachment and attachment:IsA("Attachment") then return project(attachment.WorldPosition) end
        return point(part,y,0)
    end
    local function bone(key,a,b)
        if not a or not b then return end
        if style.boneOutline then line(data,"shadow"..key,a,b,black,style.boneWidth+2,4) end
        line(data,"bone"..key,a,b,style.boneColor,style.boneWidth,5)
    end
    local chest=point(torso,0.29,0)
    local pelvis=point(r15 and get("LowerTorso") or torso,r15 and -0.22 or -0.46,0)
    bone("neck",point(get("Head"),0.08,0),chest)
    bone("spine",chest,pelvis)
    for i,side in ipairs({"Left","Right"}) do
        local shoulder,elbow,wrist,hand,hip,knee,ankle,toe
        if r15 then
            local palm,foot=get(side.."Hand"),get(side.."Foot")
            shoulder=joint(side.."Shoulder",get(side.."UpperArm"),0.35)
            elbow=joint(side.."Elbow",get(side.."LowerArm"),0.48)
            wrist=joint(side.."Wrist",palm,0.45)
            hand=point(palm,-0.36,0)
            hip=joint(side.."Hip",get(side.."UpperLeg"),0.48)
            knee=joint(side.."Knee",get(side.."LowerLeg"),0.48)
            ankle=joint(side.."Ankle",foot,0.35)
            toe=point(foot,-0.28,-0.42)
        else
            local arm,leg=get(side.." Arm"),get(side.." Leg")
            local bias=i==1 and -spread or spread
            shoulder=point(arm,0.36,bias)
            hip=point(leg,0.46,bias)
            bone(side.."clavicle",chest,shoulder)
            bone(side.."arm",shoulder,point(arm,-0.46,bias))
            bone(side.."hip",pelvis,hip)
            bone(side.."leg",hip,point(leg,-0.47,bias))
            continue
        end
        bone(side.."clavicle",chest,shoulder)
        bone(side.."arm",shoulder,elbow)
        bone(side.."forearm",elbow,wrist)
        bone(side.."hand",wrist,hand)
        bone(side.."hip",pelvis,hip)
        bone(side.."thigh",hip,knee)
        bone(side.."shin",knee,ankle)
        bone(side.."foot",ankle,toe)
    end
end

local function drawOverlay(instance,data,player,humanoid,root,studs,low,high)
    local esplib,style = data.profile,data.profile.style
    local a, b = vec(round(low.X), round(low.Y)), vec(round(high.X), round(high.Y))
    if b.X <= a.X or b.Y <= a.Y then return end
    local x = round((a.X+b.X)/2)
    if data.box and esplib.box.enabled then box(data, a, b) end
    if data.box and style.highlight and not data.sampleHealth and (style.opacity>0 or style.rim and style.rimStrength>0) and style.alpha>0 then
        chams(instance,data,style,b.Y-a.Y)
    end
    local hp = esplib.healthbar
    if data.healthbar and hp.enabled and (data.sampleHealth or (humanoid and humanoid.MaxHealth > 0)) then
        local pct = data.sampleHealth or math.clamp(humanoid.Health/humanoid.MaxHealth,0,1)
        local width, height = style.width, b.Y-a.Y
        local left = a.X-style.barGap-width-1
        rect(data,"track",vec(left-1,a.Y-1),vec(width+2,height+2),hp.outline,3,true,1)
        if pct > 0 then
            local amount = math.max(1,round(height*pct))
            local color = style.dynamic and Color3.fromHSV(pct/3,0.8,1) or hp.fill
            rect(data,"hp",vec(left,b.Y-amount),vec(width,amount),color,4,true,1)
        end
    end
    if style.armor then
        local armor = tonumber(instance:GetAttribute("Armor")) or 0
        local max = tonumber(instance:GetAttribute("MaxArmor")) or 100
        if armor > 0 and max > 0 then
            local amount=math.max(1,round((b.Y-a.Y)*math.min(armor/max,1)))
            rect(data,"armor",vec(b.X+style.barGap,b.Y-amount),vec(style.width,amount),style.accent,4,true,1)
        end
    end
    if style.skeleton and humanoid then skeleton(instance,data,style) end
    local name, dist = esplib.name, esplib.distance
    if data.name and name.enabled then
        local title = player and (style.display and player.DisplayName or player.Name) or instance.Name
        label(data,"name",title,name.fill,name.size,x,a.Y-style.gap,true)
    end
    if data.name and style.state and data.sampleHealth then
        label(data,"state","RUNNING",style.flagColor,style.flagSize,b.X+style.gap,a.Y,false,true)
    elseif data.name and style.state and humanoid then
        local state = humanoid:GetState()
        local flag
        if humanoid.Sit then flag = "SEATED"
        elseif state == Enum.HumanoidStateType.Freefall or state == Enum.HumanoidStateType.Jumping then flag = "AIR"
        elseif root.AssemblyLinearVelocity.Magnitude > 2 then flag = "RUNNING" end
        if flag then label(data,"state",flag,style.flagColor,style.flagSize,b.X+style.gap,a.Y,false,true) end
    end
    local y = b.Y+style.gap
    if data.distance and dist.enabled then
        local value = style.units == "Meters" and round(studs*0.28).."m" or round(studs).."st"
        y += label(data,"distance",value,dist.fill,dist.size,x,y) + style.leading
    end
    if data.distance and style.weapon then
        local tool = instance:FindFirstChildOfClass("Tool")
        if tool and tool.TextureId~="" and window then
            if not iconLayer then
                iconLayer=Instance.new("ScreenGui")
                iconLayer.IgnoreGuiInset=true
                iconLayer.ResetOnSpawn=false
                iconLayer.Parent=window.panel.Parent
            end
            if not data.icon then
                data.icon=Instance.new("ImageLabel")
                data.icon.BackgroundTransparency=1
                data.icon.AnchorPoint=Vector2.new(0.5,0)
                data.icon.Parent=iconLayer
            end
            local size=round(24*style.scale/100)
            data.icon.Size=UDim2.fromOffset(size,size)
            data.icon.Position=UDim2.fromOffset(x,y)
            data.icon.Image=tool.TextureId
            data.icon.ImageTransparency=1-style.alpha/100
            data.icon.ImageColor3=style.weaponColor
            data.iconFrame=data.frame
        elseif data.sampleHealth then
            label(data,"tool","Tool",style.weaponColor,dist.size,x,y)
        elseif tool then
            label(data,"tool",tool.Name,style.weaponColor,dist.size,x,y)
        end
    end
    local tracer = esplib.tracer
    if data.tracer and tracer.enabled then
        local start, target = data.origin or origin(esplib), (a+b)/2
        line(data,"lineBack",start,target,tracer.outline,3,1)
        line(data,"line",start,target,tracer.fill,1,2)
    end
end

local function render(instance, data)
    if not camera then return end
    local model = instance:IsA("Model")
    local player=data.player
    if model and (not player or player.Character~=instance) then
        player=players:GetPlayerFromCharacter(instance)
        data.player=player
    end
    local ally = player and not player.Neutral and not players.LocalPlayer.Neutral
        and player.Team and player.Team == players.LocalPlayer.Team
    if ally and esplib.style.team then return end
    data.profile = ally and not window and teammates or esplib
    local style = data.profile.style
    if not style.enabled or style.alpha==0 then return end
    local humanoid = model and instance:FindFirstChildOfClass("Humanoid")
    if humanoid and humanoid.Health <= 0 and not style.dead then return end
    local root = instance
    if model then
        root = instance:FindFirstChild("HumanoidRootPart") or instance.PrimaryPart or instance:FindFirstChildWhichIsA("BasePart")
    end
    if not root then return end
    local studs = (camera.CFrame.Position - root.Position).Magnitude
    if style.range > 0 and studs > style.range then return end
    local low, high, visible = get_bounding_box(instance, data.profile)
    if not visible then return end
    if style.visibleOnly and #camera:GetPartsObscuringTarget({root.Position},{instance,players.LocalPlayer.Character})>0 then return end
    drawOverlay(instance,data,player,humanoid,root,studs,low,high)
end

function espfunctions.remove(instance)
    local data = espinstances[instance]
    if not data then return end
    for _, entry in pairs(data.objects) do entry.object:Remove() end
    if data.icon then data.icon:Destroy() end
    clearChams(data)
    espinstances[instance], bodycache[instance] = nil, nil
end

function espfunctions.update(currentCamera)
    camera = currentCamera or workspace.CurrentCamera
    for instance, data in pairs(espinstances) do
        if not instance.Parent then
            espfunctions.remove(instance)
        else
            data.frame += 1
            data.lit = false
            render(instance, data)
            if data.icon then data.icon.Visible=data.iconFrame==data.frame end
            sweep(data)
            if not data.lit then clearChams(data) end
        end
    end
end
-- Atlanta's rotating character preview, using the live overlay renderer.
-- The scene is local to the menu. No preview parts enter Workspace.
local function mountPreview()
    local preview = {enabled=true, rotate=true, animate=true}
    local angle,elapsed=math.rad(165),0
    local colors=ui:theme_colors()
    local panel=ui:create("Frame",{Name="R6 Preview",Parent=window.panel,Active=true,
        BackgroundColor3=colors.inline,BorderSizePixel=1,BorderColor3=black,ZIndex=20})
    ui:apply_theme(panel,"inline","BackgroundColor3")
    local header=ui:create("TextLabel",{Parent=panel,Text="  ESP Preview  |  R6",TextColor3=colors.text,FontFace=ui.font,
        TextSize=12,TextXAlignment=Enum.TextXAlignment.Left,Size=UDim2.new(1,-2,0,23),
        Position=UDim2.fromOffset(1,1),BackgroundColor3=colors.low_contrast,Active=true,BorderSizePixel=0,ZIndex=21})
    ui:apply_theme(header,"low_contrast","BackgroundColor3")
    local stripe=ui:create("Frame",{Parent=panel,Position=UDim2.fromOffset(1,24),
        Size=UDim2.new(1,-2,0,2),BackgroundColor3=colors.accent,BorderSizePixel=0,ZIndex=21})
    ui:apply_theme(stripe,"accent","BackgroundColor3")
    local scene=ui:create("Frame",{Name="Scene",Parent=panel,Position=UDim2.fromOffset(1,26),
        Size=UDim2.new(1,-2,1,-52),BackgroundColor3=colors.high_contrast,Active=true,BorderSizePixel=0,ZIndex=21})
    ui:apply_theme(scene,"high_contrast","BackgroundColor3")
    local function button(text,i)
        local b=ui:create("TextButton",{Parent=panel,Text=text,TextColor3=colors.text,FontFace=ui.font,TextSize=12,
            Position=UDim2.new((i-1)/3,1,1,-24),Size=UDim2.new(1/3,-2,0,23),
            BackgroundColor3=colors.low_contrast,BorderSizePixel=0,ZIndex=22})
        ui:apply_theme(b,"low_contrast","BackgroundColor3")
        return b
    end
    local spin,health,reset=button("Pause",1),button("Freeze HP",2),button("Front",3)
    ui:connection(spin.Activated,function()
        preview.rotate=not preview.rotate
        spin.Text=preview.rotate and "Pause" or "Rotate"
    end)
    ui:connection(health.Activated,function()
        preview.animate=not preview.animate
        health.Text=preview.animate and "Freeze HP" or "Animate HP"
    end)
    ui:connection(reset.Activated,function()
        local side=reset.Text=="Side"
        angle,preview.rotate=side and math.pi/2 or math.pi,false
        reset.Text=side and "Front" or "Side"
        spin.Text="Rotate"
    end)
    local function place(x,y)
        local size=window.panel.AbsoluteSize
        panel.Position=UDim2.fromOffset(round(math.clamp(x,0,math.max(0,size.X-panel.AbsoluteSize.X))),
            round(math.clamp(y,0,math.max(0,size.Y-panel.AbsoluteSize.Y))))
    end
    function preview.reset()
        local view=window.panel.AbsoluteSize
        local root=window.root
        local w,h=math.min(280,view.X),math.min(408,view.Y)
        panel.Size=UDim2.fromOffset(w,h)
        local pos=root.AbsolutePosition-window.panel.AbsolutePosition
        local x=pos.X+root.AbsoluteSize.X+10
        if x+w>view.X and pos.X>w then x=pos.X-w-10 end
        place(x,pos.Y)
    end
    local drag,start,initial,startAngle
    for _,target in ipairs({header,scene}) do
        ui:connection(target.InputBegan,function(input)
            if input.UserInputType~=Enum.UserInputType.MouseButton1 then return end
            drag,start=target,input.Position
            initial,startAngle=panel.Position,angle
            if target==scene then preview.rotate=false; spin.Text="Rotate" end
        end)
    end
    ui:connection(user_input_service.InputChanged,function(input)
        if not drag or input.UserInputType~=Enum.UserInputType.MouseMovement then return end
        local d=input.Position-start
        if drag==header then place(initial.X.Offset+d.X,initial.Y.Offset+d.Y)
        else angle=startAngle+d.X*0.015 end
    end)
    ui:connection(user_input_service.InputEnded,function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 then drag=nil end
    end)
    ui:connection(window.panel:GetPropertyChangedSignal("AbsoluteSize"),preview.reset)
    preview.reset()
    scene.ClipsDescendants = true
    local cam = Instance.new("Camera")
    cam.FieldOfView = 32
    cam.Parent = scene
    local function layer(name, z, expand)
        local v = Instance.new("ViewportFrame")
        v.Name, v.ZIndex = name, 21+z
        v.BackgroundTransparency = 1
        v.AnchorPoint, v.Position = vec(0.5,0.5), UDim2.fromScale(0.5,0.5)
        v.Size = UDim2.fromScale(expand,expand)
        v.CurrentCamera = cam
        v.Ambient = rgb(205,205,205)
        v.LightDirection = Vector3.new(-0.5,-1,-0.5)
        v.Parent = scene
        return v
    end
    local halos={}
    local rim = layer("Outline",1,1.035)
    local body = layer("Avatar",2,1)
    local tint = layer("Highlight",3,1)
    local data = {objects={},frame=0,box=true,healthbar=true,name=true,distance=true,tracer=true}
    local player = players.LocalPlayer
    -- Canonical R6 proportions and a fixed pose, independent of the live rig.
    local char=Instance.new("Model")
    char.Name="R6"
    char:SetAttribute("Armor",65)
    local points={}
    local function part(name,size,cf,color)
        local p=Instance.new("Part")
        p.Name,p.Anchored,p.Size,p.CFrame,p.Color=name,true,size,cf,color
        p.TopSurface,p.BottomSurface=Enum.SurfaceType.Smooth,Enum.SurfaceType.Smooth
        p.Parent=char
        for _,sign in ipairs(signs) do
            table.insert(points,cf:PointToWorldSpace(size*sign*0.5))
        end
        return p
    end
    local skin=rgb(233,201,167)
    local head=part("Head",Vector3.new(2,1,1),CFrame.new(0,2,0),skin)
    local mesh=Instance.new("SpecialMesh")
    mesh.MeshType,mesh.Scale,mesh.Parent=Enum.MeshType.Head,Vector3.one*1.25,head
    part("Torso",Vector3.new(2,2,1),CFrame.new(0,0.5,0),rgb(84,94,115))
    for _,sign in ipairs({-1,1}) do
        local side=sign<0 and "Left" or "Right"
        part(side.." Arm",Vector3.new(1,2,1),CFrame.new(sign*1.58,0.5,0)*CFrame.Angles(0.12*sign,0,sign*0.09),skin)
        part(side.." Leg",Vector3.new(1,2,1),CFrame.new(sign*0.54,-1.5,0)*CFrame.Angles(-0.13*sign,0,sign*0.04),rgb(48,52,65))
    end
    local mask=char:Clone()
    for _,p in ipairs(mask:GetChildren()) do p.Color=white end
    mask.Parent=tint
    mask:Clone().Parent=rim
    local face=Instance.new("Decal")
    face.Texture,face.Parent="rbxasset://textures/face.png",head
    local humanoid=Instance.new("Humanoid")
    humanoid.RigType=Enum.HumanoidRigType.R6
    humanoid.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
    humanoid.Parent=char
    char.Parent=body
    local function dress()
        local live=player.Character
        if not live then return end
        for _,item in ipairs(live:GetChildren()) do
            if item:IsA("Clothing") or item:IsA("BodyColors") or item:IsA("ShirtGraphic") then
                local old=char:FindFirstChildOfClass(item.ClassName)
                if old then old:Destroy() end
                local copy=item:Clone()
                if copy then copy:ClearAllChildren(); copy.Parent=char end
            end
        end
    end
    dress()
    ui:connection(player.CharacterAppearanceLoaded,dress)
    local extent=Vector3.new(4.4,5.2,1.5)
    local function update(dt)
        data.profile=previewProfile
        local esplib,style=data.profile,data.profile.style
        if preview.rotate then angle += math.rad(30)*dt end
        if preview.animate then elapsed += dt end
        local area = scene.AbsoluteSize
        if area.X < 1 or area.Y < 1 then return end
        local focal = area.Y/(2*math.tan(math.rad(cam.FieldOfView)*0.5))
        -- Reserve room for labels and large calibration offsets. Shift only
        -- the preview camera, keeping the configured pixel offset intact.
        local padding = math.max(1,esplib.box.padding or 1)
        local rows = (esplib.distance.enabled and 1 or 0)+(style.weapon and 1 or 0)
        local above = style.gap+(esplib.name.enabled and esplib.name.size or 0)+6
        local below = style.gap+rows*(esplib.distance.size+style.leading+2)+6
        local right = style.state and style.flagSize*5+style.gap or 8
        local leftPad = style.width+style.barGap+6
        local roomX = math.max(36,area.X-leftPad-right-math.abs(esplib.offset.X))
        local roomY = math.max(36,area.Y-above-below-math.abs(esplib.offset.Y))
        local fitX = math.min(area.X*0.55,roomX/padding)
        local fitY = math.min(area.Y*0.59,roomY/padding)
        local radius = focal*math.max(extent.Y/fitY,extent.X/fitX)+extent.Z/2
        local cf = CFrame.Angles(0,angle,0)*CFrame.new(0,0,radius)
        cam.CFrame = cf
        data.eye=cf.Position
        if not style.enabled then
            for _,layerView in ipairs({body,tint,rim}) do layerView.Position=UDim2.fromScale(0.5,0.5) end
        end
        local lit = style.enabled and style.highlight
        rim.Visible, tint.Visible = lit and style.rim, lit
        local preset=finishes[style.material]
        rim.ImageColor3 = preset and preset.rim or style.accent
        local opacity=style.alpha*style.opacity/10000
        tint.ImageTransparency=1-opacity
        local sky=style.material=="Liquid Sky"
        rim.ImageTransparency=1-math.min(1,style.rimStrength/100*(preset and 1.35 or 1))*style.alpha/100
        if preview.material~=style.material or preview.color~=style.tint or preview.accent~=style.accent then
            preview.color,preview.accent=style.tint,style.accent
            preview.material=style.material
            local scale=preset and 1.055 or 1.035
            tint.Ambient=rgb(205,205,205)
            tint.ImageColor3=sky and rgb(230,230,255) or preset and rgb(224,220,255) or white
            rim.Ambient=preset and white or rgb(205,205,205)
            if preset and not halos[1] and glowTexture() then
                for i=1,6 do
                    local halo=glowLabel(scene)
                    halo.ZIndex=21
                    halo.AnchorPoint=vec(0.5,0.5)
                    halos[i]=halo
                end
            end
            rim.Size=UDim2.fromScale(scale,scale)
            for _,p in ipairs(mask:GetChildren()) do
                p.Material,p.Color,p.Reflectance=finish(style,p.Name)
                surfaceMap(p,preset,1,not sky)
            end
        end
        for _,halo in ipairs(halos) do
            halo.Visible=lit and style.rim and preset~=nil
            if preset then
                halo.ImageColor3=preset.glow
                halo.ImageTransparency=1-0.59*(1-rim.ImageTransparency)
            end
        end
        if not style.enabled then return end
        local inset = game:GetService("GuiService"):GetGuiInset()
        local start = scene.AbsolutePosition + inset
        data.clipStart, data.clipEnd = start+vec(4,4), start+area-vec(4,4)
        local center = start + area/2
        local low, high = vec(1e6,1e6),vec(-1e6,-1e6)
        local lo,hi
        for i, point in ipairs(points) do
            local p = cf:PointToObjectSpace(point)
            local pixel = vec(p.X,-p.Y)*(focal/-p.Z)
            low, high = low:Min(pixel), high:Max(pixel)
            if preset and rim.Visible and halos[1] then
                if i%8==1 then lo,hi=pixel,pixel end
                lo,hi=lo:Min(pixel),hi:Max(pixel)
                if i%8==0 then
                    local halo=halos[i/8]
                    halo.Size=UDim2.fromOffset((hi.X-lo.X)*1.45+26,(hi.Y-lo.Y)*1.45+26)
                    halo.Position=UDim2.new(0.5,(hi.X+lo.X)/2,0.5,(hi.Y+lo.Y)/2)
                end
            end
        end
        local margin = (high-low)*(padding-1)*0.5
        local half = area/2
        local function adjust(minimum,maximum)
            if minimum > maximum then return (minimum+maximum)/2 end
            return math.clamp(0,minimum,maximum)
        end
        local base = center + esplib.offset
        local dx = adjust(leftPad-half.X-low.X+margin.X-esplib.offset.X,
            half.X-right-high.X-margin.X-esplib.offset.X)
        local dy = adjust(above-half.Y-low.Y+margin.Y-esplib.offset.Y,
            half.Y-below-high.Y-margin.Y-esplib.offset.Y)
        local shift = vec(round(dx),round(dy))
        for _,layerView in ipairs({body,tint,rim}) do
            layerView.Position = UDim2.new(0.5,shift.X,0.5,shift.Y)
        end
        if preset and rim.Visible then
            for _,halo in ipairs(halos) do halo.Position+=UDim2.fromOffset(shift.X,shift.Y) end
        end
        local offset = base + shift
        local a,b = low-margin+offset, high+margin+offset
        local from = esplib.tracer.from
        local startAt = center + vec(0,area.Y/2-8)
        if from == "top" then startAt = center-vec(0,area.Y/2-8)
        elseif from == "center" then startAt = center
        elseif from == "head" then startAt = center+shift+vec(0,low.Y+12)
        elseif from == "mouse" then
            local m = user_input_service:GetMouseLocation()-start
            startAt = start+vec(math.clamp(m.X,5,area.X-5),math.clamp(m.Y,5,area.Y-5))
        end
        data.origin = startAt
        data.sampleHealth = 0.55+0.45*math.cos(elapsed*1.6)
        data.project=function(point)
            local p=cf:PointToObjectSpace(point)
            return offset+vec(p.X,-p.Y)*(focal/-p.Z)
        end
        drawOverlay(char,data,player,humanoid,nil,127,a,b)
    end

    local elapsedFrame,wasVisible=0,false
    ui:connection(run_service.RenderStepped,function(dt)
        local visible=window.opened and preview.enabled and window.panel.Enabled
        if not visible and not wasVisible then return end
        elapsedFrame+=dt
        if visible and not drag and elapsedFrame<1/30 then return end
        data.frame+=1
        if visible then update(elapsedFrame) end
        elapsedFrame,wasVisible=0,visible
        sweep(data)
    end)
    function preview.show(value)
        preview.enabled = value
        panel.Visible=value
    end
    function preview.dispose()
        panel:Destroy()
        for _,entry in pairs(data.objects) do entry.object:Remove() end
    end
    return preview
end


local previewPanel, iconLayer
function espfunctions.show_settings()
    if window then window.set_menu_visibility(true); return window end
    ui = options.atlanta or assert(loadstring(game:HttpGet(
        "https://raw.githubusercontent.com/eduardonash/esp-lib.lua/4110cd77ee604626e9181b9d04ea233536890c41/atlanta-ui.lua"
    )))()
    local view = workspace.CurrentCamera.ViewportSize
    local side=math.clamp(math.min(view.X-32,view.Y-90),350,650)
    window = ui:window({name="Atlanta  |  Visuals", size=UDim2.fromOffset(side,math.clamp(view.Y-110,350,630))})
    window.root:SetAttribute("FreeDrag",true)
    local function centerMenu()
        if not window then return end
        local root=window.root
        local delta=(workspace.CurrentCamera.ViewportSize-root.AbsoluteSize)/2-root.AbsolutePosition
        root.Position+=UDim2.fromOffset(round(delta.X),round(delta.Y))
        if previewPanel then previewPanel.reset() end
    end
    task.defer(centerMenu)
    if options.preview then previewPanel=mountPreview() end
    local watermark = ui:watermark({default="Player ESP"})
    local perf = {enabled=false}
    watermark.set_visible(false)
    local frames, start = 0, os.clock()
    ui:connection(run_service.RenderStepped, function()
        if not perf.enabled then return end
        frames += 1
        local elapsed = os.clock()-start
        if elapsed >= 1 then
            if perf.enabled then
                watermark.change_text(string.format("%d FPS   |   %d ms",round(frames/elapsed),
                    round(players.LocalPlayer:GetNetworkPing()*1000)))
            end
            frames, start = 0, os.clock()
        end
    end)
    local synced, updating = false,false
    local groups, syncButtons = {},{}
    local function syncColors(colors)
        if not synced or updating then return end
        updating = true
        local accent = colors.accent
        local edge = accent:Lerp(white,0.18)
        local light = accent:Lerp(white,0.42)
        local values = {
            edge=edge, outline=colors.outline, hpColor=light, dynamic=false,
            tint=accent:Lerp(white,0.32), accent=accent:Lerp(white,0.78),
            title=accent:Lerp(white,0.65), rangeColor=colors.text, toolColor=colors.text,
            flagColor=light, boneColor=light, traceColor=edge,
        }
        for _,g in ipairs(groups) do
            for id,value in pairs(values) do
                local item = g.colors[id]
                if g.saved[id] == nil then
                    g.saved[id] = item.object[item.key]
                    local rainbow = g.prefix..id.."_RAINBOW_FLAG"
                    if ui.flags[rainbow] then
                        g.rainbows[rainbow] = true
                        ui.config_flags[rainbow](false)
                    end
                end
                if item.object[item.key] ~= value then g.controls[id].set(value) end
            end
        end
        updating = false
    end
    local function setSync(on)
        if updating or synced==on then return end
        synced=on
        updating=true
        for _,button in ipairs(syncButtons) do button.set(on) end
        if not on then
            for _,g in ipairs(groups) do
                for id,value in pairs(g.saved) do g.controls[id].set(value) end
                for flag in pairs(g.rainbows) do ui.config_flags[flag](true) end
                table.clear(g.rainbows)
                table.clear(g.saved)
            end
        end
        updating=false
        if on then syncColors(ui:theme_colors()) end
    end
    local function syncToggle(section,flag)
        local button=section:toggle({name="Sync ESP Colors with Theme",flag=flag,callback=setSync})
        table.insert(syncButtons,button)
    end

    local firstTab=window:tab({name="Players"})
    local client=window:tab({name="Settings"})
    local general=firstTab:column():section({name="Players, Boxes & Labels"})
    local appearance=firstTab:column():section({name="Effects & Presets"})
    local menu=client:column():section({name="Interface"})
    local function playerPage(name,profile)
        local section=general
        local g={controls={},colors={},saved={}}
        table.insert(groups,g)
        local flags="esp_"..name.."_"
        g.prefix,g.rainbows=flags,{}
        local style=profile.style
        local function bind(host,kind,id,label,object,key,args)
            object,key=object or style,key or id
            local p=args or {}
            p.name,p.flag=label,flags..id
            p.default,p.enabled=object[key],object[key]
            if kind=="colorpicker" then p.color=object[key] end
            if kind=="colorpicker" or id=="dynamic" then
                g.colors[id]={object=object,key=key}
            end
            p.callback=function(value)
                if synced and not updating and g.colors[id] then
                    setSync(false)
                    -- Restoring the previous colors also updates this picker.
                    -- Reapply the user's edit to keep the chip and value in sync.
                    g.controls[id].set(value)
                    return
                end
                object[key]=value
            end
            local control=host[kind](host,p)
            g.controls[id]=control
            return control
        end
        local function toggle(id,label,obj,key) return bind(section,"toggle",id,label,obj,key) end
        local function swatch(row,id,label,obj,key)
            bind(row,"colorpicker",id,label,obj,key)
        end
        local function slide(id,label,min,max,obj,key)
            bind(section,"slider",id,label,obj,key,{min=min,max=max,interval=1})
        end
        local function choice(id,label,items,obj,key)
            bind(section,"dropdown",id,label,obj,key,{items=items})
        end
        toggle("enabled","Enable")
        toggle("team","Team Check")
        toggle("visibleOnly","Visible Only")
        toggle("dead","Show Eliminated Players")
        slide("range","Max Distance (0 = Unlimited)",0,5000)
        local boxes=toggle("boxes","Bounding Box",profile.box,"enabled")
        swatch(boxes,"edge","Box Color",profile.box,"fill")
        swatch(boxes,"outline","Box Outline",profile.box,"outline")
        if not options.disableCorners then
            section:dropdown({name="Box Type",flag=flags.."type",items={"Corner","Normal"},
                default=profile.box.type=="corner" and "Corner" or "Normal",
                callback=function(value) profile.box.type=string.lower(value) end})
        end
        slide("thickness","Box Thickness",1,5)
        slide("shade","Box Fill (%)",0,100)
        local hp=toggle("health","Health Bar",profile.healthbar,"enabled")
        swatch(hp,"hpColor","Health Color",profile.healthbar,"fill")
        swatch(hp,"hpOutline","Health Outline",profile.healthbar,"outline")
        toggle("dynamic","Color by Health")
        toggle("armor","Armor Bar")
        swatch(toggle("names","Name Tag",profile.name,"enabled"),"title","Name Color",profile.name,"fill")
        toggle("display","Use Display Name")
        swatch(toggle("weapon","Weapon Icon"),"toolColor","Tool Color",style,"weaponColor")
        swatch(toggle("distance","Distance",profile.distance,"enabled"),"rangeColor","Distance Color",profile.distance,"fill")
        choice("units","Distance Units",{"Meters","Studs"})
        swatch(toggle("state","Movement Flags"),"flagColor","Flag Color")
        choice("font","Font",{"Pixel","UI","System","Monospace"})
        slide("scale","Text Scale (%)",75,200)

        section=appearance
        syncToggle(section,"overlay_sync")
        slide("alpha","Overlay Opacity (%)",0,100)
        swatch(toggle("highlight","Chams"),"tint","Chams Fill")
        choice("material","Material",{"Satin","Pearl Glow","Liquid Sky","SmoothPlastic","Neon","Glass","ForceField"})
        slide("opacity","Chams Opacity (%)",0,100)
        swatch(toggle("rim","Rim Light"),"accent","Rim Color")
        slide("rimStrength","Rim Strength (%)",0,100)
        toggle("accessories","Include Accessories")
        toggle("adaptive","Adaptive Chams")
        swatch(toggle("skeleton","Skeleton"),"boneColor","Skeleton Color")
        toggle("boneOutline","Skeleton Outline")
        slide("boneWidth","Bone Thickness",1,4)
        swatch(toggle("lines","Tracers",profile.tracer,"enabled"),"traceColor","Tracer Color",profile.tracer,"fill")
        choice("from","Tracer Origin",{"mouse","top","center","bottom","head"},profile.tracer,"from")

        local slot="Slot 1"
        local http=game:GetService("HttpService")
        local status=section:label({name="My ESP Presets"})
        section:dropdown({name="Preset",items={"Slot 1","Slot 2","Slot 3","Slot 4","Slot 5"},
            default=slot,flag="player_slot",callback=function(value) slot=value end})
        local function storage(save)
            local path="AtlantaESP-"..slot:gsub(" ","")..".json"
            if save then
                local values={}
                for key,value in pairs(http:JSONDecode(ui:get_config())) do
                    if key:sub(1,#flags)==flags then values[key]=value end
                end
                -- Save the manual palette behind sync so disabling it still restores that palette.
                if synced then
                    for id,value in pairs(g.saved) do
                        values[flags..id]=typeof(value)=="Color3" and {Color=value:ToHex(),Transparency=1} or value
                    end
                end
                writefile(path,http:JSONEncode({sync=synced,values=values}))
                return "Saved "..slot
            end
            if not isfile(path) then return slot.." is empty" end
            local cfg=http:JSONDecode(readfile(path))
            local values={}
            for key,value in pairs(cfg.values) do
                if key:sub(1,#flags)==flags then values[key]=value end
            end
            setSync(false)
            ui:load_config(http:JSONEncode(values))
            setSync(cfg.sync==true)
            return "Loaded "..slot
        end
        section:button_holder({})
        for _,action in ipairs({"Save","Load"}) do
            section:button({name=action,callback=function()
                local ok,message=pcall(storage,action=="Save")
                status.set(ok and message or action.." failed for "..slot)
            end})
        end
    end
    if not options.settings and not options.disableCorners then esplib.box.type="corner" end
    playerPage("Players",esplib)
    local section=menu
    ui:theme_chart(section)
    ui.on_theme_changed=syncColors
    section:button_holder({})
    section:button({name="Restore Atlanta",callback=function() ui:apply_preset("Atlanta") end})
    if previewPanel then
        appearance:toggle({name="R6 Preview",flag="overlay_preview",default=true,enabled=true,callback=previewPanel.show})
    end
    section:toggle({name="Show FPS and Ping",flag="overlay_watermark",
        callback=function(on) frames,start=0,os.clock(); perf.enabled=on; watermark.set_visible(on) end})
    section:slider({name="Control Size",flag="overlay_control_size",
        min=12,max=15,interval=1,default=13,callback=function(level) ui:set_ui_size(level) end})
    section:button_holder({})
    section:button({name="Hide Menu (Right Shift)",callback=function() window.set_menu_visibility(false) end})
    if not ui:apply_preset(options.theme or "Atlanta") then ui:apply_preset("Atlanta") end
    setSync(options.syncTheme == true)
    window.open_settings = client.open_tab
    window.open_style = client.open_tab
    window.open_players = firstTab.open_tab
    window.set_sync = setSync
    keyConnection = user_input_service.InputBegan:Connect(function(input, consumed)
        if not consumed and input.KeyCode == Enum.KeyCode.RightShift then
            if user_input_service:IsKeyDown(Enum.KeyCode.LeftControl) or user_input_service:IsKeyDown(Enum.KeyCode.RightControl) then
                window.set_menu_visibility(true)
                task.defer(centerMenu)
            else
                window.set_menu_visibility(not window.opened)
            end
        end
    end)
    firstTab.open_tab()
    return window
end

function espfunctions.unload()
    if keyConnection then keyConnection:Disconnect(); keyConnection = nil end
    if previewPanel then previewPanel.dispose(); previewPanel = nil end
    if iconLayer then iconLayer:Destroy(); iconLayer=nil end
    if ui then ui:unload_menu(); window, ui = nil, nil end

    if renderKey then run_service:UnbindFromRenderStep(renderKey); renderKey = nil end
    for instance in pairs(espinstances) do espfunctions.remove(instance) end
    if pearlMap then pearlMap:Destroy() end
    pearlMap,pearlContent,pearlTried=nil,nil,nil
    if glowMap then glowMap:Destroy() end
    glowMap,glowContent,glowTried=nil,nil,nil
    if skyImage then skyImage:Destroy() end
    skyImage,skyContent,skyAttempted=nil,nil,nil
end

espfunctions.get_bounds = function(instance, currentCamera)
    camera = currentCamera or workspace.CurrentCamera
    if not camera then return Vector2.zero, Vector2.zero, false end
    return get_bounding_box(instance)
end
if not options.manualUpdate then
    renderKey = "ESP_" .. game:GetService("HttpService"):GenerateGUID(false)
    run_service:BindToRenderStep(renderKey, Enum.RenderPriority.Last.Value, function() espfunctions.update() end)
end

-- // return
for k, v in pairs(espfunctions) do
    esplib[k] = v
end

if options.showSettings then
    local ok, err = pcall(espfunctions.show_settings)
    if not ok then
        espfunctions.unload()
        error("Unable to start Atlanta: "..tostring(err))
    end
end
return esplib
