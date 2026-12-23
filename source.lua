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
local function get_bounding_box(instance)
    local parts, root
    if instance:IsA("BasePart") then
        parts, root = { instance }, instance
    elseif instance:IsA("Model") then
        local cached = bodycache[instance]
        if not cached or os.clock() >= cached.nextScan then
            cached = { parts = {}, nextScan = os.clock() + 0.5 }
            for _, part in ipairs(instance:GetChildren()) do
                if part:IsA("BasePart") then
                    cached.parts[#cached.parts + 1] = part
                elseif not options.excludeAccessories and part:IsA("Accessory") then
                    local handle = part:FindFirstChild("Handle")
                    if handle and handle:IsA("BasePart") then cached.parts[#cached.parts + 1] = handle end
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
    local min, max = Vector2.new(math.huge,math.huge), Vector2.new(-math.huge,-math.huge)
    for _, part in ipairs(parts) do
        if part.Parent then
            local frame, half = part.CFrame, part.Size * 0.5
            for _, sign in ipairs(signs) do
                local point = frame:PointToWorldSpace(half * sign)
                local projected = camera:WorldToViewportPoint(point)
                if projected.Z <= 0.1 then return Vector2.zero, Vector2.zero, false end
                local pixel = Vector2.new(projected.X, projected.Y)
                min, max = min:Min(pixel), max:Max(pixel)
            end
        end
    end
    if min.X == math.huge then return Vector2.zero, Vector2.zero, false end
    local margin = (max - min) * (math.max(1, esplib.box.padding or 1) - 1) * 0.5
    local offset = esplib.offset or Vector2.zero
    min, max = min - margin + offset, max + margin + offset
    local view = camera.ViewportSize
    return min, max, max.X >= 0 and max.Y >= 0 and min.X <= view.X and min.Y <= view.Y
end

local rgb, vec, round = Color3.fromRGB, Vector2.new, math.round
local white, black = rgb(246,246,250), rgb(7,7,12)
local ui, window, keyConnection, renderKey
local style = {
    enabled = true, team = false, range = 0, font = "Pixel", stroke = true,
    gap = 4, leading = 2, barGap = 3, width = 2, dynamic = true,
    weapon = false, state = options.showSettings == true, display = false, units = "Meters",
    highlight = options.showSettings == true, opacity = 38, rim = true, shade = 0,
    accent = rgb(148,191,255), tint = rgb(107,158,247), weaponColor = white,
    flagColor = white, dead = false, flagSize = 11,
}
esplib.style = style
esplib.offset = esplib.offset or Vector2.zero
local fonts = {System = 0, UI = 1, Pixel = 2, Monospace = 3}
local palettes = {
    Ice = {rgb(151,194,255), rgb(104,155,246), white, white, white},
    Rose = {rgb(252,138,167), rgb(255,86,121), white, white, white},
    Neon = {rgb(92,243,255), rgb(72,196,247), rgb(97,253,255), rgb(255,91,191), rgb(93,249,255)},
}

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
    object.Color, object.Transparency, object.Visible = color, alpha or 1, true
    return object
end

local function rect(data, key, pos, size, color, z, filled, thickness, alpha)
    local r = draw(data, key, "Square", color, z, alpha)
    r.Position, r.Size, r.Filled, r.Thickness = pos, size, filled, thickness
end

local function line(data, key, a, b, color, width, z)
    local l = draw(data, key, "Line", color, z)
    l.From, l.To, l.Thickness = a, b, width
end

local function label(data, key, value, color, size, x, y, above, left)
    local t = draw(data, key, "Text", color, 6)
    t.Font, t.Size, t.Text = fonts[style.font], size, value
    t.Center, t.Outline, t.OutlineColor = not left, style.stroke, black
    local h = math.ceil(t.TextBounds.Y)
    if h < 1 then h = size end
    t.Position = vec(x, above and y - h or y)
    return h
end

local function box(data, a, b)
    local cfg, size = esplib.box, b - a
    if style.shade > 0 then
        rect(data, "shade", a, size, cfg.fill, 1, true, 1, style.shade/100)
    end
    if cfg.type ~= "corner" or options.disableCorners then
        rect(data, "border", a, size, cfg.outline, 3, false, 3)
        rect(data, "edge", a, size, cfg.fill, 4, false, 1)
        return
    end
    local n = math.max(1, round(math.min(size.X, size.Y)/4))
    for i = 0, 3 do
        local sx, sy = if i%2 == 0 then 1 else -1, if i < 2 then 1 else -1
        local p = vec(sx == 1 and a.X or b.X, sy == 1 and a.Y or b.Y)
        for j = 1, 2 do
            local q = p + (j == 1 and vec(sx*n,0) or vec(0,sy*n))
            local k = i*2+j
            line(data, "outer"..k, p, q, cfg.outline, 3, 3)
            line(data, "inner"..k, p, q, cfg.fill, 1, 4)
        end
    end
end

local function origin()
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

local function render(instance, data)
    if not style.enabled or not camera then return end
    local model = instance:IsA("Model")
    local player = model and players:GetPlayerFromCharacter(instance)
    if style.team and player and player.Team and player.Team == players.LocalPlayer.Team then return end
    local humanoid = model and instance:FindFirstChildOfClass("Humanoid")
    if humanoid and humanoid.Health <= 0 and not style.dead then return end
    local root = instance
    if model then
        root = instance:FindFirstChild("HumanoidRootPart") or instance.PrimaryPart or instance:FindFirstChildWhichIsA("BasePart")
    end
    if not root then return end
    local studs = (camera.CFrame.Position - root.Position).Magnitude
    if style.range > 0 and studs > style.range then return end
    local low, high, visible = get_bounding_box(instance)
    if not visible then return end
    local a, b = vec(round(low.X), round(low.Y)), vec(round(high.X), round(high.Y))
    if b.X <= a.X or b.Y <= a.Y then return end
    local x = round((a.X+b.X)/2)
    if data.box and esplib.box.enabled then box(data, a, b) end
    if data.box and style.highlight then
        if not data.highlight then
            local h = Instance.new("Highlight")
            h.DepthMode = Enum.HighlightDepthMode.Occluded
            h.Adornee, h.Parent = instance, instance
            data.highlight = h
        end
        local h = data.highlight
        h.FillColor, h.OutlineColor = style.tint, style.accent
        h.FillTransparency, h.OutlineTransparency = 1-style.opacity/100, style.rim and 0 or 1
        h.Enabled, data.lit = true, true
    end
    local hp = esplib.healthbar
    if data.healthbar and hp.enabled and humanoid and humanoid.MaxHealth > 0 then
        local pct = math.clamp(humanoid.Health/humanoid.MaxHealth,0,1)
        local width, height = style.width, b.Y-a.Y
        local left = a.X-style.barGap-width-1
        rect(data,"track",vec(left-1,a.Y-1),vec(width+2,height+2),hp.outline,3,true,1)
        if pct > 0 then
            local amount = math.max(1,round(height*pct))
            local color = style.dynamic and Color3.fromHSV(pct/3,0.8,1) or hp.fill
            rect(data,"hp",vec(left,b.Y-amount),vec(width,amount),color,4,true,1)
        end
    end
    local name, dist = esplib.name, esplib.distance
    if data.name and name.enabled then
        local title = player and (style.display and player.DisplayName or player.Name) or instance.Name
        label(data,"name",title,name.fill,name.size,x,a.Y-style.gap,true)
    end
    if data.name and style.state and humanoid then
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
        label(data,"tool",tool and tool.Name or "none",style.weaponColor,dist.size,x,y)
    end
    local tracer = esplib.tracer
    if data.tracer and tracer.enabled then
        local start, target = origin(), (a+b)/2
        line(data,"lineBack",start,target,tracer.outline,3,1)
        line(data,"line",start,target,tracer.fill,1,2)
    end
end

function espfunctions.remove(instance)
    local data = espinstances[instance]
    if not data then return end
    for _, entry in pairs(data.objects) do entry.object:Remove() end
    if data.highlight then data.highlight:Destroy() end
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
            for _, entry in pairs(data.objects) do
                if entry.frame ~= data.frame then entry.object.Visible = false end
            end
            if data.highlight and not data.lit then data.highlight.Enabled = false end
        end
    end
end
local controls = {}
local function set(id, value)
    local control = controls[id]
    if type(value) == "boolean" then control.enabled = value end
    control.set(value)
end

local function preset(name)
    local colors = palettes[name]
    for i, id in ipairs({"edge","tint","title","rangeColor","toolColor"}) do
        set(id, colors[i])
    end
    set("accent", colors[1])
    set("hpColor", colors[1])
    set("dynamic", false)
    set("state", name == "Ice")
    set("weapon", name ~= "Ice")
    set("units", name == "Rose" and "Studs" or "Meters")
    set("opacity", name == "Rose" and 54 or 38)
    set("rim", name == "Ice")
    set("font", name == "Ice" and "Pixel" or "UI")
end

function espfunctions.show_settings()
    if window then window.set_menu_visibility(true); return window end
    ui = options.atlanta or assert(loadstring(game:HttpGet(
        "https://raw.githubusercontent.com/eduardonash/esp-lib.lua/79bc7b6e0675cc37be31785b5cf290acf4f312d8/atlanta-ui.lua"
    )))()
    local view = workspace.CurrentCamera.ViewportSize
    local width = math.clamp(view.X-32, 440, 604)
    local height = math.clamp(view.Y-112, 330, 442)
    window = ui:window({name = "Player ESP   |   Right Shift", size = UDim2.fromOffset(width,height)})
    local watermark = ui:watermark({default="Player ESP"})
    local perf = {enabled=false}
    watermark.set_visible(false)
    local frames, start = 0, os.clock()
    ui:connection(run_service.RenderStepped, function()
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
    local firstTab
    local function columns(title)
        local tab = window:tab({name = title})
        firstTab = firstTab or tab
        return tab:column(), tab:column()
    end
    local function section(col, title) return col:section({name = title}) end
    -- Atlanta color pickers attach to a label. Fold each row with its parent.
    local rows = {}
    local function refresh()
        for _, row in ipairs(rows) do
            local visible = true
            local parent = row.parent
            while parent do
                if not parent.object[parent.key] then visible = false; break end
                parent = parent.parent
            end
            row.control.set_element_visible(visible)
        end
    end
    local function bind(group, kind, id, title, obj, key, args)
        local p = args or {}
        p.name, p.flag = title, "overlay_"..id
        p.default, p.enabled, p.color = obj[key], obj[key], obj[key]
        p.callback = function(value)
            obj[key] = value
            if id == "watermark" then watermark.set_visible(value) end
            if kind == "toggle" then refresh() end
        end
        local host = group.sectionHost or group
        local row
        if kind == "colorpicker" then
            row = host:label({name=title})
            controls[id] = row:colorpicker(p)
        else
            row = host[kind](host, p)
            controls[id] = row
        end
        if group.sectionHost then
            table.insert(rows,{parent=group,control=row})
        end
    end
    local function toggle(group,id,title,obj,key)
        bind(group,"toggle",id,title,obj or style,key or id)
    end
    local function color(group,id,title,obj,key)
        bind(group,"colorpicker",id,title,obj or style,key or id)
    end
    local function slider(group,id,title,min,max,obj,key)
        bind(group,"slider",id,title,obj or style,key or id,{min=min,max=max,interval=1})
    end
    local function choice(group,id,title,items,obj,key)
        bind(group,"dropdown",id,title,obj or style,key or id,{items=items})
    end
    local function feature(group,id,title,obj,key)
        toggle(group,id,title,obj,key)
        return {sectionHost=group.sectionHost or group, parent=group.sectionHost and group,
            object=obj or style, key=key or id}
    end

    local left, right = columns("Players")
    local general = section(left,"Player ESP")
    toggle(general,"enabled","Enable ESP")
    toggle(general,"team","Team Check")
    toggle(general,"dead","Show Dead Players")
    slider(general,"range","Max Studs (0 = All)",0,5000)
    local themes = section(left,"Style Presets")
    themes:button_holder({})
    for _, name in ipairs({"Ice","Rose","Neon"}) do
        themes:button({name=name, callback=function() preset(name) end})
    end

    local light = feature(section(right,"Character"),"highlight","Highlight")
    color(light,"tint","Fill Color")
    slider(light,"opacity","Fill Opacity (%)",0,100)
    local rim = feature(light,"rim","Outline")
    color(rim,"accent","Outline Color")
    local traces = feature(section(right,"Tracers"),"lines","Show Tracers",esplib.tracer,"enabled")
    choice(traces,"from","Origin",{"mouse","top","center","bottom","head"},esplib.tracer,"from")
    color(traces,"traceColor","Tracer Color",esplib.tracer,"fill")
    local menu = general
    toggle(menu,"watermark","Show FPS and Ping",perf,"enabled")
    menu:button_holder({})
    menu:button({name="Hide Menu (Right Shift)",callback=function() window.set_menu_visibility(false) end})

    left, right = columns("Boxes & Health")
    local frame = feature(section(left,"Box ESP"),"boxes","Show Boxes",esplib.box,"enabled")
    if not options.disableCorners then
        choice(frame,"type","Box Type",{"normal","corner"},esplib.box,"type")
    end
    color(frame,"edge","Box Color",esplib.box,"fill")
    color(frame,"outline","Outline Color",esplib.box,"outline")
    slider(frame,"shade","Fill Opacity (%)",0,100)
    local hp = feature(section(right,"Health Bar"),"health","Show Health Bar",esplib.healthbar,"enabled")
    toggle(hp,"dynamic","Color by Health")
    color(hp,"hpColor","Fixed Color",esplib.healthbar,"fill")
    slider(hp,"width","Bar Width (px)",1,6)
    slider(hp,"barGap","Bar Spacing (px)",2,12)
    local align = section(left,"Position and Scale")
    controls.padding = align:slider({name="Box Scale",flag="overlay_padding",min=100,max=160,
        default=round((esplib.box.padding or 1)*100),suffix="%",
        callback=function(n) esplib.box.padding = n/100 end})
    for _, axis in ipairs({"X","Y"}) do
        controls[axis] = align:slider({name=axis.." Offset",flag="overlay_"..axis,min=-100,max=100,
            default=esplib.offset[axis],suffix="px",callback=function(n)
                local old = esplib.offset
                esplib.offset = axis=="X" and vec(n,old.Y) or vec(old.X,n)
            end})
    end
    align:button_holder({})
    align:button({name="Reset Position and Scale",callback=function()
        set("X",0); set("Y",0); set("padding",104)
    end})
    left, right = columns("Text")
    local text = section(left,"Font and Spacing")
    choice(text,"font","Font",{"Pixel","UI","System","Monospace"})
    toggle(text,"stroke","Text Outline")
    slider(text,"gap","Box Padding (px)",3,16)
    slider(text,"leading","Line Spacing (px)",2,12)
    local title = feature(section(left,"Name Tags"),"names","Show Names",esplib.name,"enabled")
    toggle(title,"display","Use Display Name")
    color(title,"title","Name Color",esplib.name,"fill")
    slider(title,"titleSize","Name Size",9,24,esplib.name,"size")
    local footer = section(right,"Distance and Tool")
    local distance = feature(footer,"distance","Show Distance",esplib.distance,"enabled")
    choice(distance,"units","Units",{"Meters","Studs"})
    color(distance,"rangeColor","Distance Color",esplib.distance,"fill")
    local tool = feature(footer,"weapon","Show Equipped Tool")
    color(tool,"toolColor","Tool Color",style,"weaponColor")
    slider(footer,"footerSize","Text Size",9,24,esplib.distance,"size")
    local flag = feature(section(right,"Movement"),"state","Show Movement State")
    color(flag,"flagColor","State Color")
    slider(flag,"flagSize","State Size",9,20)
    keyConnection = user_input_service.InputBegan:Connect(function(input, consumed)
        if not consumed and input.KeyCode == Enum.KeyCode.RightShift then
            window.set_menu_visibility(not window.opened)
        end
    end)
    if options.preset and palettes[options.preset] then preset(options.preset) end
    refresh()
    firstTab.open_tab()
    return window
end

function espfunctions.unload()
    if keyConnection then keyConnection:Disconnect(); keyConnection = nil end
    if ui then ui:unload_menu(); window, ui = nil, nil end

    if renderKey then run_service:UnbindFromRenderStep(renderKey); renderKey = nil end
    for instance in pairs(espinstances) do espfunctions.remove(instance) end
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
