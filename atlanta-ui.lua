-- Atlanta UI adapted from the supplied library for the player overlay.
-- variables
local uis = cloneref(game:GetService("UserInputService"))
local players = cloneref(game:GetService("Players"))
local ws = cloneref(game:GetService("Workspace"))
local http_service = cloneref(game:GetService("HttpService"))
local gui_service = cloneref(game:GetService("GuiService"))
local lighting = cloneref(game:GetService("Lighting"))
local run = cloneref(game:GetService("RunService"))
local stats = cloneref(game:GetService("Stats"))
local coregui = cloneref(game:GetService("CoreGui"))
local debris = cloneref(game:GetService("Debris"))
local tween_service = cloneref(game:GetService("TweenService"))
local sound_service = cloneref(game:GetService("SoundService"))
local starter_gui = cloneref(game:GetService("StarterGui"))
local rs = cloneref(game:GetService("ReplicatedStorage"))

local vec2 = Vector2.new
local vec3 = Vector3.new
local dim2 = UDim2.new
local dim = UDim.new
local rect = Rect.new
local cfr = CFrame.new
local empty_cfr = cfr()
local point_object_space = empty_cfr.PointToObjectSpace
local angle = CFrame.Angles
local dim_offset = UDim2.fromOffset

local color = Color3.new
local hsv = Color3.fromHSV
local rgb = Color3.fromRGB
local hex = Color3.fromHex
local rgbseq = ColorSequence.new
local rgbkey = ColorSequenceKeypoint.new
local numseq = NumberSequence.new
local numkey = NumberSequenceKeypoint.new

local camera = ws.CurrentCamera
local lp = players.LocalPlayer
local mouse = lp:GetMouse()
local gui_offset = gui_service:GetGuiInset().Y

local max = math.max
local floor = math.floor
local min = math.min
local abs = math.abs
local noise = math.noise
local rad = math.rad
local random = math.random
local pow = math.pow
local sin = math.sin
local pi = math.pi
local tan = math.tan
local atan2 = math.atan2
local cos = math.cos
local round = math.round;
local clamp = math.clamp;
local ceil = math.ceil;
local sqrt = math.sqrt;
local acos = math.acos;

local insert = table.insert
local find = table.find
local remove = table.remove
local concat = table.concat
--

-- library init
local library = {
    directory = "raeleigh",
    folders = {
        "/fonts",
        "/configs",
        "/images"
    },
    flags = {},
    config_flags = {},
    visible_flags = {},
    guis = {},
    connections = {},
    notifications = {},
    playerlist_data = {},

    current_tab,
    current_element_open,
    dock_button_holder,
    old_config;
    font,
    keybind_list,
    binds = {},

    copied_flag;
    is_rainbow;

    display_orders = 0;
}

local flags = library.flags
local config_flags = library.config_flags

local themes = {
    preset = {
        ["outline"] = hex("#0A0A0A"), --
        ["inline"] = hex("#2D2D2D"), --
        ["accent"] = hex("#829FF2"), --
        ["high_contrast"] = hex("#141414"),
        ["low_contrast"] = hex("#1E1E1E"),
        ["text"] = hex("#DEDFE6"),
        ["text_outline"] = rgb(0, 0, 0),
        ["glow"] = hex("#829FF2"),
    },

    utility = {
        ["outline"] = {
            ["BackgroundColor3"] = {},
            ["Color"] = {},
        },
        ["inline"] = {
            ["BackgroundColor3"] = {},
            ["ImageColor3"] = {},
        },
        ["accent"] = {
            ["BackgroundColor3"] = {},
            ["TextColor3"] = {},
            ["ImageColor3"] = {},
            ["ScrollBarImageColor3"] = {}
        },
        ["contrast"] = {
            ["Color"] = {},
        },
        ["text"] = {
            ["TextColor3"] = {},
        },
        ["text_outline"] = {
            ["Color"] = {},
        },
        ["glow"] = {
            ["ImageColor3"] = {},
        },
        ["high_contrast"] = {
            ["BackgroundColor3"] = {},
        },
        ["low_contrast"] = {
            ["BackgroundColor3"] = {},
        }
    },

    find = {
        ["Frame"] = "BackgroundColor3",
        ["TextLabel"] = "TextColor3",
        ["UIGradient"] = "Color",
        ["UIStroke"] = "Color",
        ["ImageLabel"] = "ImageColor3",
        ["TextButton"] = "BackgroundColor3",
        ["ScrollingFrame"] = "ScrollBarImageColor3"
    }
}

local keys = {
    [Enum.KeyCode.LeftShift] = "LS",
    [Enum.KeyCode.RightShift] = "RS",
    [Enum.KeyCode.LeftControl] = "LC",
    [Enum.KeyCode.RightControl] = "RC",
    [Enum.KeyCode.Insert] = "INS",
    [Enum.KeyCode.Backspace] = "BS",
    [Enum.KeyCode.Return] = "Ent",
    [Enum.KeyCode.LeftAlt] = "LA",
    [Enum.KeyCode.RightAlt] = "RA",
    [Enum.KeyCode.CapsLock] = "CAPS",
    [Enum.KeyCode.One] = "1",
    [Enum.KeyCode.Two] = "2",
    [Enum.KeyCode.Three] = "3",
    [Enum.KeyCode.Four] = "4",
    [Enum.KeyCode.Five] = "5",
    [Enum.KeyCode.Six] = "6",
    [Enum.KeyCode.Seven] = "7",
    [Enum.KeyCode.Eight] = "8",
    [Enum.KeyCode.Nine] = "9",
    [Enum.KeyCode.Zero] = "0",
    [Enum.KeyCode.KeypadOne] = "Num1",
    [Enum.KeyCode.KeypadTwo] = "Num2",
    [Enum.KeyCode.KeypadThree] = "Num3",
    [Enum.KeyCode.KeypadFour] = "Num4",
    [Enum.KeyCode.KeypadFive] = "Num5",
    [Enum.KeyCode.KeypadSix] = "Num6",
    [Enum.KeyCode.KeypadSeven] = "Num7",
    [Enum.KeyCode.KeypadEight] = "Num8",
    [Enum.KeyCode.KeypadNine] = "Num9",
    [Enum.KeyCode.KeypadZero] = "Num0",
    [Enum.KeyCode.Minus] = "-",
    [Enum.KeyCode.Equals] = "=",
    [Enum.KeyCode.Tilde] = "~",
    [Enum.KeyCode.LeftBracket] = "[",
    [Enum.KeyCode.RightBracket] = "]",
    [Enum.KeyCode.RightParenthesis] = ")",
    [Enum.KeyCode.LeftParenthesis] = "(",
    [Enum.KeyCode.Semicolon] = ",",
    [Enum.KeyCode.Quote] = "'",
    [Enum.KeyCode.BackSlash] = "\\",
    [Enum.KeyCode.Comma] = ",",
    [Enum.KeyCode.Period] = ".",
    [Enum.KeyCode.Slash] = "/",
    [Enum.KeyCode.Asterisk] = "*",
    [Enum.KeyCode.Plus] = "+",
    [Enum.KeyCode.Period] = ".",
    [Enum.KeyCode.Backquote] = "`",
    [Enum.UserInputType.MouseButton1] = "MB1",
    [Enum.UserInputType.MouseButton2] = "MB2",
    [Enum.UserInputType.MouseButton3] = "MB3",
    [Enum.KeyCode.Escape] = "ESC",
    [Enum.KeyCode.Space] = "SPC",
}

library.__index = library

-- The 12px face has 64 font units per displayed pixel. U+0020 is
-- glyph 1 in this release, the only ASCII advance off that grid.
local function alignSpaces(bytes)
    local head, metrics, record
    for offset = 12, 12 + (string.unpack(">I2",bytes,5)-1)*16, 16 do
        local tag = bytes:sub(offset+1,offset+4)
        if tag == "head" then head = string.unpack(">I4",bytes,offset+9) end
        if tag == "hmtx" then
            metrics = string.unpack(">I4",bytes,offset+9)
            record = offset
        end
    end
    assert(head and metrics and #bytes == 292976, "Unexpected fs Tahoma file")
    local sum = string.unpack(">I4",bytes,record+5)
    local adjustment = string.unpack(">I4",bytes,head+9)
    assert(sum == 4162907328 and string.unpack(">I2",bytes,metrics+5) == 160,
        "Unexpected fs Tahoma spacing")
    local function replace(offset,format,value)
        local chunk = string.pack(format,value)
        bytes = bytes:sub(1,offset)..chunk..bytes:sub(offset+#chunk+1)
    end
    -- Change only the space advance, from 2.5 to 3 pixels. Its high
    -- word changes once in hmtx and once in the table directory.
    local delta = (192-160)*65536
    replace(metrics+4,">I2",192)
    replace(record+4,">I4",(sum+delta)%2^32)
    replace(head+8,">I4",(adjustment-2*delta)%2^32)
    return bytes
end

local fontOK, fontErr = pcall(function()
    local dir = "AtlantaESP"
    if not isfolder(dir) then makefolder(dir) end
    local fontPath = dir .. "/fs-tahoma-grid.ttf"
    local descriptor = dir .. "/fs-tahoma-grid.font"
    local function verifiedCache()
        if not isfile(fontPath) then return false end
        local bytes = readfile(fontPath)
        -- Pinned font's hmtx checksum and space advance (zero-based offsets 112 and 412).
        return #bytes == 292976 and string.unpack(">I4",bytes,113) == 4165004480
            and string.unpack(">I2",bytes,413) == 192
    end
    if not verifiedCache() then
        local fontBytes = game:HttpGet("https://raw.githubusercontent.com/i77lhm/storage/9010ac4b563169d4e83126ab90e32796778a8570/fonts/fs-tahoma-8px.ttf")
        writefile(fontPath,alignSpaces(fontBytes))
    end
    local asset = getcustomasset(fontPath)
    local json = http_service:JSONEncode({name="AtlantaTahoma",faces={{
        name="Regular",weight=400,style="normal",assetId=asset
    }}})
    if not isfile(descriptor) or readfile(descriptor) ~= json then writefile(descriptor,json) end
    local face = Font.new(getcustomasset(descriptor),Enum.FontWeight.Regular,Enum.FontStyle.Normal)
    local sample = Instance.new("TextLabel")
    sample.FontFace, sample.Text = face, "Player ESP"
    game:GetService("ContentProvider"):PreloadAsync({sample},function(path,status)
        if path == face.Family then library.fontStatus = status.Name end
    end)
    sample:Destroy()
    assert(library.fontStatus == "Success", "Could not preload Tahoma")
    library.font = face
end)
if not fontOK then
    warn("Atlanta font: "..tostring(fontErr))
    library.font = Font.fromEnum(Enum.Font.Code)
end
local config_holder
--

-- library functions
-- misc functions
    function library:hoverify(hover, parent)
        local hover_instance = library:create("Frame", {
            Parent = parent,
            BackgroundTransparency = 1,
            BorderColor3 = rgb(0, 0, 0),
            Size = dim2(1, 0, 1, 0),
            BorderSizePixel = 0,
            BackgroundColor3 = themes.preset.accent,
            ZIndex = 1;
        }) library:apply_theme(hover_instance, "accent", "BackgroundColor3")

        hover.MouseEnter:Connect(function()
            library:tween(hover_instance, {
                BackgroundTransparency = 0,
            })
        end)

        hover.MouseLeave:Connect(function()
            library:tween(hover_instance, {
                BackgroundTransparency = 1,
            })
        end)

        return hover_instance;
    end

    function library:hovering(Object)
        if type(Object) == "table" then
            local Pass = false;

            for _,obj in Object do
                if library:hovering(obj) then
                    Pass = true
                    return Pass
                end
            end
        else
            local y_cond = Object.AbsolutePosition.Y <= mouse.Y and mouse.Y <= Object.AbsolutePosition.Y + Object.AbsoluteSize.Y
            local x_cond = Object.AbsolutePosition.X <= mouse.X and mouse.X <= Object.AbsolutePosition.X + Object.AbsoluteSize.X

            return (y_cond and x_cond)
        end
    end

    function library:make_resizable(frame)
        local Frame = Instance.new("TextButton")
        Frame.Position = dim2(1, -10, 1, -10)
        Frame.BorderColor3 = rgb(0, 0, 0)
        Frame.Size = dim2(0, 10, 0, 10)
        Frame.BorderSizePixel = 0
        Frame.BackgroundColor3 = rgb(255, 255, 255)
        Frame.Parent = frame
        Frame.BackgroundTransparency = 1
        Frame.Text = ""

        local resizing = false
        local start_size
        local start
        local og_size = frame.Size

        Frame.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                resizing = true
                start = input.Position
                start_size = frame.Size
            end
        end)

        Frame.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                resizing = false
            end
        end)

        library:connection(uis.InputChanged, function(input, game_event)
            if resizing and input.UserInputType == Enum.UserInputType.MouseMovement then
                local viewport_x = camera.ViewportSize.X
                local viewport_y = camera.ViewportSize.Y

                local current_size = dim2(
                    start_size.X.Scale,
                    math.clamp(
                        start_size.X.Offset + (input.Position.X - start.X),
                        og_size.X.Offset,
                        viewport_x
                    ),
                    start_size.Y.Scale,
                    math.clamp(
                        start_size.Y.Offset + (input.Position.Y - start.Y),
                        og_size.Y.Offset,
                        viewport_y
                    )
                )
                frame.Size = current_size
            end
        end)
    end

    function library:draggify(frame)
        local dragging = false
        local start_size = frame.Position
        local start

        frame.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = true
                start = input.Position
                start_size = frame.Position

                if library.current_element_open then
                    library.current_element_open.set_visible(false)
                    library.current_element_open.open = false
                    library.current_element_open = nil
                end

                if frame.Parent:IsA("ScreenGui") and frame.Parent.DisplayOrder ~= 999999 then
                    library.display_orders += 1 -- shit code
                    frame.Parent.DisplayOrder = library.display_orders
                end
            end
        end)

        frame.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = false
            end
        end)

        library:connection(uis.InputChanged, function(input, game_event)
            if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
                local viewport_x = camera.ViewportSize.X
                local viewport_y = camera.ViewportSize.Y

                if frame:GetAttribute("FreeDrag") then
                    frame.Position = start_size + dim_offset(input.Position.X-start.X, input.Position.Y-start.Y)
                    return
                end
                local current_position = dim2(
                    0,
                    clamp(
                        start_size.X.Offset + (input.Position.X - start.X),
                        0,
                        math.max(0,viewport_x - frame.AbsoluteSize.X)
                    ),
                    0,
                    clamp(
                        start_size.Y.Offset + (input.Position.Y - start.Y),
                        0,
                        math.max(0,viewport_y - frame.AbsoluteSize.Y)
                    )
                )

                frame.Position = current_position
            end
        end)
    end

    function library:new_drawing(class, properties)
        local ins = Drawing.new(class)

        for _, v in next, properties do
            ins[_] = v
        end

        insert(raeleigh.drawings, ins)

        return ins
    end

    function library:new_item(class, properties)
        local ins = Instance.new(class)

        for _, v in next, properties do
            ins[_] = v
        end

        insert(raeleigh.instances, ins)

        return ins
    end

    function library:convert_enum(enum)
        local enum_parts = {}

        for part in string.gmatch(enum, "[%w_]+") do
            insert(enum_parts, part)
        end

        local enum_table = Enum
        for i = 2, #enum_parts do
            local enum_item = enum_table[enum_parts[i]]

            enum_table = enum_item
        end

        return enum_table
    end

    function library:tween(obj, properties)
        local tween = tween_service:Create(obj, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, 0, false, 0), properties):Play()

        return tween
    end

    function library:config_list_update()
        if not config_holder then return end

        local list = {}

        for idx, file in next, listfiles(library.directory .. "/configs") do
            local name = string.sub(file:gsub(library.directory .. "/configs\\", ""):gsub(library.directory .. "\\configs\\", ""), 1, -5)
            list[#list + 1] = name
        end

        config_holder.refresh_options(list)
    end

    function library:get_config()
        local Config = {}

        for _, v in flags do
            if type(v) == "table" and v.key then
                Config[_] = {active = v.active, mode = v.mode, key = tostring(v.key)}
            elseif type(v) == "table" and v["Transparency"] and v["Color"] then
                Config[_] = {Transparency = v["Transparency"], Color = v["Color"]:ToHex()}
            else
                Config[_] = v
            end
        end

        return http_service:JSONEncode(Config)
    end

    function library:load_config(config_json)
        local config = http_service:JSONDecode(config_json)

        for _, v in next, config do
            local function_set = library.config_flags[_]

            if function_set then
                if type(v) == "table" and v["Transparency"] and v["Color"] then
                    function_set(hex(v["Color"]), v["Transparency"])
                elseif type(v) == "table" and v["active"] then
                    function_set(v)
                else
                    function_set(v)
                end
            end
        end
    end

    function library:round(number, float)
        local multiplier = 1 / (float or 1)

        return floor(number * multiplier + 0.5) / multiplier
    end

    function library:apply_theme(instance, theme, property)
        insert(themes.utility[theme][property], instance)
    end

-- Each swatch uses one hue throughout the interface. The first entry
-- preserves the release colors and doubles as a reset.
local palettes = {
    -- Name          Accent    Glow      Inline    Top      Bottom    Text      Outline   Text outline
    {"Atlanta",     "6078BE", "6078BE", "2D2D2D", "1E1E1E", "141414", "B4B4B4", "0A0A0A", "000000"},
    {"Glacier",     "74DDFF", "13BFFF", "304B60", "172938", "0E1823", "DAF4FF", "050E16", "020B12"},
    {"Cobalt",      "719FFF", "306AFF", "313F65", "192442", "0F1429", "DBE6FF", "060A19", "030612"},
    {"Ultraviolet", "B18AFF", "853DFF", "493769", "291F40", "171126", "EDE4FF", "0D071B", "090411"},
    {"Orchid",      "EC82FF", "DC32FF", "56345F", "311C39", "1C1024", "F9DFFF", "100716", "09030D"},
    {"Bubblegum",   "FF78B5", "FF328D", "64354D", "391D2D", "230F1B", "FFE4F1", "140811", "0E0309"},
    {"Bordeaux",    "B63F68", "852345", "401126", "1D0711", "17040C", "E6D9E0", "0E0208", "000000"},
    {"Crimson",     "FF5269", "FF183C", "602934", "341820", "1D0E14", "FFE0E4", "110509", "0C0204"},
    {"Ember",       "FF914A", "FF5C13", "5F3D2C", "352219", "20140F", "FFEBDD", "130A06", "0C0602"},
    {"Gold",        "FFD253", "FFAC0A", "58482C", "302818", "1C180F", "FFF1CC", "100D06", "080600"},
    {"Toxic",       "BCFA45", "9EEF00", "414F26", "242E15", "141B0C", "EFFFD0", "0B1004", "050800"},
    {"Emerald",     "44F399", "00DA72", "23503C", "142E23", "0B1C15", "D9FFEB", "040F0A", "010805"},
    {"Aquamarine",  "36F6E1", "00DDCB", "255051", "122E30", "0A1B1D", "D7FFFA", "031012", "010808"},
    {"Platinum",    "F2F5FF", "BBC4DC", "434957", "272B34", "15181F", "E5E9F3", "090B10", "000000"},
}
local themeKeys = {"accent","glow","inline","low_contrast","high_contrast","text","outline","text_outline"}
local themeFlags = {"Accent","Glow","Inline","low_contrast","high_contrast","Main","Outline","Text Outline"}
-- Selected text needs more contrast than a filled swatch.
local function accentText(color)
    if color:ToHex():upper() == "B63F68" then return hex("F482A7") end
    return color
end
local refreshSwatches

function library:apply_preset(name)
    for _, palette in ipairs(palettes) do
        if palette[1] == name then
            for i, flag in ipairs(themeFlags) do
                local rainbow = self.config_flags[flag .. "_RAINBOW_FLAG"]
                if rainbow then rainbow(false) end
                self.config_flags[flag](hex(palette[i+1]), 1)
            end
            return true
        end
    end
    return false
end

local function paletteRow(section)
    local row = library:create("Frame", {
        Parent=section.holder, Name="ThemePresets", Size=dim2(1,-8,0,20),
        BackgroundTransparency=1,
    })
    local title = library:create("TextLabel", {
        Parent=row, Name="CurrentPreset", FontFace=library.font, TextSize=12,
        TextColor3=themes.preset.text, TextXAlignment=Enum.TextXAlignment.Left,
        Position=dim2(0,2,0,0), Size=dim2(0,91,1,0), BackgroundTransparency=1,
    })
    local markers = {}
    local selected = "Atlanta"
    local hover
    local function caption()
        title.Text = hover or selected
    end
    for i, palette in ipairs(palettes) do
        local name = palette[1]
        local swatch = library:create("ImageButton", {
            Parent=row, Name=name, Image="", AutoButtonColor=false, BorderSizePixel=0,
            BackgroundColor3=hex(palette[2]), Position=dim2((i-1)/#palettes,94*(1-(i-1)/#palettes),0,1),
            Size=dim2(1/#palettes,-94/#palettes-3,0,13),
        })
        library:create("UIStroke",{Parent=swatch,Color=rgb(5,5,8),Thickness=1})
        markers[i] = library:create("Frame",{
            Parent=swatch, Name="Selected", BorderSizePixel=0, BackgroundColor3=hex(palette[7]),
            Size=dim2(1,0,0,2), Position=dim2(0,0,1,3),
        })
        library:connection(swatch.MouseEnter,function() hover=name; caption() end)
        library:connection(swatch.MouseLeave,function() hover=nil; caption() end)
        library:connection(swatch.Activated,function() library:apply_preset(name) end)
    end
    refreshSwatches = function()
        selected = "Custom"
        for i, palette in ipairs(palettes) do
            local matches = true
            for j,key in ipairs(themeKeys) do
                if themes.preset[key]:ToHex():upper() ~= palette[j+1] then
                    matches = false
                    break
                end
            end
            markers[i].Visible = matches
            if matches then selected = palette[1] end
        end
        caption()
    end
    refreshSwatches()
end


    function library:update_theme(theme, color)
        for _, property in next, themes.utility[theme] do

            for m, object in next, property do
                local label = theme == "accent" and _ == "TextColor3"
                local previous = label and accentText(themes.preset.accent) or themes.preset[theme]
                if object[_] == previous or object.ClassName == "UIGradient" then
                    object[_] = label and accentText(color) or color
                end
            end
        end

        themes.preset[theme] = color
        if refreshSwatches then refreshSwatches() end
        if self.on_theme_changed then self.on_theme_changed(themes.preset) end
    end

    function library:theme_colors() return themes.preset end

    function library:theme_chart(section)
        paletteRow(section)
        local labels = {"Accent", "Glow", "Inner Border", "Background Top", "Background Bottom",
            "Text", "Outer Border", "Text Outline"}
        for i, key in ipairs(themeKeys) do
            section:label({name=labels[i]}):colorpicker({
                name=labels[i], flag=themeFlags[i], color=themes.preset[key],
                callback=function(color)
                    library:update_theme(key,color)
                    if key == "low_contrast" or key == "high_contrast" then
                        library:update_theme("contrast",rgbseq{
                            rgbkey(0,themes.preset.low_contrast), rgbkey(1,themes.preset.high_contrast)
                        })
                    end
                end,
            })
        end
    end

    function library:connection(signal, callback)
        local connection = signal:Connect(callback)

        insert(library.connections, connection)

        return connection
    end

    function library:apply_stroke(parent)
        local stroke = library:create("UIStroke", {
            Name = "AtlantaTextStroke",
            Parent = parent,
            Color = themes.preset.text_outline,
            LineJoinMode = Enum.LineJoinMode.Miter
        })

        library:apply_theme(stroke, "text_outline", "Color")
    end

    function library:create(instance, options)
        if instance == "UIStroke" and options.Parent and not options.ApplyStrokeMode then
            local existing = options.Parent:FindFirstChild("AtlantaTextStroke")
            if existing then return existing end
        end
        local ins = Instance.new(instance)

        for prop, value in next, options do
            ins[prop] = value
        end

        if instance == "TextLabel" or instance == "TextButton" or instance == "TextBox" then
            library:apply_theme(ins, "text", "TextColor3")
            library:apply_stroke(ins)
        elseif instance == "ScreenGui" then
            insert(library.guis, ins)
        end

        return ins
    end

--

-- elements
    local tooltip_sgui = library:create("ScreenGui", {
        Enabled = true,
        Parent = gethui(),
        Name = "",
        DisplayOrder = 500,
    })

    function library:tool_tip(options)
        local cfg = {
            name = options.name or "hi",
            path = options.path or nil,
        }

        if cfg.path then
            local watermark_outline = library:create("Frame", {
                Parent = tooltip_sgui,
                Name = "",
                Size = dim2(0, 0, 0, 22),
                Position = dim2(0, 500, 0, 300),
                BorderColor3 = rgb(0, 0, 0),
                BorderSizePixel = 0,
                Visible = false,
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundColor3 = themes.preset.outline
            })

            local watermark_inline = library:create("Frame", {
                Parent = watermark_outline,
                Name = "",
                Position = dim2(0, 1, 0, 1),
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, -2, 1, -2),
                BorderSizePixel = 0,
                BackgroundColor3 = themes.preset.inline
            })

            local watermark_background = library:create("Frame", {
                Parent = watermark_inline,
                Name = "",
                Position = dim2(0, 1, 0, 1),
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, -2, 1, -2),
                BorderSizePixel = 0,
                BackgroundColor3 = rgb(255, 255, 255)
            })

            local UIGradient = library:create("UIGradient", {
                Parent = watermark_background,
                Name = "",
                Color = rgbseq{rgbkey(0, rgb(41, 41, 55)), rgbkey(1, rgb(35, 35, 47))}
            }); library:apply_theme(UIGradient, "contrast", "Color")

            local text = library:create("TextLabel", {
                Parent = watermark_background,
                Name = "",
                FontFace = library.font,
                TextColor3 = themes.preset.text,
                BorderColor3 = rgb(0, 0, 0),
                Text = " " .. cfg.name .. " ",
                Size = dim2(0, 0, 1, 0),
                BackgroundTransparency = 1,
                Position = dim2(0, 0, 0, -1),
                BorderSizePixel = 0,
                AutomaticSize = Enum.AutomaticSize.X,
                TextSize = 12,
                BackgroundColor3 = rgb(255, 255, 255)
            })

            local UIStroke = library:create("UIStroke", {
                Parent = text,
                Name = "",
                LineJoinMode = Enum.LineJoinMode.Miter
            })

            cfg.path.MouseEnter:Connect(function()
                watermark_outline.Visible = true
            end)

            cfg.path.MouseLeave:Connect(function()
                watermark_outline.Visible = false
            end)

            library:connection(uis.InputChanged, function(input)
                if watermark_outline.Visible and input.UserInputType == Enum.UserInputType.MouseMovement then
                    watermark_outline.Position = dim_offset(input.Position.X + 10, input.Position.Y + 10)
                end
            end)
        end

        return cfg
    end

    -- Keep Tahoma at native 12px. Resize geometry in whole pixels only.
    local uiPixels = 13
    local stylePanel
    local panels, controls = {}, {}
    local function scaled(n)
        return math.round(n * uiPixels / 12)
    end

    local function sizeControl(item, base)
        local extra = uiPixels - 12
        if item:IsA("UIListLayout") then
            item.Padding = dim(0,4+extra)
        else
            item.Size = dim2(base.X.Scale,base.X.Offset + (base.X.Scale == 0 and 2*extra or 0),
                base.Y.Scale,base.Y.Offset + 2*extra)
        end
    end

    local function fitControl(item)
        local base = item:IsA("UIListLayout") and true or item.Size
        controls[item] = base
        sizeControl(item,base)
    end

    function library:set_ui_size(pixels)
        pixels = math.clamp(math.round(pixels),12,15)
        if pixels == uiPixels then return end
        local ratio = pixels/uiPixels
        uiPixels = pixels
        local pivot = stylePanel and vec2(stylePanel.Position.X.Offset,stylePanel.Position.Y.Offset)
            or camera.ViewportSize/2
        for frame, original in pairs(panels) do
            local old = frame.Position
            local pos = pivot + (vec2(old.X.Offset,old.Y.Offset)-pivot)*ratio
            local size = frame.Size
            local w = math.max(original.X.Offset, math.round(size.X.Offset*ratio))
            local h = math.max(original.Y.Offset, math.round(size.Y.Offset*ratio))
            frame.Size = dim2(size.X.Scale,w,size.Y.Scale,h)
            frame.Position = dim_offset(math.clamp(math.round(pos.X),0,math.max(0,camera.ViewportSize.X-w)),
                math.clamp(math.round(pos.Y),0,math.max(0,camera.ViewportSize.Y-h-60)))
        end
        for item,base in pairs(controls) do
            if item.Parent then sizeControl(item,base) else controls[item] = nil end
        end
    end

    function library:panel(options)
        local cfg = {
            name = options.text or options.name or "Window",
            size = options.size or dim2(0, 530, 0, 590),
            position = options.position or dim2(0, 500, 0, 500),
            anchor_point = options.anchor_point or vec2(0, 0),

            -- button
            image = options.image or "rbxassetid://79856374238119",
            open = options.open or true,

            -- ignore
            items = {},
        }

        local items = cfg.items do
            -- Panel
                items.sgui = library:create("ScreenGui", {
                    Enabled = true,
                    Parent = gethui(),
                    Name = ""
                })

                items.main_holder = library:create("Frame", {
                    Parent = items.sgui,
                    Name = "",
                    AnchorPoint = vec2(cfg.anchor_point.X, cfg.anchor_point.Y),
                    Position = cfg.position,
                    Active = true,
                    BorderColor3 = rgb(0, 0, 0),
                    Size = cfg.size,
                    BorderSizePixel = 0,
                    BackgroundColor3 = themes.preset.outline
                })
                library:draggify(items.main_holder)
                panels[items.main_holder] = cfg.size
                library:make_resizable(items.main_holder)
                items.main_holder.Size = dim2(cfg.size.X.Scale, scaled(cfg.size.X.Offset), cfg.size.Y.Scale, scaled(cfg.size.Y.Offset))

                local Close = library:create( "TextButton" , {
                    Parent = items.main_holder;
                    FontFace = library.font;
                    Name = "\0";
                    AnchorPoint = vec2(1, 0);
                    Active = false;
                    BorderColor3 = rgb(0, 0, 0);
                    Text = "X";
                    Size = dim2(0, 0, 0, 0);
                    Selectable = false;
                    Position = dim2(1, -7, 0, 5);
                    BorderSizePixel = 0;
                    BackgroundTransparency = 1;
                    TextXAlignment = Enum.TextXAlignment.Right;
                    AutomaticSize = Enum.AutomaticSize.XY;
                    TextColor3 = themes.preset.text;
                    TextSize = 12;
                    ZIndex = 100;
                    BackgroundColor3 = rgb(255, 255, 255)
                });

                library:create( "UIStroke" , {
                    Parent = Close
                });

                Close.MouseButton1Click:Connect(function()
                    options.hide()
                end)

                --library:apply_theme(main_holder, "outline", "BackgroundColor3")

                items.window_inline = library:create("Frame", {
                    Parent = items.main_holder,
                    Name = "",
                    Position = dim2(0, 1, 0, 1),
                    BorderColor3 = rgb(0, 0, 0),
                    Size = dim2(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = themes.preset.accent
                })

                library:apply_theme(items.window_inline, "accent", "BackgroundColor3")

                items.window_holder = library:create("Frame", {
                    Parent = items.window_inline,
                    Name = "",
                    Position = dim2(0, 1, 0, 1),
                    BorderColor3 = themes.preset.outline,
                    Size = dim2(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = rgb(255, 255, 255)
                })

                items.UIGradient = library:create("UIGradient", {
                    Parent = items.window_holder,
                    Name = "",
                    Rotation = 90,
                    Color = rgbseq{
                    rgbkey(0, rgb(41, 41, 55)),
                    rgbkey(1, rgb(35, 35, 47))
                }
                })

                library:apply_theme(items.UIGradient, "contrast", "Color")

                items.text = library:create("TextLabel", {
                    Parent = items.window_holder,
                    Name = "",
                    FontFace = library.font,
                    TextColor3 = accentText(themes.preset.accent),
                    BorderColor3 = rgb(0, 0, 0),
                    Text = cfg.name,
                    BackgroundTransparency = 1,
                    Position = dim2(0, 6, 0, 4),
                    Size = dim2(0,0,0,0),
                    TextXAlignment = Enum.TextXAlignment.Left,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.XY,
                    TextSize = 12,
                    BackgroundColor3 = rgb(255, 255, 255)
                }) library:apply_theme(items.text, "accent", "TextColor3")

                items.UIStroke = library:create("UIStroke", {
                    Parent = items.text,
                    Name = "",
                    LineJoinMode = Enum.LineJoinMode.Miter
                })

                items.UIPadding = library:create("UIPadding", {
                    Parent = items.window_holder,
                    Name = "",
                    PaddingBottom = dim(0, 4),
                    PaddingRight = dim(0, 4),
                    PaddingLeft = dim(0, 4)
                })

                items.outline = library:create("Frame", {
                    Parent = items.window_holder,
                    Name = "",
                    Position = dim2(0, 0, 0, 18),
                    BorderColor3 = rgb(0, 0, 0),
                    Size = dim2(1, 0, 1, -18),
                    BorderSizePixel = 0,
                    BackgroundColor3 = themes.preset.inline
                })

                library:apply_theme(items.outline, "inline", "BackgroundColor3")

                items.inline = library:create("Frame", {
                    Parent = items.outline,
                    Name = "",
                    Position = dim2(0, 1, 0, 1),
                    BorderColor3 = rgb(0, 0, 0),
                    Size = dim2(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = themes.preset.outline
                })

                library:apply_theme(items.inline, "outline", "BackgroundColor3")

                items.holder = library:create("Frame", {
                    Parent = items.inline,
                    Name = "",
                    Position = dim2(0, 1, 0, 1),
                    BorderColor3 = rgb(0, 0, 0),
                    Size = dim2(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = rgb(255, 255, 255)
                })

                items.UIGradient = library:create("UIGradient", {
                    Parent = items.holder,
                    Name = "",
                    Rotation = 90,
                    Color = rgbseq{
                        rgbkey(0, rgb(41, 41, 55)),
                        rgbkey(1, rgb(35, 35, 47))
                    }
                })

                library:apply_theme(items.UIGradient, "contrast", "Color")

                items.UIPadding = library:create("UIPadding", {
                    Parent = items.holder,
                    Name = "",
                    PaddingTop = dim(0, 5),
                    PaddingBottom = dim(0, 5),
                    PaddingRight = dim(0, 5),
                    PaddingLeft = dim(0, 5)
                })

                items.glow = library:create("ImageLabel", {
                    Parent = items.main_holder,
                    Name = "",
                    ImageColor3 = themes.preset.glow,
                    ScaleType = Enum.ScaleType.Slice,
                    BorderColor3 = rgb(0, 0, 0),
                    BackgroundColor3 = rgb(255, 255, 255),
                    Visible = true,
                    Image = "http://www.roblox.com/asset/?id=18245826428",
                    BackgroundTransparency = 1,
                    ImageTransparency = 0.93,
                    Position = dim2(0, -20, 0, -20),
                    Size = dim2(1, 40, 1, 40),
                    ZIndex = 2,
                    BorderSizePixel = 0,
                    SliceCenter = rect(vec2(21, 21), vec2(79, 79))
                }) library:apply_theme(items.glow, "glow", "ImageColor3")
            --

            -- Button
        end
        return setmetatable(cfg, library)
    end

    local sgui = library:create("ScreenGui", {
        Enabled = true,
        Parent = gethui(),
        Name = "",
        DisplayOrder = 999999,
    })

    local notif_holder = library:create("ScreenGui", {
        Parent = gethui(),
        Name = "",
        IgnoreGuiInset = true,
        DisplayOrder = 999999,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    })

    function library:fold_elements(origin, elements)
        for _, x in next, elements do
            local flag = library.visible_flags[x]

            if flag then
                flag(flags[origin])
            end
        end
    end

    function library:window(properties)
        local window = {opened = true}
        local opened = {}

        library.cache = library:create("ScreenGui", {
            Enabled = false,
            Parent = gethui(),
            Name = ""
        })

        function window.set_menu_visibility(bool)
            if window.opened == bool then return end
            window.opened = bool

            if bool then
                for _,gui in opened do
                    gui.Enabled = true
                    opened = {}
                end
            else
                for _,gui in library.guis do
                    if gui.Enabled then
                        gui.Enabled = false
                        table.insert(opened, gui)
                    end
                end
            end

            sgui.Enabled = true
            notif_holder.Enabled = true
            tooltip_sgui.Enabled = true
            library.cache.Enabled = false

            for _,tooltip in tooltip_sgui:GetChildren() do
                tooltip.Visible = false;
            end

            if library.current_element_open then
                library.current_element_open.set_visible(false)
                library.current_element_open.open = false
                library.current_element_open = nil
            end
        end

        -- main window
            local main_window = library:panel({
                name = properties.name,
                hide = function() window.set_menu_visibility(false) end,
                size = properties.size,
                position = UDim2.fromOffset(math.floor((camera.ViewportSize.X-properties.size.X.Offset)/2),math.floor((camera.ViewportSize.Y-properties.size.Y.Offset)/2)),
                image = "rbxassetid://98823308062942",
            })

            local items = main_window.items
            window.content = items.holder

            window["tab_holder"] = library:create("Frame", {
                Parent = items.holder,
                Name = " ",
                BackgroundTransparency = 1,
                Size = dim2(1, 0, 0, 22),
                BorderColor3 = rgb(0, 0, 0),
                ZIndex = 5,
                BorderSizePixel = 0,
                BackgroundColor3 = rgb(255, 255, 255)
            })

            library:create("UIListLayout", {
                Parent = window["tab_holder"],
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalFlex = Enum.UIFlexAlignment.Fill,
                Padding = dim(0, 2),
                SortOrder = Enum.SortOrder.LayoutOrder
            })

            local section_holder = library:create("Frame", {
                Parent = items.holder,
                Name = " ",
                BackgroundTransparency = 1,
                Position = dim2(0, -1, 0, 19),
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, 0, 1, -22),
                BorderSizePixel = 0,
                BackgroundColor3 = rgb(255, 255, 255)
            })
            window["section_holder"] = section_holder

            local outline = library:create("Frame", {
                Parent = section_holder,
                Name = "\0",
                Position = dim2(0, 1, 0, 1),
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, 0, 1, 2),
                BorderSizePixel = 0,
                BackgroundColor3 = themes.preset.outline
            })

            library:apply_theme(outline, "outline", "BackgroundColor3")

            local inline = library:create("Frame", {
                Parent = outline,
                Name = "\0",
                Position = dim2(0, 1, 0, 1),
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, -2, 1, -2),
                BorderSizePixel = 0,
                BackgroundColor3 = themes.preset.inline
            })

            library:apply_theme(inline, "inline", "BackgroundColor3")

            local background = library:create("Frame", {
                Parent = inline,
                Name = "\0",
                Position = dim2(0, 1, 0, 1),
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, -2, 1, -2),
                BorderSizePixel = 0,
                BackgroundColor3 = rgb(255, 255, 255)
            })

            library.section_holder = background

            library:create("UIPadding", {
                Parent = background,
                PaddingTop = dim(0, 4),
                PaddingBottom = dim(0, 4),
                PaddingRight = dim(0, 4),
                PaddingLeft = dim(0, 4)
            })

            local UIGradient = library:create("UIGradient", {
                Parent = background,
                Rotation = 90,
                Color = rgbseq{
                    rgbkey(0, rgb(41, 41, 55)),
                    rgbkey(1, rgb(35, 35, 47))
                }
            })

            library:apply_theme(UIGradient, "contrast", "Color")
        --

        window.panel = main_window.items.sgui
        window.root = main_window.items.main_holder
        stylePanel = window.root
        return setmetatable(window, library)
    end
    function library:watermark(options)
        local cfg = {
            default = options.text or options.default or os.date('drain.lol | %b %d %Y | %H:%M')
        }

        local watermark_outline = library:create("Frame", {
            Parent = sgui,
            Name = "",
            BorderColor3 = rgb(0, 0, 0),
            AnchorPoint = vec2(1, 1),
            Position = dim2(1, -20, 0, 20),
            Size = dim2(0, 0, 0, 24),
            BorderSizePixel = 0,
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = themes.preset.outline
        }) library:apply_theme(watermark_outline, "outline", "BackgroundColor3")
        watermark_outline.Position = dim_offset(watermark_outline.AbsolutePosition.X, watermark_outline.AbsolutePosition.Y)
        library:draggify(watermark_outline)

        local watermark_inline = library:create("Frame", {
            Parent = watermark_outline,
            Name = "",
            Position = dim2(0, 1, 0, 1),
            BorderColor3 = rgb(0, 0, 0),
            Size = dim2(1, -2, 1, -2),
            BorderSizePixel = 0,
            BackgroundColor3 = themes.preset.inline
        }) library:apply_theme(watermark_inline, "inline", "BackgroundColor3")

        local watermark_background = library:create("Frame", {
            Parent = watermark_inline,
            Name = "",
            Position = dim2(0, 1, 0, 1),
            BorderColor3 = rgb(0, 0, 0),
            Size = dim2(1, -2, 1, -2),
            BorderSizePixel = 0,
            BackgroundColor3 = rgb(255, 255, 255)
        })

        local UIGradient = library:create("UIGradient", {
            Parent = watermark_background,
            Name = "",
            Rotation = 90,
            Color = rgbseq{
                rgbkey(0, rgb(41, 41, 55)),
                rgbkey(1, rgb(35, 35, 47))
            }
        }) library:apply_theme(UIGradient, "contrast", "Color")

        local text = library:create("TextLabel", {
            Parent = watermark_background,
            Name = "",
            FontFace = library.font,
            TextColor3 = themes.preset.text,
            BorderColor3 = rgb(0, 0, 0),
            Text = "  drain.lol | Beta | Aug 29 2024 | 07:29:00  ",
            Size = dim2(0, 0, 1, 0),
            BackgroundTransparency = 1,
            Position = dim2(0, -1, 0, 1),
            BorderSizePixel = 0,
            AutomaticSize = Enum.AutomaticSize.X,
            TextSize = 12,
            BackgroundColor3 = rgb(255, 255, 255)
        })

        library:create("UIStroke", {
            Parent = text,
            Name = "",
            LineJoinMode = Enum.LineJoinMode.Miter
        })

        local accent = library:create("Frame", {
            Parent = watermark_outline,
            Name = "",
            Position = dim2(0, 2, 0, 2),
            BorderColor3 = rgb(0, 0, 0),
            Size = dim2(1, -4, 0, 2),
            BorderSizePixel = 0,
            BackgroundColor3 = themes.preset.accent
        }) library:apply_theme(accent, "accent", "BackgroundColor3")

        local UIGradient = library:create("UIGradient", {
            Parent = accent,
            Name = "",
            Rotation = 90,
            Color = rgbseq{
                rgbkey(0, rgb(255, 255, 255)),
                rgbkey(1, rgb(167, 167, 167))
            }
        })

        function cfg.change_text(input)
            text.Text = "  ".. input .."  "
        end

        function cfg.set_visible(bool)
            watermark_outline.Visible = bool
        end

        cfg.change_text(cfg.default)

        return cfg

    end

    function library:tab(options)
        local cfg = {
            name = options.name or "tab",
            enabled = false,
        }

        -- button instances
            local tab_holder = library:create("TextButton", {
                Parent = self.tab_holder,
                FontFace = library.font,
                TextColor3 = themes.preset.text,
                BorderColor3 = rgb(0, 0, 0),
                Text = "",
                Name = "\0",
                BorderSizePixel = 0,
                Size = dim2(0, 0, 1, -2),
                ZIndex = 5,
                TextSize = 12,
                BackgroundColor3 = themes.preset.outline,
                AutoButtonColor = false
            }) library:apply_theme(tab_holder, "outline", "BackgroundColor3")

            local inline = library:create("Frame", {
                Parent = tab_holder,
                Size = dim2(1, -2, 1, 0),
                Name = "\0",
                Position = dim2(0, 1, 0, 1),
                BorderColor3 = rgb(0, 0, 0),
                ZIndex = 5,
                BorderSizePixel = 0,
                BackgroundColor3 = themes.preset.inline
            }) library:apply_theme(inline, "inline", "BackgroundColor3")

            local background = library:create("Frame", {
                Parent = inline,
                Size = dim2(1, -2, 1, -1),
                Name = "\0",
                Position = dim2(0, 1, 0, 1),
                BorderColor3 = rgb(0, 0, 0),
                ZIndex = 5,
                BorderSizePixel = 0,
                BackgroundColor3 = rgb(255, 255, 255)
            })

            local UIGradient = library:create("UIGradient", {
                Parent = background,
                Rotation = 90,
                Color = rgbseq{rgbkey(0, rgb(41, 41, 55)), rgbkey(1, rgb(35, 35, 47))}
            }) library:apply_theme(UIGradient, "contrast", "Color")

            local text = library:create("TextLabel", {
                Parent = background,
                FontFace = library.font,
                TextColor3 = themes.preset.text,
                BorderColor3 = rgb(0, 0, 0),
                Text = cfg.name,
                Name = "\0",
                BackgroundTransparency = 1,
                Size = dim2(1, 0, 1, 0),
                BorderSizePixel = 0,
                AutomaticSize = Enum.AutomaticSize.X,
                TextSize = 12,
                ZIndex = 5,
                BackgroundColor3 = rgb(255, 255, 255)
            }, "text")
            library:apply_theme(text, "accent", "TextColor3")
        --

        -- section instances
            local section_holder = library:create("Frame", {
                Parent = library.section_holder,
                BackgroundTransparency = 1,
                Name = "\0",
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, 0, 1, 0),
                BorderSizePixel = 0,
                Visible = false,
                BackgroundColor3 = rgb(255, 255, 255)
            })

            cfg["holder"] = section_holder

            library:create("UIListLayout", {
                Parent = section_holder,
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalFlex = Enum.UIFlexAlignment.Fill,
                Padding = dim(0, 4),
                SortOrder = Enum.SortOrder.LayoutOrder
            })
        --

        function cfg.open_tab()
            if library.current_tab and library.current_tab[1] ~= background then
                local button = library.current_tab[1]
                button.Size = dim2(1, -2, 1, -1)
                button:FindFirstChildOfClass("UIGradient").Rotation = 90
                button:FindFirstChildOfClass("TextLabel").TextColor3 = themes.preset.text

                library.current_tab[2].Visible = false

                library.current_tab = nil
            end

            library.current_tab = {
                background, section_holder
            }

            local button = library.current_tab[1]
            button.Size = dim2(1, -2, 1, 0) -- ENABLED
            button:FindFirstChildOfClass("UIGradient").Rotation = -90
            button:FindFirstChildOfClass("TextLabel").TextColor3 = accentText(themes.preset.accent)

            library.current_tab[2].Visible = true
            if options.onOpen then options.onOpen() end

            if library.current_element_open and library.current_element_open ~= cfg then
                library.current_element_open.set_visible(false)
                library.current_element_open.open = false
                library.current_element_open = nil
            end
        end

        tab_holder.MouseButton1Click:Connect(cfg.open_tab)

        return setmetatable(cfg, library)
    end

    function library:column(path)
        local cfg = {}

        local holder = path or self.holder

        local column = library:create("Frame", {
            Parent = holder,
            BackgroundTransparency = 1,
            Name = "\0",
            BorderColor3 = rgb(0, 0, 0),
            Size = dim2(1, 0, 1, 0),
            BorderSizePixel = 0,
            BackgroundColor3 = themes.preset.inline
        }) library:apply_theme(column, "inline", "BackgroundColor3")

        library:create("UIListLayout", {
            Parent = column,
            Padding = dim(0, 4),
            SortOrder = Enum.SortOrder.LayoutOrder,
            VerticalFlex = Enum.UIFlexAlignment.Fill
        })

        cfg["holder"] = column

        return setmetatable(cfg, library)
    end

    function library:section(options)
        local cfg = {
            name = options.name or "Section",
        }

        local section = library:create("Frame", {
            Parent = self.holder,
            Name = "\0",
            BorderColor3 = rgb(0, 0, 0),
            Size = dim2(1, 0, 1, 0),
            BorderSizePixel = 0,
            BackgroundColor3 = themes.preset.inline
        }) library:apply_theme(section, "inline", "BackgroundColor3")

        local inline = library:create("Frame", {
            Parent = section,
            Name = "\0",
            Position = dim2(0, 1, 0, 1),
            BorderColor3 = rgb(0, 0, 0),
            Size = dim2(1, -2, 1, -2),
            BorderSizePixel = 0,
            BackgroundColor3 = themes.preset.outline
        }) library:apply_theme(inline, "outline", "BackgroundColor3")

        local background = library:create("Frame", {
            Parent = inline,
            Name = "\0",
            Position = dim2(0, 1, 0, 1),
            BorderColor3 = rgb(0, 0, 0),
            Size = dim2(1, -2, 1, -2),
            BorderSizePixel = 0,
            BackgroundColor3 = rgb(255, 255, 255)
        })

        local text = library:create("TextLabel", {
            Parent = background,
            FontFace = library.font,
            TextColor3 = themes.preset.text,
            BorderColor3 = rgb(0, 0, 0),
            Text = cfg.name,
            Name = "\0",
            BackgroundTransparency = 1,
            Position = dim2(0, 6, 0, 4),
            BorderSizePixel = 0,
            AutomaticSize = Enum.AutomaticSize.XY,
            TextSize = 12,
            BackgroundColor3 = rgb(255, 255, 255)
        })

        library:create("UIStroke", {
            Parent = text,
            LineJoinMode = Enum.LineJoinMode.Miter
        })

        local accent = library:create("Frame", {
            Parent = background,
            Name = "\0",
            BorderColor3 = rgb(0, 0, 0),
            Size = dim2(1, 0, 0, 2),
            BorderSizePixel = 0,
            BackgroundColor3 = themes.preset.accent
        }) library:apply_theme(accent, "accent", "BackgroundColor3")

        local UIGradient = library:create("UIGradient", {
            Parent = accent,
            Rotation = 90,
            Color = rgbseq{
                rgbkey(0, rgb(255, 255, 255)),
                rgbkey(1, rgb(167, 167, 167))
            }
        })

        local UIGradient = library:create("UIGradient", {
            Parent = background,
            Rotation = 90,
            Color = rgbseq{
                rgbkey(0, rgb(41, 41, 55)),
                rgbkey(1, rgb(35, 35, 47))
            }
        }) library:apply_theme(UIGradient, "contrast", "Color")

        local ScrollingFrame = library:create("ScrollingFrame", {
            Parent = background,
            ScrollBarImageColor3 = themes.preset.accent,
            Active = true,
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollBarThickness = 3,
            MidImage = "rbxassetid://103468666327206",
            TopImage = "rbxassetid://103468666327206",
            BottomImage = "rbxassetid://103468666327206",
            Size = dim2(1, 0, 1, -20),
            BackgroundTransparency = 1,
            Position = dim2(0, 0, 0, 20),
            BackgroundColor3 = rgb(255, 255, 255),
            BorderColor3 = rgb(0, 0, 0),
            BorderSizePixel = 0,
            CanvasSize = dim2(0, 0, 0, 0)
        }) library:apply_theme(ScrollingFrame, "accent", "ScrollBarImageColor3")

        ScrollingFrame:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
            if library.current_element_open then
                library.current_element_open.set_visible(false)
                library.current_element_open.open = false
                library.current_element_open = nil
            end
        end)

        local elements = library:create("Frame", {
            Parent = ScrollingFrame,
            Name = "\0",
            BorderColor3 = rgb(0, 0, 0),
            Size = dim2(1, 0, 0, 0),
            BorderSizePixel = 0,
            BackgroundColor3 = rgb(255, 255, 255)
        })
        cfg.holder = elements

        local rows = library:create("UIListLayout", {
            Parent = elements,
            Padding = dim(0, 4),
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder
        })

        fitControl(rows)
        library:create("UIPadding", {
            Parent = ScrollingFrame,
            PaddingBottom = dim(0, 10)
        })

        return setmetatable(cfg, library)
    end

    function library:slider(options)
        local cfg = {
            name = options.name or nil,
            suffix = options.suffix or "",
            flag = options.flag or tostring(2^789),
            callback = options.callback or function() end,
            visible = options.visible or true,
            input_disabled = options.input or false,
            custom_color = options.custom or nil;

            min = options.min or options.minimum or 0,
            max = options.max or options.maximum or 100,
            intervals = options.interval or options.decimal or 1,
            default = options.default or 10,

            dragging = false,
            value = options.default or 10,
        }

        -- instances
            local slider_REAL = library:create("TextLabel", {
                Parent = self.holder,
                FontFace = library.font,
                TextColor3 = themes.preset.text,
                BorderColor3 = rgb(0, 0, 0),
                Text = "",
                Name = "slider",
                ZIndex = 1,
                Size = dim2(1, -8, 0, 12),
                BorderSizePixel = 0,
                BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left,
                AutomaticSize = Enum.AutomaticSize.Y,
                TextYAlignment = Enum.TextYAlignment.Top,
                TextSize = 12,
                BackgroundColor3 = rgb(255, 255, 255)
            })

            local TEXT_LABEL;
            if cfg.name then
                local left_components = library:create("Frame", {
                    Parent = slider_REAL,
                    Name = "left_components",
                    BackgroundTransparency = 1,
                    Position = dim2(0, 2, 0, -1),
                    BorderColor3 = rgb(0, 0, 0),
                    Size = dim2(0, 0, 0, 14),
                    BorderSizePixel = 0,
                    BackgroundColor3 = rgb(255, 255, 255)
                })

                TEXT_LABEL = library:create("TextLabel", {
                    Parent = left_components,
                    FontFace = library.font,
                    TextColor3 = themes.preset.text,
                    BorderColor3 = rgb(0, 0, 0),
                    Text = cfg.name,
                    Name = "text",
                    BackgroundTransparency = 1,
                    Size = dim2(0, 0, 1, -1),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    TextSize = 12,
                    BackgroundColor3 = rgb(255, 255, 255)
                }, "text")

                library:create("UIListLayout", {
                    Parent = left_components,
                    Padding = dim(0, 5),
                    Name = "_",
                    FillDirection = Enum.FillDirection.Horizontal
                })
            end

            local bottom_components = library:create("Frame", {
                Parent = slider_REAL,
                Name = "bottom_components",
                Position = dim2(0, 0, 0, cfg.name and 15 or 0),
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, 0, 0, 0),
                BorderSizePixel = 0,
                BackgroundColor3 = rgb(255, 255, 255)
            })

            local slider = library:create("TextButton", {
                Parent = bottom_components,
                Name = "slider",
                Position = dim2(0, 0, 0, 2),
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, -1, 1, 12),
                BorderSizePixel = 0,
                BackgroundColor3 = themes.preset.outline,
                Text = "",
                AutoButtonColor = false,
            }) library:apply_theme(slider, "outline", "BackgroundColor3")

            fitControl(slider)
            if not cfg.input_disabled then
                library:hoverify(slider_REAL, slider)
            end

            local inline = library:create("Frame", {
                Parent = slider,
                Name = "inline",
                Position = dim2(0, 1, 0, 1),
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, -2, 1, -2),
                BorderSizePixel = 0,
                ZIndex = 1;
                BackgroundColor3 = themes.preset.inline
            }) library:apply_theme(inline, "inline", "BackgroundColor3")

            local background = library:create("Frame", {
                Parent = inline,
                Name = "background",
                Position = dim2(0, 1, 0, 1),
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, -2, 1, -2),
                BorderSizePixel = 0,
            })

            local contrast = library:create("Frame", {
                Parent = background,
                Name = "contrast",
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, 0, 1, 0),
                BorderSizePixel = 0,
                BackgroundColor3 = rgb(255, 255, 255)
            })

            local slidertext = library:create("TextLabel", {
                Parent = contrast,
                FontFace = library.font,
                TextColor3 = themes.preset.text,
                BorderColor3 = rgb(0, 0, 0),
                Text = "12.50/100.00",
                Name = "text",
                BackgroundTransparency = 1,
                Position = dim2(0, 0, 0, -1),
                Size = dim2(1, 0, 1, 0),
                BorderSizePixel = 0,
                TextSize = 12,
                ZIndex = 2,
                BackgroundColor3 = rgb(255, 255, 255)
            })

            local fill = library:create("Frame", {
                Parent = contrast,
                Name = "fill",
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, 0, 1, 0),
                BorderSizePixel = 0,
                BackgroundColor3 = cfg.custom_color or themes.preset.accent
            }) if not cfg.custom_color then library:apply_theme(fill, "accent", "BackgroundColor3") end;

            local UIGradient = library:create("UIGradient", {
                Parent = fill,
                Rotation = 90,
                Color = rgbseq{
                    rgbkey(0, rgb(255, 255, 255)),
                    rgbkey(1, rgb(167, 167, 167))
                }
            })

            local UIGradient = library:create("UIGradient", {
                Parent = contrast,
                Rotation = 90,
                Color = rgbseq{
                    rgbkey(0, rgb(41, 41, 55)),
                    rgbkey(1, rgb(35, 35, 47))
                }
            }); library:apply_theme(UIGradient, "contrast", "Color")

            local UIGradient = library:create("UIGradient", {
                Parent = background,
                Rotation = 90,
                Color = rgbseq{
                    rgbkey(0, rgb(255, 255, 255)),
                    rgbkey(1, rgb(167, 167, 167))
                }
            })

            library:create("UIListLayout", {
                Parent = bottom_components,
                Padding = dim(0, 10),
                Name = "_",
                SortOrder = Enum.SortOrder.LayoutOrder
            })
        --

        function cfg.set(value)
            if type(value) == "userdata" then
                return
            end

            cfg.value = math.clamp(library:round(value, cfg.intervals), cfg.min, cfg.max)

            fill.Size = dim2((cfg.value - cfg.min) / (cfg.max - cfg.min), 0, 1, 0)
            slidertext.Text = tostring(cfg.value) .. cfg.suffix
            flags[cfg.flag] = cfg.value

            cfg.callback(flags[cfg.flag])
        end

        function cfg.set_element_visible(bool)
            slider_REAL.Visible = bool

            if TEXT_LABEL then
                TEXT_LABEL.Visible = bool
            end
        end

        if not cfg.input_disabled then
            library:connection(uis.InputChanged, function(input)
                if cfg.dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
                    local size_x = (input.Position.X - slider.AbsolutePosition.X) / slider.AbsoluteSize.X
                    local value = ((cfg.max - cfg.min) * size_x) + cfg.min
                    cfg.set(value)
                end
            end)

            library:connection(uis.InputEnded, function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    cfg.dragging = false
                end
            end)

            slider.MouseButton1Down:Connect(function()
                cfg.dragging = true
            end)
        end

        if cfg.tooltip then
            library:tool_tip({name = cfg.tooltip, path = slider_REAL})
        end

        cfg.set(cfg.default)
        cfg.set_element_visible(cfg.visible)

        config_flags[cfg.flag] = cfg.set

        library.config_flags[cfg.flag] = cfg.set
        library.visible_flags[cfg.flag] = cfg.set_element_visible

        return setmetatable(cfg, library)
    end

    function library:toggle(options)
        local cfg = {
            enabled = options.enabled or nil,
            name = options.name or "Toggle",
            flag = options.flag or tostring(random(1,9999999)),
            callback = options.callback or function() end,
            default = options.default or false,
            colorpicker = options.color or nil,
            visible = options.visible or true,
            tooltip = options.tooltip or nil,
        }

        -- instances
            local toggle_holder = library:create("TextButton", {
                Parent = self.holder,
                FontFace = library.font,
                TextColor3 = rgb(151, 151, 151),
                BorderColor3 = rgb(0, 0, 0),
                Text = "",
                Name = "toggle",
                ZIndex = 1,
                Size = dim2(1, -8, 0, 12),
                BorderSizePixel = 0,
                BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left,
                AutomaticSize = Enum.AutomaticSize.Y,
                TextYAlignment = Enum.TextYAlignment.Top,
                TextSize = 12,
                BackgroundColor3 = rgb(255, 255, 255)
            })

            local right_components = library:create("Frame", {
                Parent = toggle_holder,
                Name = "right_components",
                Position = dim2(1, -1, 0, 1),
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(0, 0, 0, 12),
                BorderSizePixel = 0,
                BackgroundColor3 = rgb(255, 255, 255)
            })
            cfg["right_holder"] = right_components

            local list = library:create("UIListLayout", {
                Parent = right_components,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Right,
                Padding = dim(0, 4),
                Name = "list",
                SortOrder = Enum.SortOrder.LayoutOrder
            })

            library:create("UIPadding", {
                Parent = toggle_holder
            })

            local left_components = library:create("Frame", {
                Parent = toggle_holder,
                Name = "left_components",
                BackgroundTransparency = 1,
                Position = dim2(0, 0, 0, 0),
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(0, 0, 0, 14),
                BorderSizePixel = 0,
                BackgroundColor3 = rgb(255, 255, 255)
            })

            local text = library:create("TextLabel", {
                Parent = left_components,
                FontFace = library.font,
                TextColor3 = themes.preset.text,
                BorderColor3 = rgb(0, 0, 0),
                Text = cfg.name,
                Name = "text",
                BackgroundTransparency = 1,
                Size = dim2(0, 0, 1, 0),
                BorderSizePixel = 0,
                AutomaticSize = Enum.AutomaticSize.X,
                TextSize = 12,
                BackgroundColor3 = rgb(255, 255, 255)
            })

            library:create("UIStroke", {
                Parent = text,
                LineJoinMode = Enum.LineJoinMode.Miter
            })

            library:create("UIListLayout", {
                Parent = left_components,
                Padding = dim(0, 5),
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Name = "_",
                FillDirection = Enum.FillDirection.Horizontal
            })

            fitControl(left_components)
            local toggle = library:create("TextButton", {
                Parent = left_components,
                Name = "!toggle",
                Text = "",
                AutoButtonColor = false,
                Position = dim2(0, 0, 0, 2),
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(0, 14, 0, 14),
                BorderSizePixel = 0,
                ZIndex = 1,
                BackgroundColor3 = themes.preset.outline
            }) library:apply_theme(toggle, "outline", "BackgroundColor3")
            fitControl(toggle)
            library:apply_theme(toggle, "accent", "BackgroundColor3")

            local inline = library:create("Frame", {
                Parent = toggle,
                Name = "inline",
                Position = dim2(0, 1, 0, 1),
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, -2, 1, -2),
                BorderSizePixel = 0,
                ZIndex = 2;
                BackgroundColor3 = themes.preset.inline
            }) library:apply_theme(inline, "inline", "BackgroundColor3")

            local accent = library:create("Frame", {
                Parent = inline,
                BackgroundTransparency = 1;
                ZIndex = 3;
                Name = "background",
                Position = dim2(0, 1, 0, 1),
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, -2, 1, -2),
                BorderSizePixel = 0,
                BackgroundColor3 = themes.preset.accent
            })
            library:apply_theme(accent, "accent", "BackgroundColor3")

            local UIGradient = library:create("UIGradient", {
                Parent = accent,
                Rotation = 90,
                Color = rgbseq{
                    rgbkey(0, rgb(255, 255, 255)),
                    rgbkey(1, rgb(167, 167, 167))
                }
            })

            local background = library:create("Frame", {
                Parent = inline,
                ZIndex = 2;
                Name = "background",
                Position = dim2(0, 1, 0, 1),
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, -2, 1, -2),
                BorderSizePixel = 0,
                BackgroundColor3 = rgb(255, 255, 255)
            })
            library:apply_theme(background, "accent", "BackgroundColor3")

            local UIGradient = library:create("UIGradient", {
                Parent = background,
                Rotation = 90,
                Name = "_",
                Color = rgbseq{
                    rgbkey(0, rgb(41, 41, 55)),
                    rgbkey(1, rgb(35, 35, 47))
                }
            }) library:apply_theme(UIGradient, "contrast", "Color")
        --

        library:hoverify(toggle_holder, toggle)

        function cfg.set(bool)
            cfg.enabled = bool
            library:tween(accent, {BackgroundTransparency = bool and 0 or 1})
            flags[cfg.flag] = bool

            cfg.callback(bool)
        end

        function cfg.set_element_visible(bool)
            toggle_holder.Visible = bool
        end

        library:connection(toggle_holder.MouseButton1Click, function()
            cfg.enabled = not cfg.enabled

            cfg.set(cfg.enabled)
        end)

        library:connection(toggle.MouseButton1Click, function()
            cfg.enabled = not cfg.enabled

            cfg.set(cfg.enabled)
        end)

        if cfg.tooltip then
            library:tool_tip({name = cfg.tooltip, path = toggle_holder})
        end

        cfg.set(cfg.default)

        cfg.set_element_visible(cfg.visible)

        library.config_flags[cfg.flag] = cfg.set
        library.visible_flags[cfg.flag] = cfg.set_element_visible

        return setmetatable(cfg, library)
    end

    function library:colorpicker(options)
        local parent = self.right_holder

        local cfg = {
            name = options.name or "Color",
            flag = options.flag or tostring(2^789),
            color = options.color or color(1, 1, 1), -- Default to white color if not provided
            alpha = options.alpha or 1,
            callback = options.callback or function() end,
            right_holder = self.right_holder,
        }

        local dragging_sat = false
        local dragging_hue = false
        local dragging_alpha = false

        local h, s, v = cfg.color:ToHSV()
        local a = cfg.alpha

        -- colorpicker button
            local colorpicker_button = library:create("TextButton", {
                Parent = parent,
                Name = "outline",
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(0, 24, 0, 14),
                BorderSizePixel = 0,
                BackgroundColor3 = themes.preset.outline,
                Text = "",
                AutoButtonColor = false,
            }) library:apply_theme(colorpicker_button, "outline", "BackgroundColor3")

            local inline = library:create("Frame", {
                Parent = colorpicker_button,
                Name = "inline",
                ZIndex = 2;
                Position = dim2(0, 1, 0, 1),
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, -2, 1, -2),
                BorderSizePixel = 0,
                BackgroundColor3 = themes.preset.inline
            }) library:apply_theme(inline, "inline", "BackgroundColor3")

            local handler = library:create("Frame", {
                Parent = inline,
                Name = "handler",
                ZIndex = 2;
                Position = dim2(0, 1, 0, 1),
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, -2, 1, -2),
                BorderSizePixel = 0,
                BackgroundColor3 = rgb(250, 165, 27)
            })

            library:hoverify(colorpicker_button, colorpicker_button)

            local UIGradient = library:create("UIGradient", {
                Parent = handler,
                Rotation = 90,
                Color = rgbseq{
                    rgbkey(0, rgb(255, 255, 255)),
                    rgbkey(1, rgb(167, 167, 167))
                }
            })
        --

        -- colorpicker instances
            local colorpicker_holder = library:create("Frame", {
                Parent = sgui,
                Name = "colorpicker",
                Position = dim2(0, colorpicker_button.AbsolutePosition.X + 1, 0, colorpicker_button.AbsolutePosition.Y + 17),
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(0, 190, 0, 210),
                BorderSizePixel = 0,
                BackgroundColor3 = themes.preset.outline,
                Visible = false,
                ZIndex = 1
            }) library:apply_theme(colorpicker_holder, "outline", "BackgroundColor3")

            library:make_resizable(colorpicker_holder)

            local window_inline = library:create("Frame", {
                Parent = colorpicker_holder,
                Name = "window_inline",
                Position = dim2(0, 1, 0, 1),
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, -2, 1, -2),
                BorderSizePixel = 0,
                BackgroundColor3 = themes.preset.accent
            }) library:apply_theme(window_inline, "accent", "BackgroundColor3")

            local window_holder = library:create("Frame", {
                Parent = window_inline,
                Name = "window_holder",
                Position = dim2(0, 1, 0, 1),
                BorderColor3 = themes.preset.outline,
                Size = dim2(1, -2, 1, -2),
                BorderSizePixel = 0,
                BackgroundColor3 = rgb(255, 255, 255)
            })

            local UIGradient = library:create("UIGradient", {
                Parent = window_holder,
                Rotation = 90,
                Name = "_",
                Color = rgbseq{
                rgbkey(0, rgb(41, 41, 55)),
                rgbkey(1, rgb(35, 35, 47))
            }
            }) library:apply_theme(UIGradient, "contrast", "Color")

            local text = library:create("TextLabel", {
                Parent = window_holder,
                FontFace = library.font,
                TextColor3 = themes.preset.text,
                BorderColor3 = rgb(0, 0, 0),
                Text = cfg.name,
                Name = "text",
                BackgroundTransparency = 1,
                Position = dim2(0, 2, 0, 4),
                BorderSizePixel = 0,
                AutomaticSize = Enum.AutomaticSize.XY,
                TextSize = 12,
                BackgroundColor3 = rgb(255, 255, 255)
            })

            library:create("UIStroke", {
                Parent = text,
                LineJoinMode = Enum.LineJoinMode.Miter
            })

            library:create("UIPadding", {
                Parent = window_holder,
                Name = "_",
                PaddingBottom = dim(0, 4),
                PaddingRight = dim(0, 4),
                PaddingLeft = dim(0, 4)
            })

            local main_holder = library:create("Frame", {
                Parent = window_holder,
                Name = "main_holder",
                Position = dim2(0, 0, 0, 20),
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, 0, 1, -40),
                BorderSizePixel = 0,
                BackgroundColor3 = themes.preset.inline
            }) library:apply_theme(main_holder, "inline", "BackgroundColor3")

            cfg.holder = library:create( "Frame" , {
                Parent = colorpicker_holder;
                Name = "\0";
                Position = dim2(0, 6, 1, -21);
                BorderColor3 = rgb(0, 0, 0);
                Size = dim2(1, -120, 0, 0);
                BorderSizePixel = 0;
            });

            local rainbowConnection
            local RainbowToggle = setmetatable(cfg, library):toggle({
                name="Rainbow",flag=cfg.flag .. "_RAINBOW_FLAG",
                callback=function(enabled)
                    if rainbowConnection then rainbowConnection:Disconnect(); rainbowConnection=nil end
                    if enabled then
                        rainbowConnection=game:GetService("RunService").Heartbeat:Connect(function()
                            cfg.set(hsv(math.abs(math.sin(tick())),s,v),a)
                        end)
                    end
                end
            })
            cfg.holder.Destroying:Connect(function()
                if rainbowConnection then rainbowConnection:Disconnect() end
            end)

            cfg.holder = library:create( "Frame" , {
                Parent = colorpicker_holder;
                Name = "\0";
                Position = dim2(1, 2, 1, -23);
                BorderColor3 = rgb(0, 0, 0);
                AnchorPoint = vec2(1, 0);
                Size = dim2(1, -80, 0, 0);
                BorderSizePixel = 0;
            });

            local section = setmetatable(cfg, library)
            section:button_holder({})
            section:button({name = "Copy", callback = function()
                library.copied_flag = flags[cfg.flag]
                library.is_rainbow = cfg.flag .. "_RAINBOW_FLAG"
            end})
            section:button({name = "Paste", callback = function()
                RainbowToggle.set(library.is_rainbow)
                cfg.set(library.copied_flag.Color, library.copied_flag.Transparency)
            end})

            local main_holder_inline = library:create("Frame", {
                Parent = main_holder,
                Name = "main_holder_inline",
                Position = dim2(0, 1, 0, 1),
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, -2, 1, -2),
                BorderSizePixel = 0,
                BackgroundColor3 = themes.preset.outline
            }) library:apply_theme(main_holder_inline, "outline", "BackgroundColor3")

            local main_holder_background = library:create("Frame", {
                Parent = main_holder_inline,
                Name = "main_holder_background",
                Position = dim2(0, 1, 0, 1),
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, -2, 1, -2),
                BorderSizePixel = 0,
                BackgroundColor3 = rgb(255, 255, 255)
            })

            local UIGradient = library:create("UIGradient", {
                Parent = main_holder_background,
                Rotation = 90,
                Name = "_",
                Color = rgbseq{
                    rgbkey(0, rgb(41, 41, 55)),
                    rgbkey(1, rgb(35, 35, 47))
                }
            }) library:apply_theme(UIGradient, "contrast", "Color")

            library:create("UIPadding", {
                Parent = main_holder_background,
                PaddingTop = dim(0, 4),
                Name = "_",
                PaddingBottom = dim(0, 4),
                PaddingRight = dim(0, 4),
                PaddingLeft = dim(0, 4)
            })

            local alpha = library:create("TextButton", {
                Parent = main_holder_background,
                AnchorPoint = vec2(0, 0.5),
                Name = "alpha",
                Position = dim2(0, 0, 1, -8),
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, -20, 0, 14),
                BorderSizePixel = 0,
                BackgroundColor3 = themes.preset.inline,
                Text = "",
                AutoButtonColor = false,
            }) library:apply_theme(alpha, "inline", "BackgroundColor3")

            local outline = library:create("Frame", {
                Parent = alpha,
                Name = "outline",
                Position = dim2(0, 1, 0, 1),
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, -2, 1, -2),
                BorderSizePixel = 0,
                BackgroundColor3 = themes.preset.outline
            }) library:apply_theme(outline, "outline", "BackgroundColor3")

            local alpha_drag = library:create("Frame", {
                Parent = outline,
                Name = "alpha_drag",
                Position = dim2(0, 1, 0, 1),
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, -2, 1, -2),
                BorderSizePixel = 0,
                BackgroundColor3 = rgb(0, 221, 255)
            })

            local alphaind = library:create("ImageLabel", {
                Parent = alpha_drag,
                ScaleType = Enum.ScaleType.Tile,
                BorderColor3 = rgb(0, 0, 0),
                Image = "rbxassetid://18274452449",
                BackgroundTransparency = 1,
                Name = "alphaind",
                Size = dim2(1, 0, 1, 0),
                TileSize = dim2(0, 6, 0, 6),
                BorderSizePixel = 0,
                BackgroundColor3 = rgb(255, 255, 255)
            })

            local UIGradient = library:create("UIGradient", {
                Parent = alphaind,
                Transparency = numseq{
                    numkey(0, 0),
                    numkey(1, 1)
                }
            })

            local alpha_picker = library:create("Frame", {
                Parent = alpha_drag,
                Name = "alpha_picker",
                BorderMode = Enum.BorderMode.Inset,
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(0, 4, 1, 0),
                BackgroundColor3 = rgb(255, 255, 255)
            })

            local hue = library:create("TextButton", {
                Parent = main_holder_background,
                AnchorPoint = vec2(1, 0),
                Name = "hue",
                Position = dim2(1, -1, 0, 0),
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(0, 14, 1, -20),
                BorderSizePixel = 0,
                BackgroundColor3 = themes.preset.inline,
                Text = "",
                AutoButtonColor = false
            })

            local outline = library:create("Frame", {
                Parent = hue,
                Name = "outline",
                Position = dim2(0, 1, 0, 1),
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, -2, 1, -2),
                BorderSizePixel = 0,
                BackgroundColor3 = themes.preset.outline
            })

            local Frame = library:create("Frame", {
                Parent = outline,
                Position = dim2(0, 1, 0, 1),
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, -2, 1, -2),
                BorderSizePixel = 0,
                BackgroundColor3 = rgb(255, 255, 255)
            })

            local UIGradient = library:create("UIGradient", {
                Parent = Frame,
                Rotation = 270,
                Color = rgbseq{
                    rgbkey(0, rgb(255, 0, 0)),
                    rgbkey(0.17000000178813934, rgb(255, 255, 0)),
                    rgbkey(0.33000001311302185, rgb(0, 255, 0)),
                    rgbkey(0.5, rgb(0, 255, 255)),
                    rgbkey(0.6700000166893005, rgb(0, 0, 255)),
                    rgbkey(0.8299999833106995, rgb(255, 0, 255)),
                    rgbkey(1, rgb(255, 0, 0))
                }
            })

            local hue_picker = library:create("Frame", {
                Parent = Frame,
                Name = "hue_picker",
                BorderMode = Enum.BorderMode.Inset,
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, 0, 0, 4),
                BackgroundColor3 = rgb(255, 255, 255)
            })

            local visualize = library:create("Frame", {
                Parent = main_holder_background,
                AnchorPoint = vec2(1, 1),
                Name = "visualize",
                Position = dim2(1, -1, 1, -1),
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(0, 14, 0, 14),
                BorderSizePixel = 0,
                BackgroundColor3 = themes.preset.inline
            }) library:apply_theme(visualize, "inline", "BackgroundColor3")

            local outline = library:create("Frame", {
                Parent = visualize,
                Size = dim2(1, -2, 1, -2),
                Name = "outline",
                Active = true,
                BorderColor3 = rgb(0, 0, 0),
                Position = dim2(0, 1, 0, 1),
                BorderSizePixel = 0,
                BackgroundColor3 = themes.preset.outline
            }) library:apply_theme(outline, "outline", "BackgroundColor3")

            local visualize = library:create("Frame", {
                Parent = outline,
                Size = dim2(1, -2, 1, -2),
                Name = "visualize",
                Active = true,
                BorderColor3 = rgb(0, 0, 0),
                Position = dim2(0, 1, 0, 1),
                BorderSizePixel = 0,
                BackgroundColor3 = rgb(0, 221, 255)
            })

            local satval_picker = library:create("Frame", {
                Parent = main_holder_background,
                Name = "satval_picker",
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, -20, 1, -20),
                BorderSizePixel = 0,
                BackgroundColor3 = themes.preset.inline
            }) library:apply_theme(satval_picker, "inline", "BackgroundColor3")

            local outline = library:create("Frame", {
                Parent = satval_picker,
                Name = "outline",
                Position = dim2(0, 1, 0, 1),
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, -2, 1, -2),
                BorderSizePixel = 0,
                BackgroundColor3 = themes.preset.outline
            }) library:apply_theme(outline, "outline", "BackgroundColor3")

            local colorpicker = library:create("Frame", {
                Parent = outline,
                Name = "colorpicker",
                Position = dim2(0, 1, 0, 1),
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, -2, 1, -2),
                BorderSizePixel = 0,
                BackgroundColor3 = rgb(0, 221, 255)
            })

            local sat = library:create("TextButton", {
                Parent = colorpicker,
                Name = "sat",
                Size = dim2(1, 0, 1, 0),
                BorderColor3 = rgb(0, 0, 0),
                ZIndex = 2,
                BorderSizePixel = 0,
                BackgroundColor3 = rgb(255, 255, 255),
                Text = "",
                AutoButtonColor = false,
            })

            local UIGradient = library:create("UIGradient", {
                Parent = sat,
                Rotation = 270,
                Transparency = numseq{
                    numkey(0, 0),
                    numkey(1, 1)
                },
                Color = rgbseq{
                    rgbkey(0, rgb(0, 0, 0)),
                    rgbkey(1, rgb(0, 0, 0))
                }
            })

            local val = library:create("TextButton", {
                Parent = colorpicker,
                Name = "val",
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, 0, 1, 0),
                BorderSizePixel = 0,
                BackgroundColor3 = rgb(255, 255, 255),
                Text = "",
                AutoButtonColor = false,
            })

            local UIGradient = library:create("UIGradient", {
                Parent = val,
                Transparency = numseq{
                    numkey(0, 0),
                    numkey(1, 1)
                }
            })

            local satval_picker_REAL = library:create("Frame", {
                Parent = colorpicker,
                Name = "satval_picker_REAL",
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(0, 2, 0, 2),
                BorderSizePixel = 1,
                BackgroundColor3 = rgb(255, 255, 255),
                ZIndex = 3,
            })
        --

        function cfg.set_visible(bool)
            colorpicker_holder.Visible = bool

            if bool then
                if library.current_element_open and library.current_element_open ~= cfg then
                    library.current_element_open.set_visible(false)
                    library.current_element_open.open = false
                end

                library.current_element_open = cfg
                colorpicker_holder.Position = dim2(0, colorpicker_button.AbsolutePosition.X + 1, 0, colorpicker_button.AbsolutePosition.Y + 17)
            end
        end

        colorpicker_button.MouseButton1Click:Connect(function()
            cfg.open = not cfg.open

            cfg.set_visible(cfg.open)
        end)

        function cfg.set(color, alpha)
            if color then
                h, s, v = color:ToHSV()
            end

            if alpha then
                a = alpha
            end

            local hsv_position = Color3.fromHSV(h, s, v)
            local Color = Color3.fromHSV(h, s, v)

            local value = 1 - h
            local offset = (value < 1) and 0 or -4
            hue_picker.Position = dim2(0, 0, value, offset)

            local offset = (a < 1) and 0 or -4
            alpha_picker.Position = dim2(a, offset, 0, 0)

            alpha_drag.BackgroundColor3 = Color3.fromHSV(h, s, v)

            visualize.BackgroundColor3 = Color
            handler.BackgroundColor3 = Color

            colorpicker.BackgroundColor3 = Color3.fromHSV(h, 1, 1)

            cfg.color = Color
            cfg.alpha = a

            local s_offset = (s < 1) and 0 or -3
            local v_offset = (1 - v < 1) and 0 or -3
            satval_picker_REAL.Position = dim2(s, s_offset, 1 - v, v_offset)

            flags[cfg.flag] = {}
            flags[cfg.flag]["Color"] = Color
            flags[cfg.flag]["Transparency"] = a

            cfg.callback(Color, a)
        end

        function cfg.update_color()
            local mouse = uis:GetMouseLocation()

            if dragging_sat then
                s = math.clamp((vec2(mouse.X, mouse.Y - gui_offset) - val.AbsolutePosition).X / val.AbsoluteSize.X, 0, 1)
                v = 1 - math.clamp((vec2(mouse.X, mouse.Y - gui_offset) - sat.AbsolutePosition).Y / sat.AbsoluteSize.Y, 0, 1)
            elseif dragging_hue then
                h = math.clamp(1 - (vec2(mouse.X, mouse.Y - gui_offset) - hue.AbsolutePosition).Y / hue.AbsoluteSize.Y, 0, 1)
            elseif dragging_alpha then
                a = math.clamp((vec2(mouse.X, mouse.Y - gui_offset) - alpha.AbsolutePosition).X / alpha.AbsoluteSize.X, 0, 1)
            end

            cfg.set(nil, nil)
        end

        alpha.MouseButton1Down:Connect(function()
            dragging_alpha = true
        end)

        hue.MouseButton1Down:Connect(function()
            dragging_hue = true
        end)

        sat.MouseButton1Down:Connect(function()
            dragging_sat = true
        end)

        library:connection(uis.InputEnded, function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging_sat = false
                dragging_hue = false
                dragging_alpha = false
            end
        end)

        library:connection(uis.InputChanged, function(input)
            if (dragging_sat or dragging_hue or dragging_alpha) and input.UserInputType == Enum.UserInputType.MouseMovement then
                cfg.update_color()
            end
        end)

        cfg.set(cfg.color, cfg.alpha)

        library.config_flags[cfg.flag] = cfg.set

        return setmetatable(cfg, library)
    end

    function library:dropdown(options)
        local parent = self.holder

        local cfg = {
            name = options.name or nil,
            flag = options.flag or tostring(random(1,9999999)),

            items = options.items or {"1", "2", "3"},
            callback = options.callback or function() end,
            multi = options.multi or false,
            visible = options.visible or true,

            open = false,
            option_instances = {},
            multi_items = {},
            scrolling = options.scrolling or false,
            ignore = options.ignore or nil,
        }

        cfg.default = options.default or (cfg.multi and {cfg.items[1]}) or cfg.items[1] or nil

        -- dropdown elements
            local dropdown_REAL = library:create("TextLabel", {
                Parent = parent,
                FontFace = library.font,
                TextColor3 = themes.preset.text,
                BorderColor3 = rgb(0, 0, 0),
                Text = "",
                Name = "dropdown",
                ZIndex = 2,
                Size = dim2(1, -8, 0, 12),
                BorderSizePixel = 0,
                BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left,
                AutomaticSize = Enum.AutomaticSize.Y,
                TextYAlignment = Enum.TextYAlignment.Top,
                TextSize = 12,
                BackgroundColor3 = rgb(255, 255, 255)
            })

            local main_text
            if cfg.name then
                local left_components = library:create("Frame", {
                    Parent = dropdown_REAL,
                    Name = "left_components",
                    BackgroundTransparency = 1,
                    Position = dim2(0, 2, 0, -1),
                    BorderColor3 = rgb(0, 0, 0),
                    Size = dim2(0, 0, 0, 14),
                    BorderSizePixel = 0,
                    BackgroundColor3 = rgb(255, 255, 255)
                })

                main_text = library:create("TextLabel", {
                    Parent = left_components,
                    FontFace = library.font,
                    TextColor3 = themes.preset.text,
                    BorderColor3 = rgb(0, 0, 0),
                    Text = cfg.name,
                    Name = "text",
                    BackgroundTransparency = 1,
                    Size = dim2(0, 0, 1, -1),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    TextSize = 12,
                    BackgroundColor3 = rgb(255, 255, 255)
                })

                library:create("UIStroke", {
                    Parent = main_text,
                    LineJoinMode = Enum.LineJoinMode.Miter
                })

                library:create("UIListLayout", {
                    Parent = left_components,
                    Padding = dim(0, 5),
                    Name = "_",
                    FillDirection = Enum.FillDirection.Horizontal
                })

                local right_components = library:create("Frame", {
                    Parent = dropdown_REAL,
                    Name = "right_components",
                    Position = dim2(1, -1, 0, 1),
                    BorderColor3 = rgb(0, 0, 0),
                    Size = dim2(0, 0, 0, 12),
                    BorderSizePixel = 0,
                    BackgroundColor3 = rgb(255, 255, 255)
                })
                cfg["right_holder"] = right_components

                local list = library:create("UIListLayout", {
                    Parent = right_components,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalAlignment = Enum.HorizontalAlignment.Right,
                    Padding = dim(0, 4),
                    Name = "list",
                    SortOrder = Enum.SortOrder.LayoutOrder
                })
            end

            local bottom_components = library:create("Frame", {
                Parent = dropdown_REAL,
                Name = "bottom_components",
                Position = dim2(0, 0, 0, cfg.name and 15 or 0),
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, 26, 0, 0),
                BorderSizePixel = 0,
                BackgroundColor3 = rgb(255, 255, 255)
            })

            local dropdown = library:create("TextButton", {
                Parent = bottom_components,
                Name = "dropdown",
                Position = dim2(0, 0, 0, 2),
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, -27, 1, 18),
                BorderSizePixel = 0,
                BackgroundColor3 = themes.preset.outline,
                Text = "",
                AutoButtonColor = false,
            }) library:apply_theme(dropdown, "outline", "BackgroundColor3")

            fitControl(dropdown)
            library:hoverify(dropdown_REAL, dropdown)

            local inline = library:create("Frame", {
                Parent = dropdown,
                Name = "inline",
                ZIndex = 2;
                Position = dim2(0, 1, 0, 1),
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, -2, 1, -2),
                BorderSizePixel = 0,
                BackgroundColor3 = themes.preset.inline
            }) library:apply_theme(inline, "inline", "BackgroundColor3")

            local background = library:create("Frame", {
                Parent = inline,
                Name = "background",
                Position = dim2(0, 1, 0, 1),
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, -2, 1, -2),
                ZIndex = 2;
                BorderSizePixel = 0,
                BackgroundColor3 = themes.preset.accent
            }) library:apply_theme(background, "accent", "BackgroundColor3")

            local contrast = library:create("Frame", {
                Parent = background,
                Name = "contrast",
                ZIndex = 2;
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, 0, 1, 0),
                BorderSizePixel = 0,
                BackgroundColor3 = rgb(255, 255, 255)
            })

            local plus = library:create("TextLabel", {
                Parent = contrast,
                TextWrapped = true,
                TextColor3 = themes.preset.text,
                BorderColor3 = rgb(0, 0, 0),
                ZIndex = 2;
                Text = "+",
                Name = "plus",
                Size = dim2(1, -4, 1, 0),
                Position = dim2(0, 0, 0, -1),
                BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Right,
                FontFace = library.font,
                TextTruncate = Enum.TextTruncate.AtEnd,
                BorderSizePixel = 0,
                BackgroundColor3 = rgb(255, 255, 255)
            })

            library:create("UIStroke", {
                Parent = plus,
                LineJoinMode = Enum.LineJoinMode.Miter
            })

            local text = library:create("TextLabel", {
                Parent = contrast,
                FontFace = library.font,
                TextColor3 = themes.preset.text,
                ZIndex = 2;
                BorderColor3 = rgb(0, 0, 0),
                Text = "aa",
                Name = "text",
                Size = dim2(1, -4, 1, 0),
                Position = dim2(0, 4, 0, -1),
                BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left,
                BorderSizePixel = 0,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextSize = 12,
                BackgroundColor3 = rgb(255, 255, 255)
            })

            library:create("UIStroke", {
                Parent = text,
                LineJoinMode = Enum.LineJoinMode.Miter
            })

            local UIGradient = library:create("UIGradient", {
                Parent = contrast,
                Rotation = 90,
                Color = rgbseq{
                    rgbkey(0, rgb(41, 41, 55)),
                    rgbkey(1, rgb(35, 35, 47))
                }
            }) library:apply_theme(UIGradient, "contrast", "Color")

            local UIGradient = library:create("UIGradient", {
                Parent = background,
                Rotation = 90,
                Color = rgbseq{
                    rgbkey(0, rgb(255, 255, 255)),
                    rgbkey(1, rgb(167, 167, 167))
                }
            }) library:apply_theme(UIGradient, "contrast", "Color")

            library:create("UIListLayout", {
                Parent = bottom_components,
                Padding = dim(0, 10),
                Name = "_",
                SortOrder = Enum.SortOrder.LayoutOrder
            })
        --

        -- dropdown holder
            local dropdown_holder = library:create("Frame", {
                Parent = sgui,
                BorderColor3 = rgb(0, 0, 0),
                Name = "dropdown_holder",
                BackgroundTransparency = 1,
                Position = dim2(0, dropdown.AbsolutePosition.X + 1, 0, dropdown.AbsolutePosition.Y + dropdown.AbsoluteSize.Y + 4),
                Size = dim2(0, dropdown.AbsoluteSize.X, 0, cfg.scrolling and 180 or 0),
                BorderSizePixel = 0,
                AutomaticSize = cfg.scrolling and Enum.AutomaticSize.None or Enum.AutomaticSize.Y,
                BackgroundColor3 = themes.preset.outline,
                Visible = false
            })

            local inline = library:create("Frame", {
                Parent = dropdown_holder,
                Size = dim2(1, -2, 1, 2),
                Name = "inline",
                Position = dim2(0, 1, 0, 1),
                BorderColor3 = rgb(0, 0, 0),
                ZIndex = 2,
                BorderSizePixel = 0,
                BackgroundColor3 = themes.preset.inline
            }) library:apply_theme(inline, "inline", "BackgroundColor3")

            local background;
            if not cfg.scrolling then
                background = library:create("Frame", {
                    Parent = inline,
                    BorderColor3 = rgb(0, 0, 0),
                    Name = "background",
                    BackgroundTransparency = 1,
                    Position = dim2(0, 1, 0, 1),
                    Size = dim2(1, -2, 1, 1),
                    ZIndex = 2,
                    BorderSizePixel = 0,
                    BackgroundColor3 = themes.preset.accent
                })
                library:apply_theme(background, "accent", "BackgroundColor3")
            else
                background = library:create("ScrollingFrame", {
                    Parent = inline,
                    BorderColor3 = rgb(0, 0, 0),
                    Name = "background",
                    BackgroundTransparency = 1,
                    MidImage = "rbxassetid://103468666327206",
                    TopImage = "rbxassetid://103468666327206",
                    BottomImage = "rbxassetid://103468666327206",
                    Position = dim2(0, 1, 0, 1),
                    Size = dim2(1, -2, 1, 1),
                    ZIndex = 2,
                    BorderSizePixel = 0,
                    BackgroundColor3 = themes.preset.accent,
                    CanvasSize = dim2(0, 0, 0, 0),
                    AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    ScrollBarThickness = 2,
                    ScrollBarImageColor3 = themes.preset.accent
                })
                library:apply_theme(background, "accent", "BackgroundColor3")
                library:apply_theme(background, "accent", "ScrollBarImageColor3")
            end

            local contrast = library:create("Frame", {
                Parent = background,
                Name = "contrast",
                BorderColor3 = rgb(0, 0, 0),
                Size = dim2(1, 0, 1, -3),
                BorderSizePixel = 0,
                ZIndex = 2,
                BackgroundColor3 = rgb(255, 255, 255),
                AutomaticSize = cfg.scrolling and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
            });

            library:create("UIPadding", {
                Parent = contrast,
                PaddingTop = dim(0, 2),
                PaddingBottom = dim(0, 2),
                PaddingRight = dim(0, 0),
                PaddingLeft = dim(0, 4)
            })

            local UIGradient = library:create("UIGradient", {
                Parent = contrast,
                Rotation = 90,
                Color = rgbseq{
                    rgbkey(0, rgb(41, 41, 55)),
                    rgbkey(1, rgb(35, 35, 47))
                }
            }) library:apply_theme(UIGradient, "contrast", "Color")

            library:create("UIListLayout", {
                Parent = contrast,
                Padding = dim(0, 5),
                SortOrder = Enum.SortOrder.LayoutOrder
            }) library:apply_theme(UIGradient, "contrast", "Color")

            local UIGradient = library:create("UIGradient", {
                Parent = background,
                Rotation = 90,
                Color = rgbseq{
                    rgbkey(0, rgb(255, 255, 255)),
                    rgbkey(1, rgb(167, 167, 167))
                }
            }) library:apply_theme(UIGradient, "contrast", "Color")

            local stroke = library:create("UIStroke", {
                Parent = inline,
                Color = themes.preset.outline,
                LineJoinMode = Enum.LineJoinMode.Miter
            }) library:apply_theme(stroke, "outline", "Color")
        --

        function cfg.set_element_visible(bool)
            dropdown_REAL.Visible = bool

            if main_text then
                main_text.Visible = bool
            end
        end

        function cfg.set_visible(bool)
            library.current_element_open = cfg.ignore or cfg

            dropdown_holder.Visible = bool

            plus.Text = bool and "-" or "+"
            plus.TextSize = bool and 12 or 8

            if bool then
                if library.current_element_open and library.current_element_open ~= cfg and not cfg.ignore then
                    library.current_element_open.set_visible(false)
                    library.current_element_open.open = false
                end

                dropdown_holder.Size = dim2(0, dropdown.AbsoluteSize.X, 0, dropdown_holder.Size.Y.Offset)
                dropdown_holder.Position = dim2(0, dropdown.AbsolutePosition.X + 1, 0, dropdown.AbsolutePosition.Y + dropdown.AbsoluteSize.Y + 4)
            end
        end

        function cfg.set(value)
            local selected = {}

            local is_table = type(value) == "table"

            for _,v in next, cfg.option_instances do
                if v.Text == value or (is_table and find(value, v.Text)) then
                    insert(selected, v.Text)
                    cfg.multi_items = selected
                    v.TextColor3 = accentText(themes.preset.accent)
                else
                    v.TextColor3 = themes.preset.text
                end
            end

            text.Text = is_table and concat(selected, ", ") or selected[1] or "nun"
            flags[cfg.flag] = is_table and selected or selected[1]
            cfg.callback(flags[cfg.flag])
        end

        function cfg:refresh_options(refreshed_list)
            for _, v in next, cfg.option_instances do
                v:Destroy()
            end

            cfg.option_instances = {}

            for i,v in next, refreshed_list do
                local TextButton = library:create("TextButton", {
                    Parent = contrast,
                    FontFace = library.font,
                    TextColor3 = themes.preset.text,
                    BorderColor3 = rgb(0, 0, 0),
                    Size = dim2(1, 0, 0, 0),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    TextWrapped = true,
                    AutomaticSize = Enum.AutomaticSize.Y,
                    TextSize = 12,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = 2,
                    Text = v,
                    BackgroundColor3 = rgb(255, 255, 255)
                }) library:apply_theme(TextButton, "accent", "TextColor3")

                library:create("UIStroke", {
                    Parent = TextButton,
                    LineJoinMode = Enum.LineJoinMode.Miter
                })

                insert(cfg.option_instances, TextButton)

                TextButton.MouseButton1Down:Connect(function()
                    if cfg.multi then
                        local selected_index = find(cfg.multi_items, TextButton.Text)

                        if selected_index then
                            remove(cfg.multi_items, selected_index)
                        else
                            insert(cfg.multi_items, TextButton.Text)
                        end

                        cfg.set(cfg.multi_items)
                    else
                        cfg.set_visible(false)
                        cfg.open = false

                        cfg.set(TextButton.Text)
                    end
                end)
            end
        end

        dropdown.MouseButton1Click:Connect(function()
            cfg.open = not cfg.open

            cfg.set_visible(cfg.open)
        end)

        cfg:refresh_options(cfg.items)

        cfg.set(cfg.default)

        library.config_flags[cfg.flag] = cfg.set
        library.visible_flags[cfg.flag] = cfg.set_element_visible

        cfg.set_element_visible(cfg.visible)

        return setmetatable(cfg, library)
    end

    function library:button_holder(options)
        local cfg = {
            flag = options.flag or "hi",
            visible = options.visible or true,
        }

        local button_holder = library:create("TextLabel", {
            Parent = self.holder,
            Name = "",
            FontFace = library.font,
            TextColor3 = themes.preset.text,
            BorderColor3 = rgb(0, 0, 0),
            Text = "",
            ZIndex = 2,
            Size = dim2(1, -8, 0, 12),
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            TextXAlignment = Enum.TextXAlignment.Left,
            AutomaticSize = Enum.AutomaticSize.Y,
            TextYAlignment = Enum.TextYAlignment.Top,
            TextSize = 12,
            BackgroundColor3 = rgb(255, 255, 255),
        })

        self.current_holder = button_holder

        -- instances
            library:create("UIStroke", {
                Parent = button_holder,
                Name = ""
            })

            library:create("UIListLayout", {
                Parent = button_holder,
                Name = "",
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalFlex = Enum.UIFlexAlignment.Fill,
                Padding = dim(0, 5),
                SortOrder = Enum.SortOrder.LayoutOrder
            })
        --

        function cfg.set_element_visible(bool)
            button_holder.Visible = bool
        end

        cfg.set_element_visible(cfg.visible)

        library.visible_flags[cfg.flag] = cfg.set_element_visible

        return setmetatable(cfg, library)
    end

    function library:button(options)
        local cfg = {
            callback = options.callback or function() end,
            name = options.text or options.name or "Button",
        }

        local button = library:create("TextButton", {
            Parent = self.current_holder,
            Name = "",
            Position = dim2(0, 0, 0, 2),
            BorderColor3 = rgb(0, 0, 0),
            Size = dim2(1, -27, 0, 18),
            BorderSizePixel = 0,
            BackgroundColor3 = themes.preset.outline,
            Text = ""
        })

        fitControl(button)
        library:hoverify(button, button)

        library:apply_theme(button, "outline", "BackgroundColor3")

        local inline = library:create("Frame", {
            Parent = button,
            Name = "",
            ZIndex = 2;
            Position = dim2(0, 1, 0, 1),
            BorderColor3 = rgb(0, 0, 0),
            Size = dim2(1, -2, 1, -2),
            BorderSizePixel = 0,
            BackgroundColor3 = themes.preset.inline
        })

        library:apply_theme(inline, "inline", "BackgroundColor3")

        local background = library:create("Frame", {
            Parent = inline,
            Name = "",
            ZIndex = 2;
            Position = dim2(0, 1, 0, 1),
            BorderColor3 = rgb(0, 0, 0),
            Size = dim2(1, -2, 1, -2),
            BorderSizePixel = 0,
            BackgroundColor3 = themes.preset.accent
        })

        library:apply_theme(background, "accent", "BackgroundColor3")

        local _UIGradient = library:create("UIGradient", {
            Parent = background,
            Name = "",
            Rotation = 90,
            Color = rgbseq{
                rgbkey(0, rgb(255, 255, 255)),
                rgbkey(1, rgb(167, 167, 167))
            }
        })

        library:apply_theme(_UIGradient, "contrast", "Color")

        local contrast = library:create("Frame", {
            Parent = background,
            Name = "",
            ZIndex = 2;
            BorderColor3 = rgb(0, 0, 0),
            Size = dim2(1, 0, 1, 0),
            BorderSizePixel = 0,
            BackgroundColor3 = rgb(255, 255, 255)
        })

        local UIGradient = library:create("UIGradient", {
            Parent = contrast,
            Name = "",
            Rotation = 90,
            Color = rgbseq{
                rgbkey(0, rgb(41, 41, 55)),
                rgbkey(1, rgb(35, 35, 47))
            }
        })

        library:apply_theme(UIGradient, "contrast", "Color")

        local text = library:create("TextLabel", {
            Parent = contrast,
            Name = "",
            TextWrapped = true,
            ZIndex = 2;
            TextColor3 = themes.preset.text,
            BorderColor3 = rgb(0, 0, 0),
            Text = cfg.name,
            Size = dim2(1, -4, 1, 0),
            Position = dim2(0, 4, 0, -1),
            BackgroundTransparency = 1,
            TextTruncate = Enum.TextTruncate.AtEnd,
            BorderSizePixel = 0,
            FontFace = library.font,
            TextSize = 12,
            BackgroundColor3 = rgb(255, 255, 255)
        })

        local UIStroke = library:create("UIStroke", {
            Parent = text,
            Name = "",
            LineJoinMode = Enum.LineJoinMode.Miter
        })

        button.MouseButton1Click:Connect(function()
            cfg.callback()
        end)

        return setmetatable(cfg, library)
    end

    function library:label(options)
        local cfg = {name = options.text or options.name or "Label"}

        local dropdown = library:create("TextLabel", {
            Parent = self.holder,
            Name = "",
            FontFace = library.font,
            TextColor3 = themes.preset.text,
            BorderColor3 = rgb(0, 0, 0),
            Text = "",
            ZIndex = 2,
            Size = dim2(1, -8, 0, 12),
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            TextXAlignment = Enum.TextXAlignment.Left,
            AutomaticSize = Enum.AutomaticSize.Y,
            TextYAlignment = Enum.TextYAlignment.Top,
            TextSize = 12,
            BackgroundColor3 = rgb(255, 255, 255)
        })

        local UIStroke = library:create("UIStroke", {
            Parent = dropdown,
            Name = ""
        })

        local left_components = library:create("Frame", {
            Parent = dropdown,
            Name = "",
            BackgroundTransparency = 1,
            Position = dim2(0, 2, 0, -1),
            BorderColor3 = rgb(0, 0, 0),
            Size = dim2(0, 0, 0, 14),
            BorderSizePixel = 0,
            BackgroundColor3 = rgb(255, 255, 255)
        })

        local TextLabel = library:create("TextLabel", {
            Parent = left_components,
            Name = "",
            FontFace = library.font,
            TextColor3 = themes.preset.text,
            BorderColor3 = rgb(0, 0, 0),
            Text = cfg.name,
            BackgroundTransparency = 1,
            TextXAlignment = Enum.TextXAlignment.Left,
            BorderSizePixel = 0,
            AutomaticSize = Enum.AutomaticSize.Y,
            TextSize = 12,
            BackgroundColor3 = rgb(255, 255, 255)
        })

        local right_components = library:create("Frame", {
            Parent = dropdown,
            Name = "right_components",
            Position = dim2(1, -1, 0, 1),
            BorderColor3 = rgb(0, 0, 0),
            Size = dim2(0, 0, 0, 12),
            BorderSizePixel = 0,
            BackgroundColor3 = rgb(255, 255, 255)
        }) cfg.right_holder = right_components

        local list = library:create("UIListLayout", {
            Parent = right_components,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            Padding = dim(0, 4),
            Name = "list",
            SortOrder = Enum.SortOrder.LayoutOrder
        })

        local UIStroke = library:create("UIStroke", {
            Parent = TextLabel,
            Name = ""
        })

        function cfg.set_element_visible(bool) dropdown.Visible = bool end
        function cfg.set(text)
            TextLabel.Text = text
        end

        return setmetatable(cfg, library)
    end

function library:unload_menu()
    self.closed = true
    for _,connection in self.connections do connection:Disconnect() end
    for _,gui in self.guis do gui:Destroy() end

end
return library
