-- Default: launch the player overlay. Pass an options table for library mode.
-- Pass "atlanta" for the embedded UI alone. This file is the source of truth.
local function makeAtlanta()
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
            if instance == "ScreenGui" then ins.ResetOnSpawn = false end
    
            for prop, value in next, options do
                ins[prop] = value
            end
    
            if instance == "TextLabel" or instance == "TextButton" or instance == "TextBox" then
                if options.TextColor3 == nil then ins.TextColor3 = themes.preset.text end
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
                    LayoutOrder = options.order or 0,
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
                BackgroundTransparency = 1,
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
    
            cfg.root, cfg.title, cfg.background = section, text, background
            if self.compact then
                section.Name = "Section_" .. cfg.name
                ScrollingFrame.ScrollingEnabled = false
                ScrollingFrame.ScrollBarThickness = 0
                ScrollingFrame.AutomaticCanvasSize = Enum.AutomaticSize.None
                rows.Padding = dim(0, 3)
                local function resizeSection()
                    local height = math.ceil(rows.AbsoluteContentSize.Y)
                    elements.Size = dim2(1, 0, 0, height)
                    ScrollingFrame.Size = dim2(1, 0, 0, height + 5)
                    section.Size = dim2(1, -4, 0, height + 27)
                end
                library:connection(rows:GetPropertyChangedSignal("AbsoluteContentSize"), resizeSection)
                task.defer(resizeSection)
            end
    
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
    
            function cfg.set_element_visible(visible) button.Visible=visible end
    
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
    
    -- BEGIN UI EXTENSIONS
    -- Embedded inside makeAtlanta by sync-combat.py.
    local themeRefreshers={}
    local baseUpdateTheme=library.update_theme
    function library:update_theme(key,value)
        baseUpdateTheme(self,key,value)
        for _,refresh in ipairs(themeRefreshers) do refresh(themes.preset) end
    end
    function library:on_theme_refresh(refresh)
        table.insert(themeRefreshers,refresh)
        refresh(themes.preset)
    end
    
    function library:compact_column()
        local scroll=self:create("ScrollingFrame",{Parent=self.holder,Name="CompactColumn",
            Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,BorderSizePixel=0,
            CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,
            ScrollBarThickness=3,ScrollBarImageColor3=themes.preset.accent})
        self:apply_theme(scroll,"accent","ScrollBarImageColor3")
        self:create("UIListLayout",{Parent=scroll,Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder})
        return setmetatable({holder=scroll,compact=true},library)
    end
    
    function library:subtabs(names)
        self.title.Visible=false
        local pages,buttons={},{}
        local selected=names[1]
        local function repaint()
            for name,button in pairs(buttons) do
                button.TextColor3=name==selected and accentText(themes.preset.accent) or themes.preset.text
            end
        end
        local function select(name)
            if not pages[name] then return end
            selected=name
            for id,page in pairs(pages) do
                page.holder.Visible=id==name
            end
            repaint()
        end
        for index,name in ipairs(names) do
            local button=self:create("TextButton",{Parent=self.background,Name="Subtab_"..name,
                Text=name,FontFace=self.font,TextSize=12,AutoButtonColor=false,BorderSizePixel=0,
                BackgroundColor3=themes.preset.outline,Position=UDim2.new((index-1)/#names,1,0,2),
                Size=UDim2.new(1/#names,-2,0,17),ZIndex=3})
            self:apply_theme(button,"outline","BackgroundColor3")
            local holder=self:create("Frame",{Parent=self.holder,Name=name,BackgroundTransparency=1,
                Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y})
            self:create("UIListLayout",{Parent=holder,Padding=UDim.new(0,3),SortOrder=Enum.SortOrder.LayoutOrder,
                HorizontalAlignment=Enum.HorizontalAlignment.Center})
            pages[name]=setmetatable({holder=holder},library)
            buttons[name]=button
            self:connection(button.MouseButton1Click,function() select(name) end)
        end
        select(names[1])
        self:on_theme_refresh(repaint)
        return pages,select
    end
    
    function library:keybind(options)
        local cfg={key="None",mode=options.mode or "Toggle"}
        local parent=self.right_holder
        if not parent then
            local row=self:label({name=options.name or "Keybind"})
            parent=row.right_holder
        end
        local aliases={MouseButton1="MB1",MouseButton2="MB2",MouseButton3="MB3",None="None"}
        local button=self:create("TextButton",{Parent=parent,Name="Bind_"..options.flag,
            Size=UDim2.fromOffset(32,12),Text="None",FontFace=self.font,TextSize=12,
            AutoButtonColor=false,BackgroundColor3=themes.preset.outline,BorderSizePixel=0,ZIndex=4})
        self:apply_theme(button,"outline","BackgroundColor3")
        self:create("UICorner",{Parent=button,CornerRadius=UDim.new(0,2)})
        local border=self:create("UIStroke",{Parent=button,Name="BindBorder",Color=themes.preset.inline,
            ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
        local function repaint()
            local capturing=library.binding==cfg
            button.TextColor3=capturing and accentText(themes.preset.accent) or themes.preset.text
            border.Color=capturing and themes.preset.accent or themes.preset.inline
        end
        cfg.repaint=repaint
        function cfg.set(value)
            if type(value)=="table" then value=value.key end
            value=typeof(value)=="EnumItem" and value.Name or tostring(value or "None")
            value=value:match("^Enum%.KeyCode%.(.+)$") or value:match("^Enum%.UserInputType%.(.+)$") or value
            if value=="Unknown" or (options.allowMouse==false and value:match("^MouseButton[123]$")) then value="None" end
            if value~="None" and not value:match("^MouseButton[123]$") then
                local ok=pcall(function() return Enum.KeyCode[value] end)
                if not ok then value="None" end
            end
            cfg.key=value
            button.Text=aliases[value] or value
            button.Size=UDim2.fromOffset(math.max(30,#button.Text*7+8),12)
            library.flags[options.flag]=value
            repaint()
            if options.changed then options.changed(value) end
        end
        cfg.button=button
        self:connection(button.MouseButton1Click,function()
            local previous=library.binding
            library.binding=cfg button.Text="..."
            cfg.ignoreOpeningClickUntil=os.clock()+0.12
            if previous and previous~=cfg then previous.set(previous.key) end
            repaint()
        end)
        self:connection(button.MouseButton2Click,function()
            local previous=library.binding library.binding=nil
            if previous and previous~=cfg then previous.set(previous.key) end
            cfg.set("None")
        end)
        function cfg.capture(input)
            if library.binding~=cfg then return false end
            if input.KeyCode==Enum.KeyCode.Unknown then
                if options.allowMouse==false then return true end
                if input.UserInputType==Enum.UserInputType.MouseButton1 and os.clock()<(cfg.ignoreOpeningClickUntil or 0) then
                    return true
                end
            end
            library.capturedInput=input library.binding=nil
            local name=input.KeyCode~=Enum.KeyCode.Unknown and input.KeyCode.Name or input.UserInputType.Name
            if name=="Escape" then cfg.set(cfg.key)
            elseif name=="Backspace" or name=="Delete" then cfg.set("None")
            elseif input.KeyCode~=Enum.KeyCode.Unknown or name:match("^MouseButton[123]$") then cfg.set(name)
            else library.binding=cfg end
            repaint()
            return true
        end
        self:connection(uis.InputBegan,function(input,used)
            if cfg.capture(input) then return end
            if used or library.binding or library.capturedInput==input or uis:GetFocusedTextBox() then return end
            if cfg.key~="None" and (input.KeyCode.Name==cfg.key or input.UserInputType.Name==cfg.key) and options.callback then
                options.callback(true)
            end
        end)
        if cfg.mode=="Hold" and options.callback then
            self:connection(uis.InputEnded,function(input)
                if input.KeyCode.Name==cfg.key or input.UserInputType.Name==cfg.key then options.callback(false) end
            end)
            self:connection(uis.WindowFocusReleased,function() options.callback(false) end)
        end
        library.config_flags[options.flag]=cfg.set
        cfg.set(options.key or "None")
        self:on_theme_refresh(repaint)
        return cfg
    end
    
    -- END UI EXTENSIONS
    
    function library:unload_menu()
        self.closed = true
        for _,connection in self.connections do connection:Disconnect() end
        for _,gui in self.guis do gui:Destroy() end
    
    end
    return library
    end
    
    -- BEGIN EMBEDDED COMBAT
    local mountCombat = (function()
    -- BEGIN TARGETING CORE
    local targetingCore = (function()
    -- Pure selection/timing and typed method adapters, embedded by sync-combat.py.
    local Core={}
    
    function Core.keyboardToggle(inputType,key,binding)
        return inputType=="Keyboard" and type(binding)=="string"
            and binding~="None" and binding~="Unknown" and binding~=""
            and not binding:match("^MouseButton[123]$") and key==binding
    end
    
    function Core.smoothingAlpha(smoothing,dt)
        if smoothing<=0 then return 1 end
        return 1-math.exp(-math.max(0,dt)/(smoothing*0.035))
    end
    
    function Core.pick(candidates,settings)
        local best,score,tie
        for _,candidate in ipairs(candidates) do
            if candidate.screenDistance<=settings.fov and candidate.distance<=settings.distance
                and (not settings.team or not candidate.teammate)
                and (not settings.visible or candidate.visible) then
                local value=settings.priority=="Closest Distance" and candidate.distance or candidate.screenDistance
                local second=settings.priority=="Closest Distance" and candidate.screenDistance or candidate.distance
                if not best or value<score or (value==score and second<tie) then
                    best,score,tie=candidate,value,second
                end
            end
        end
        return best
    end
    
    function Core.reaction(state,candidate,now,delay,interval)
        if candidate==nil then state.candidate=nil state.since=nil return false end
        if state.candidate~=candidate then state.candidate=candidate state.since=now end
        if now-state.since+1e-9<delay then return false end
        if state.lastFire and now-state.lastFire+1e-9<interval then return false end
        state.lastFire=now
        return true
    end
    
    local legacy={FindPartOnRay=true,FindPartOnRayWithIgnoreList=true,FindPartOnRayWithWhitelist=true}
    local function finite(value) return value==value and value>-math.huge and value<math.huge end
    local function vector(value)
        return typeof(value)=="Vector3" and finite(value.X) and finite(value.Y) and finite(value.Z)
    end
    function Core.isWorldMethod(method)
        return method=="Raycast" or method=="Spherecast" or method=="Blockcast" or legacy[method]==true
    end
    
    function Core.redirect(method,args,point,camera)
        if not vector(point) then return nil end
        if method=="ScreenPointToRay" or method=="ViewportPointToRay" then
            if not camera or type(args[1])~="number" or type(args[2])~="number"
                or (args[3]~=nil and type(args[3])~="number") then return nil end
            local projected,onScreen
            if method=="ScreenPointToRay" then projected,onScreen=camera:WorldToScreenPoint(point)
            else projected,onScreen=camera:WorldToViewportPoint(point) end
            if not onScreen or not vector(projected) or projected.Z<=0 then return nil end
            -- Let the native camera method produce its own origin and unit ray.
            -- GUI coordinates, nonzero depth and all return semantics stay native.
            args[1],args[2]=projected.X,projected.Y
            return args
        end
        local origin,index,direction
        if legacy[method] then
            if typeof(args[1])~="Ray" then return nil end
            origin,direction=args[1].Origin,args[1].Direction
        elseif method=="Raycast" then origin,index=args[1],2
        elseif method=="Spherecast" then
            if type(args[2])~="number" or args[2]<=0 then return nil end
            origin,index=args[1],3
        elseif method=="Blockcast" then
            if typeof(args[1])~="CFrame" or typeof(args[2])~="Vector3" then return nil end
            origin,index=args[1].Position,3
        else return nil end
        direction=direction or args[index]
        if not vector(origin) or not vector(direction) then return nil end
        local delta=point-origin
        if delta.Magnitude<1e-6 or direction.Magnitude<1e-6 then return nil end
        local redirected=delta.Unit*direction.Magnitude
        if legacy[method] then args[1]=Ray.new(origin,redirected)
        else args[index]=redirected end
        return args
    end
    
    return Core
    
    end)()
    -- END TARGETING CORE
    -- Embedded into source.lua by sync-combat.py. Returns a mount function.
    return function(esp, ui, window, configSection)
        local Players = game:GetService("Players")
        local UIS = game:GetService("UserInputService")
        local Run = game:GetService("RunService")
        local World = game:GetService("Workspace")
        local Teams = game:GetService("Teams")
        local lp = Players.LocalPlayer
        local env = getgenv()
        local cfg = {
            aim=false, silent=false, trigger=false, expand=false,
            chance=100, method="Raycast",
            aimFov=150, aimSmoothing=5, aimBone="Head", aimPriority="Closest to Crosshair",
            aimVisible=true, aimTeam=true, aimDistance=500, aimOrigin="Crosshair",
            aimPrediction=false, aimLead=120, aimShowFov=false, silentShowFov=false, silentSnapline=false,
            silentFov=150, silentBone="Head", silentPriority="Closest to Crosshair",
            silentVisible=true, silentTeam=true, silentDistance=500,
            silentPrediction=false, silentLead=0.12,
            triggerDelay=150, triggerInterval=120, triggerTeam=true, triggerDistance=500,
            expandBone="Head", expandDistance=500, expandTeam=true,
            size=5, fly=false, noclip=false, speed=false, jump=false,
            infinite=false, animation=false, flySpeed=60, walkSpeed=32, jumpPower=70,
            animationId="", aimKey="MouseButton2", flyKey="F", noclipKey="N", animationKey="G",
            silentKey="None", triggerKey="None", expandKey="None",
            players={}, teams={},
        }
        local connections, controls, expanded, collisions = {}, {}, {}, {}
        local alive, focused, held = true, true, false
        local aimTarget,lockedPlayer,silentSnapshot,snapshotAt=nil,nil,nil,0
        local triggerState={}
        local flying, humState, track, trackId
        local status = {hooks={}, methods={}, lastError=nil, target=nil, active=false,reason="Starting",revision=7}
        esp.combat = {settings=cfg, controls=controls, status=status}
        local drawings={}
        local function hideDrawings()
            for _,drawing in pairs(drawings) do drawing.Visible=false end
        end
        local function connect(signal, fn)
            local c=signal:Connect(fn)
            table.insert(connections,c)
            return c
        end
        local function usable()
            if type(isrbxactive)=="function" then
                local ok,value=pcall(isrbxactive)
                if ok then focused=value end
            end
            return alive and focused and not UIS:GetFocusedTextBox()
        end
        local function inputAllowed()
            return usable() and not window.opened and not ui.binding
        end
        local function keyHeld(key,unbound)
            if ui.binding then return false end
            if key=="None" then return unbound==true end
            if key=="MouseButton1" or key=="MouseButton2" or key=="MouseButton3" then
                return UIS:IsMouseButtonPressed(Enum.UserInputType[key])
            end
            return UIS:IsKeyDown(Enum.KeyCode[key])
        end
        local function localBody()
            local c=lp.Character
            local h=c and c:FindFirstChildOfClass("Humanoid")
            local r=c and c:FindFirstChild("HumanoidRootPart")
            if h and h.Health>0 and r then return c,h,r end
        end
        local function restoreParts(cache)
            for part,values in pairs(cache) do
                if part.Parent then
                    for key,pair in pairs(values) do
                        if part[key]==pair.applied then part[key]=pair.original end
                    end
                end
                cache[part]=nil
            end
        end
        local function change(cache,part,key,value)
            local values=cache[part]
            if not values then values={} cache[part]=values end
            if not values[key] then values[key]={original=part[key]} end
            values[key].applied=value
            part[key]=value
        end
        local function stopFly()
            if not flying then return end
            local h=flying.humanoid
            if h.Parent and h.AutoRotate==false then h.AutoRotate=flying.autoRotate end
            if flying.root.Parent then flying.root.AssemblyLinearVelocity=Vector3.zero end
            flying.velocity:Destroy()
            flying.attachment:Destroy()
            flying=nil
        end
        local function stopTrack()
            if track then track:Stop(0) track:Destroy() track=nil end
            trackId=nil
        end
        local function restoreHumanoid()
            if humState then
                local h=humState.humanoid
                if h.Parent then
                    for key,pair in pairs(humState.values) do
                        if h[key]==pair.applied then h[key]=pair.original end
                    end
                end
                humState=nil
            end
        end
        local function reset()
            lockedPlayer=nil
            hideDrawings()
            held=false aimTarget=nil silentSnapshot=nil status.target=nil status.silentTarget=nil status.active=false status.held=false
            triggerState={}
            restoreParts(expanded) restoreParts(collisions)
            stopFly() stopTrack() restoreHumanoid()
        end
        local page=window:tab({name="Combat",order=-10,onOpen=function()
            if window.set_preview_page then window.set_preview_page(false) end
        end})
        local left,right=page:compact_column(),page:compact_column()
        configSection=configSection or left:section({name="Configuration"})
        local refreshVisibility=function() end
        local function add(section,kind,key,label,extra)
            local args=extra or {}
            args.name=label args.flag="combat_"..key
            args.default=cfg[key]
            if kind=="toggle" then args.enabled=cfg[key] end
            args.callback=function(v)
                if v==nil then return end
                cfg[key]=v
                if key:sub(1,3)=="aim" then lockedPlayer=nil end
                aimTarget=nil silentSnapshot=nil status.target=nil status.silentTarget=nil
                triggerState={}
                if kind=="toggle" and not v then
                    if key=="expand" then restoreParts(expanded) end
                    if key=="noclip" then restoreParts(collisions) end
                    if key=="fly" then stopFly() end
                    if key=="animation" then stopTrack() end
                    if key=="speed" or key=="jump" then restoreHumanoid() end
                end
                refreshVisibility()
            end
            controls[key]=section[kind](section,args)
            return controls[key]
        end
        local function toggle(s,k,n) return add(s,"toggle",k,n) end
        local function slider(s,k,n,min,max,step)
            return add(s,"slider",k,n,{min=min,max=max,interval=step or 1})
        end
        local function drop(s,k,n,items) return add(s,"dropdown",k,n,{items=items}) end
        local function bind(row,key)
            local activation=key=="aimKey" or key=="silentKey" or key=="triggerKey"
            controls[key]=row:keybind({flag="combat_"..key,key=cfg[key],
                mode=activation and "Hold" or "Toggle",allowMouse=activation,
                changed=function(value)
                    cfg[key]=value
                    if key=="aimKey" then lockedPlayer=nil end
                    held=false silentSnapshot=nil triggerState={}
                end})
        end
        local aim=left:section({name="Aimbot"})
        bind(toggle(aim,"aim","Enabled"),"aimKey")
        slider(aim,"aimFov","FOV Radius (px)",1,1000)
        drop(aim,"aimOrigin","Aim Origin",{"Crosshair","Cursor"})
        toggle(aim,"aimShowFov","Show FOV Circle")
        toggle(aim,"aimPrediction","Prediction")
        slider(aim,"aimLead","Prediction Lead (ms)",0,500)
        slider(aim,"aimSmoothing","Smoothing (0 = instant)",0,30)
        drop(aim,"aimBone","Target Bone",{"Head","Chest","Nearest"})
        drop(aim,"aimPriority","Target Priority",{"Closest to Crosshair","Closest Distance"})
        toggle(aim,"aimVisible","Visibility Check")
        toggle(aim,"aimTeam","Team Check")
        slider(aim,"aimDistance","Max Distance",1,2000)
        local silent=left:section({name="Silent Aim"})
        bind(toggle(silent,"silent","Enabled"),"silentKey")
        slider(silent,"chance","Hit Chance (%)",0,100)
        drop(silent,"method","Method",{"Raycast","FindPartOnRay","FindPartOnRayWithIgnoreList",
            "FindPartOnRayWithWhitelist","Spherecast","Blockcast","ScreenPointToRay","ViewportPointToRay","Mouse Aim"})
        slider(silent,"silentFov","FOV Radius (px)",1,1000)
        toggle(silent,"silentShowFov","Show FOV Circle")
        toggle(silent,"silentSnapline","Show Target Snap Line")
        drop(silent,"silentBone","Target Bone",{"Head","Chest","Nearest"})
        drop(silent,"silentPriority","Target Priority",{"Closest to Crosshair","Closest Distance"})
        toggle(silent,"silentVisible","Visibility Check")
        toggle(silent,"silentTeam","Team Check")
        slider(silent,"silentDistance","Max Distance",1,2000)
        toggle(silent,"silentPrediction","Prediction")
        slider(silent,"silentLead","Prediction Time (s)",0,0.5,0.01)
        local hookLabel=configSection:label({name="Hooks: inactive until enabled"})
        local runtimeLabel=configSection:label({name="Status: starting"})
        local trigger=left:section({name="Trigger Bot"})
        bind(toggle(trigger,"trigger","Enabled"),"triggerKey")
        slider(trigger,"triggerDelay","Reaction Delay (ms)",0,1000)
        slider(trigger,"triggerInterval","Repeat Interval (ms)",30,1000)
        toggle(trigger,"triggerTeam","Team Check")
        slider(trigger,"triggerDistance","Max Distance",1,2000)
        local hit=right:section({name="Hitbox Expander"})
        bind(toggle(hit,"expand","Enabled"),"expandKey")
        slider(hit,"size","Size (studs)",1,20)
        drop(hit,"expandBone","Target Bone",{"Head","HumanoidRootPart","UpperTorso","Torso"})
        slider(hit,"expandDistance","Max Distance",1,2000)
        toggle(hit,"expandTeam","Team Check")
        local whitelist=right:section({name="Whitelist"})
        local playerNames={}
        local function setList(key,values)
            cfg[key]={}
            for _,name in ipairs(values or {}) do cfg[key][playerNames[name] or name]=true end
            aimTarget=nil silentSnapshot=nil status.target=nil status.silentTarget=nil
        end
        local teamDrop=whitelist:dropdown({name="Teams",flag="combat_teams",items={},multi=true,default={},
            callback=function(v) setList("teams",v) end})
        local playerDrop=whitelist:dropdown({name="Players",flag="combat_players",items={},multi=true,default={},
            callback=function(v) setList("players",v) end})
        local function refreshLists()
            local names,teamNames={},{}
            playerNames={}
            for _,p in ipairs(Players:GetPlayers()) do
                if p~=lp then
                    local name=p.Name.." ["..p.UserId.."]"
                    playerNames[name]=p.UserId table.insert(names,name)
                end
            end
            for _,t in ipairs(Teams:GetTeams()) do table.insert(teamNames,t.Name) end
            table.sort(names) table.sort(teamNames)
            local selectedPlayers,selectedTeams={},{}
            for _,name in ipairs(names) do if cfg.players[playerNames[name]] then table.insert(selectedPlayers,name) end end
            for _,name in ipairs(teamNames) do if cfg.teams[name] then table.insert(selectedTeams,name) end end
            playerDrop:refresh_options(names) playerDrop.set(selectedPlayers)
            teamDrop:refresh_options(teamNames) teamDrop.set(selectedTeams)
        end
        refreshLists()
        connect(Players.PlayerAdded,refreshLists)
        connect(Players.PlayerRemoving,function() task.defer(function() if alive then refreshLists() end end) end)
        connect(Teams.ChildAdded,refreshLists) connect(Teams.ChildRemoved,refreshLists)
        local move=right:section({name="Movement"})
        local movementLabel=configSection:label({name="Movement: ready"})
        bind(toggle(move,"fly","Fly"),"flyKey")
        slider(move,"flySpeed","Fly speed",1,200)
        bind(toggle(move,"noclip","Noclip"),"noclipKey")
        toggle(move,"speed","Walkspeed") slider(move,"walkSpeed","Walk speed",0,150)
        toggle(move,"jump","Jump Power") slider(move,"jumpPower","Jump power",0,200)
        toggle(move,"infinite","Infinite Jump")
        bind(toggle(move,"animation","Loop Animation"),"animationKey")
        local animationLabel=move:label({name="Animation asset ID"})
        local colors=ui:theme_colors()
        local assetBox=ui:create("TextBox",{Parent=move.holder,Name="AnimationId",
            Size=UDim2.new(1,-8,0,22),BackgroundColor3=colors.high_contrast,
            TextColor3=colors.text,FontFace=ui.font,TextSize=12,
            Text="",PlaceholderText="rbxassetid://...",ClearTextOnFocus=false})
        ui:apply_theme(assetBox,"high_contrast","BackgroundColor3")
        local assetBorder=ui:create("UIStroke",{Parent=assetBox,Name="InputBorder",Color=colors.inline,
            ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
        ui:on_theme_refresh(function(palette)
            assetBox.PlaceholderColor3=palette.text:Lerp(palette.high_contrast,0.35)
            assetBorder.Color=palette.inline
        end)
        local function setAnimationId(value)
            cfg.animationId=tostring(value):match("%d+") or ""
            assetBox.Text=cfg.animationId ui.flags.combat_animation_id=cfg.animationId stopTrack()
        end
        ui.config_flags.combat_animation_id=setAnimationId
        connect(assetBox.FocusLost,function() setAnimationId(assetBox.Text) end)
        refreshVisibility=function()
            for _,prefix in ipairs({"aim","silent"}) do
                for _,suffix in ipairs({"Fov","Bone","Priority","Visible","Team","Distance"}) do
                    controls[prefix..suffix].set_element_visible(cfg[prefix])
                end
            end
            for _,pair in ipairs({{"aimSmoothing","aim"},{"aimPrediction","aim"},{"chance","silent"},{"method","silent"},
                {"silentPrediction","silent"},{"size","expand"},{"expandBone","expand"},
                {"expandDistance","expand"},{"expandTeam","expand"},{"triggerDelay","trigger"},
                {"triggerInterval","trigger"},{"triggerTeam","trigger"},{"triggerDistance","trigger"},
                {"flySpeed","fly"},{"walkSpeed","speed"},{"jumpPower","jump"}}) do
                controls[pair[1]].set_element_visible(cfg[pair[2]])
            end
            controls.aimFov.set_element_visible(cfg.aim or cfg.aimShowFov)
            controls.aimOrigin.set_element_visible(cfg.aim or cfg.aimShowFov)
            controls.silentFov.set_element_visible(cfg.silent or cfg.silentShowFov)
            controls.aimLead.set_element_visible(cfg.aim and cfg.aimPrediction)
            controls.silentLead.set_element_visible(cfg.silent and cfg.silentPrediction)
            animationLabel.set_element_visible(cfg.animation)
            assetBox.Visible=cfg.animation
        end
        refreshVisibility()
        local config=configSection:label({name="Preferences"})
        configSection:button_holder({})
        for _,action in ipairs({"Save","Load"}) do
            configSection:button({name=action.." Combat Config",callback=function()
                local ok,err=pcall(function()
                    local path="AtlantaCombat.json"
                    if action=="Save" then
                        assert(type(writefile)=="function","writefile unavailable")
                        local values=game:GetService("HttpService"):JSONDecode(ui:get_config())
                        for key in pairs(values) do if key:sub(1,7)~="combat_" then values[key]=nil end end
                        writefile(path,game:GetService("HttpService"):JSONEncode(values))
                    else
                        assert(type(readfile)=="function","readfile unavailable")
                        local values=game:GetService("HttpService"):JSONDecode(readfile(path))
                        for key in pairs(values) do if key:sub(1,7)~="combat_" then values[key]=nil end end
                        for _,key in ipairs({"aim","silent","trigger","expand","fly","noclip","speed","jump","infinite","animation"}) do
                            values["combat_"..key]=false
                        end
                        ui:load_config(game:GetService("HttpService"):JSONEncode(values))
                        -- Loading preferences never arms a mutating feature.
                        for _,key in ipairs({"aim","silent","trigger","expand","fly","noclip","speed","jump","infinite","animation"}) do controls[key].set(false) end
                        reset()
                    end
                end)
                config.set(ok and (action.." complete") or tostring(err))
            end})
        end
        local function eligible(p,teamCheck)
            if p==lp or cfg.players[p.UserId] or (p.Team and cfg.teams[p.Team.Name]) then return false end
            if teamCheck and lp.Team and p.Team==lp.Team and not p.Neutral and not lp.Neutral then return false end
            local c=p.Character
            local h=c and c:FindFirstChildOfClass("Humanoid")
            return h and h.Health>0 and c or nil
        end
        local function visible(part,origin)
            local params=RaycastParams.new()
            params.FilterType=Enum.RaycastFilterType.Exclude
            params.FilterDescendantsInstances=lp.Character and {lp.Character} or {}
            local result=World:Raycast(origin,part.Position-origin,params)
            return not result or result.Instance:IsDescendantOf(part.Parent)
        end
        local bodyNames={"Head","UpperTorso","Torso","LowerTorso","HumanoidRootPart",
            "LeftUpperArm","RightUpperArm","LeftLowerArm","RightLowerArm","LeftHand","RightHand",
            "LeftUpperLeg","RightUpperLeg","LeftLowerLeg","RightLowerLeg","LeftFoot","RightFoot",
            "Left Arm","Right Arm","Left Leg","Right Leg"}
        local function selectTarget(camera,root,prefix,preferredPlayer)
            local settings={fov=cfg[prefix.."Fov"],distance=cfg[prefix.."Distance"],
                priority=cfg[prefix.."Priority"],visible=cfg[prefix.."Visible"],team=cfg[prefix.."Team"]}
            local useCursor=prefix=="aim" and cfg.aimOrigin=="Cursor"
            local origin=camera.ViewportSize/2
            if useCursor then origin=UIS:GetMouseLocation()-game:GetService("GuiService"):GetGuiInset() end
            local candidates={}
            for _,p in ipairs(Players:GetPlayers()) do
                local c=eligible(p,settings.team)
                if c then
                    local names
                    if cfg[prefix.."Bone"]=="Nearest" then names=bodyNames
                    elseif cfg[prefix.."Bone"]=="Chest" then
                        names={c:FindFirstChild("UpperTorso") and "UpperTorso" or "Torso"}
                    else names={"Head"} end
                    local nearestBone
                    for _,name in ipairs(names) do
                        local part=c:FindFirstChild(name)
                        if part and part:IsA("BasePart") then
                            local distance=(part.Position-root.Position).Magnitude
                            local point=part.Position
                            if prefix=="silent" and cfg.silentPrediction then point+=part.AssemblyLinearVelocity*cfg.silentLead end
                            local screen,onScreen
                            if useCursor then screen,onScreen=camera:WorldToScreenPoint(point)
                            else screen,onScreen=camera:WorldToViewportPoint(point) end
                            local delta=(Vector2.new(screen.X,screen.Y)-origin).Magnitude
                            local insideFov=delta<=settings.fov or (useCursor and p==preferredPlayer)
                            if onScreen and screen.Z>0 and insideFov and distance<=settings.distance then
                                local aimPoint=point
                                if prefix=="aim" and cfg.aimPrediction then
                                    aimPoint=point+part.AssemblyLinearVelocity*(cfg.aimLead/1000)
                                end
                                local candidate={player=p,part=part,point=aimPoint,distance=distance,
                                    screenDistance=delta,visible=not settings.visible or visible(part,camera.CFrame.Position)}
                                if candidate.visible and (not nearestBone or delta<nearestBone.screenDistance) then
                                    nearestBone=candidate
                                end
                            end
                        end
                    end
                    if nearestBone then
                        if p==preferredPlayer then return nearestBone end
                        table.insert(candidates,nearestBone)
                    end
                end
            end
            return targetingCore.pick(candidates,settings)
        end
        local aimGuideColor=Color3.fromRGB(105,205,255)
        local silentGuideColor=Color3.fromRGB(255,118,180)
        local function drawOverlay(key,kind,color)
            if type(Drawing)~="table" or type(Drawing.new)~="function" then return nil end
            if not drawings[key] then
                local object=Drawing.new(kind)
                object.Color=color
                object.Transparency=1
                object.Thickness=1.5
                if kind=="Circle" then object.Filled=false object.NumSides=96 end
                drawings[key]=object
            end
            return drawings[key]
        end
        local function renderGuides(camera)
            local center=camera.ViewportSize/2
            local aimOrigin=cfg.aimOrigin=="Cursor" and UIS:GetMouseLocation() or center
            if cfg.aimShowFov then
                local circle=drawOverlay("aimFov","Circle",aimGuideColor)
                if circle then circle.Position=aimOrigin circle.Radius=cfg.aimFov circle.Visible=true end
            elseif drawings.aimFov then drawings.aimFov.Visible=false end
            if cfg.silentShowFov then
                local circle=drawOverlay("silentFov","Circle",silentGuideColor)
                if circle then circle.Position=center circle.Radius=cfg.silentFov circle.Visible=true end
            elseif drawings.silentFov then drawings.silentFov.Visible=false end
            if drawings.snapline then drawings.snapline.Visible=false end
            if cfg.silentSnapline and silentSnapshot then
                local point,onScreen=camera:WorldToViewportPoint(silentSnapshot.point)
                if onScreen and point.Z>0 then
                    local line=drawOverlay("snapline","Line",silentGuideColor)
                    if line then
                        line.From=center
                        line.To=Vector2.new(point.X,point.Y)
                        line.Visible=true
                    end
                end
            end
        end
        -- Hooks remain as inert forwarding wrappers after teardown. Reuse one pair
        -- across reruns: replacing another script's newer hook would break its chain.
        local hooks=env.AtlantaCombatHooks
        if type(hooks)~="table" then hooks={} env.AtlantaCombatHooks=hooks end
        local owner={}
        hooks.owner=owner hooks.dispatch=nil hooks.mouse=nil
        local function silentTarget()
            local t=silentSnapshot
            if not cfg.silent or not inputAllowed() or not keyHeld(cfg.silentKey,true)
                or not t or not t.accepted or os.clock()-snapshotAt>0.15 then return nil end
            local c=eligible(t.player,cfg.silentTeam)
            if not c or not t.part:IsDescendantOf(c) then return nil end
            return t
        end
        local function dispatch(object,method,args)
            if method~=cfg.method then return nil end
            if targetingCore.isWorldMethod(method) then
                if object~=World then return nil end
            elseif object~=World.CurrentCamera then return nil end
            local t=silentTarget()
            if not t then return nil end
            local changed=targetingCore.redirect(method,args,t.point,object==World.CurrentCamera and object or nil)
            if changed then status.methods[method]=(status.methods[method] or 0)+1 end
            return changed
        end
        local mouse=lp:GetMouse()
        local function installHooks()
            if type(hookmetamethod)~="function" or type(checkcaller)~="function" then return false,"hookmetamethod / checkcaller unavailable" end
            if cfg.method~="Mouse Aim" and (type(getnamecallmethod)~="function" or type(setnamecallmethod)~="function") then
                return false,"getnamecallmethod / setnamecallmethod unavailable"
            end
            local wrap=type(newcclosure)=="function" and newcclosure or function(fn) return fn end
            if not hooks.namecall and type(getnamecallmethod)=="function" then
                local original
                original=hookmetamethod(game,"__namecall",wrap(function(object,...)
                    local method=getnamecallmethod()
                    if not checkcaller() and hooks.dispatch then
                        local args=table.pack(...)
                        local ok,changed,result=pcall(hooks.dispatch,object,method,args)
                        if type(setnamecallmethod)=="function" then setnamecallmethod(method) end
                        if ok then
                            if result then return result end
                            if changed then return original(object,table.unpack(changed,1,changed.n)) end
                        end
                    end
                    return original(object,...)
                end))
                hooks.namecall=true
            end
            if not hooks.index then
                local original
                original=hookmetamethod(game,"__index",wrap(function(object,key)
                    if not checkcaller() and hooks.mouse then
                        local ok,value=pcall(hooks.mouse,object,key)
                        if ok and value~=nil then return value end
                    end
                    return original(object,key)
                end))
                hooks.index=true
            end
            hooks.dispatch=function(object,method,args)
                -- Nested instance calls during selection can change the executor's
                -- namecall slot. Restore it before forwarding to the original hook.
                if type(setnamecallmethod)~="function" then return nil end
                local ok,changed,result=pcall(dispatch,object,method,args)
                setnamecallmethod(method)
                if ok then return changed,result end
                status.lastError=tostring(changed)
            end
            hooks.mouse=function(object,key)
                if object~=mouse or cfg.method~="Mouse Aim" or (key~="Hit" and key~="Target" and key~="UnitRay") then return nil end
                local t=silentTarget()
                if not t then return nil end
                status.methods["Mouse Aim"]=(status.methods["Mouse Aim"] or 0)+1
                if key=="Target" then return t.part end
                if key=="UnitRay" then
                    local camera=World.CurrentCamera
                    if not camera then return nil end
                    local delta=t.point-camera.CFrame.Position
                    if delta.Magnitude<1e-6 then return nil end
                    return Ray.new(camera.CFrame.Position,delta.Unit)
                end
                return CFrame.new(t.point)*t.part.CFrame.Rotation
            end
            status.hooks={namecall=hooks.namecall==true,index=hooks.index==true}
            local ready=cfg.method=="Mouse Aim" and hooks.index==true or cfg.method~="Mouse Aim" and hooks.namecall==true
            return ready,ready and "installed" or "Selected method unsupported"
        end
        connect(UIS.InputBegan,function(input,used)
            if ui.binding or ui.capturedInput==input then return end
            if not used and not UIS:GetFocusedTextBox() and input.UserInputType==Enum.UserInputType.Keyboard
                and input.KeyCode==Enum.KeyCode.Insert then
                window.set_menu_visibility(not window.opened)
                reset()
                return
            end
            if used or input.UserInputType~=Enum.UserInputType.Keyboard or not usable() then return end
            for _,pair in ipairs({{"fly","flyKey"},{"noclip","noclipKey"},{"animation","animationKey"},
                {"expand","expandKey"}}) do
                if targetingCore.keyboardToggle(input.UserInputType.Name,input.KeyCode.Name,cfg[pair[2]]) then
                    controls[pair[1]].set(not cfg[pair[1]])
                end
            end
        end)
        connect(UIS.WindowFocusReleased,function() focused=false reset() end)
        connect(UIS.WindowFocused,function() focused=true end)
        connect(lp.CharacterAdded,reset) connect(lp.CharacterRemoving,reset)
        connect(UIS.JumpRequest,function()
            if cfg.infinite and usable() then
                local _,h=localBody()
                if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
            end
        end)
        local hookAttempted
        local function render(dt)
            local camera=World.CurrentCamera
            local c,h,root=localBody()
            if not usable() or not camera or not root then
                reset()
                status.reason=not focused and "Game window unfocused" or UIS:GetFocusedTextBox() and "Typing" or "Waiting for living character / camera"
                runtimeLabel.set("Status: "..status.reason)
                movementLabel.set("Status: "..status.reason)
                return
            end
            status.active=true
            if cfg.silent and hookAttempted~=cfg.method then
                hookAttempted=cfg.method
                local ok,ready,message=pcall(installHooks)
                status.methodReady=ok and ready==true
                status.method=cfg.method
                status.lastError=not ok and tostring(ready) or (not ready and message or nil)
                hookLabel.set(status.lastError or "Hooks installed; weapon path unverified")
            elseif not cfg.silent then hookAttempted=nil end
            if cfg.silent and status.methodReady then
                hookLabel.set(cfg.method..": "..tostring(status.methods[cfg.method] or 0).." redirects; weapon unverified")
            end
            held=keyHeld(cfg.aimKey,false)
            local canAim=cfg.aim and held and not window.opened
            if not canAim then lockedPlayer=nil end
            aimTarget=cfg.aim and selectTarget(camera,root,"aim",lockedPlayer) or nil
            lockedPlayer=canAim and aimTarget and aimTarget.player or nil
            silentSnapshot=cfg.silent and selectTarget(camera,root,"silent") or nil
            if silentSnapshot then silentSnapshot.accepted=math.random()*100<cfg.chance end
            snapshotAt=os.clock()
            status.target=aimTarget and aimTarget.player.UserId or nil
            status.targetBone=aimTarget and aimTarget.part.Name or nil
            status.silentTarget=silentSnapshot and silentSnapshot.player.UserId or nil
            status.silentBone=silentSnapshot and silentSnapshot.part.Name or nil
            status.held=held
            status.reason=window.opened and "Close menu for aim / trigger" or
                cfg.aim and (cfg.aimKey=="None" and "Aim: assign a key"
                    or not held and "Aim: waiting for "..cfg.aimKey
                    or aimTarget and ("Aim: locked on "..aimTarget.player.Name)
                    or "Aim: no target passes FOV, distance and filters") or "Ready"
            runtimeLabel.set("Status: "..status.reason)
            movementLabel.set(cfg.animation and cfg.animationId=="" and "Animation: enter an asset ID" or "Movement: ready")
            if canAim and aimTarget then
                local position=camera.CFrame.Position
                if (aimTarget.point-position).Magnitude>1e-6 then
                    camera.CFrame=camera.CFrame:Lerp(CFrame.lookAt(position,aimTarget.point),targetingCore.smoothingAlpha(cfg.aimSmoothing,dt))
                end
            end
            renderGuides(camera)
            if cfg.trigger and keyHeld(cfg.triggerKey,true) and inputAllowed() then
                local center=camera.ViewportSize/2
                local ray=camera:ViewportPointToRay(center.X,center.Y)
                local params=RaycastParams.new() params.FilterType=Enum.RaycastFilterType.Exclude params.FilterDescendantsInstances={c}
                local result=World:Raycast(ray.Origin,ray.Direction*cfg.triggerDistance,params)
                local candidate
                if result then
                    local parent=result.Instance
                    while parent and parent~=World do
                        if parent:IsA("Model") then
                            local p=Players:GetPlayerFromCharacter(parent)
                            if p then if eligible(p,cfg.triggerTeam) then candidate=p end break end
                        end
                        parent=parent.Parent
                    end
                end
                status.triggerTarget=candidate and candidate.UserId or nil
                if targetingCore.reaction(triggerState,candidate,os.clock(),cfg.triggerDelay/1000,cfg.triggerInterval/1000) then
                    if type(mouse1click)=="function" then mouse1click()
                    else local tool=c:FindFirstChildOfClass("Tool") if tool then tool:Activate() end end
                end
            else targetingCore.reaction(triggerState,nil,os.clock(),0,0) status.triggerTarget=nil end
        end
        local function physics()
            local c,h,root=localBody()
            local cam=World.CurrentCamera
            if not usable() or not root or not cam then reset() return end
            local retained={}
            if cfg.expand then
                for _,p in ipairs(Players:GetPlayers()) do
                    local char=eligible(p,cfg.expandTeam)
                    local part=char and char:FindFirstChild(cfg.expandBone)
                    if part and part:IsA("BasePart") and (part.Position-root.Position).Magnitude<=cfg.expandDistance then
                        retained[part]=true
                        change(expanded,part,"Size",Vector3.new(cfg.size,cfg.size,cfg.size))
                        change(expanded,part,"Transparency",0.7) change(expanded,part,"CanCollide",false)
                    end
                end
            end
            for part,values in pairs(expanded) do
                if not retained[part] then restoreParts({[part]=values}) expanded[part]=nil end
            end
            if cfg.noclip then
                for _,part in ipairs(c:QueryDescendants("BasePart")) do change(collisions,part,"CanCollide",false) end
            else restoreParts(collisions) end
            if humState and humState.humanoid~=h then restoreHumanoid() end
            if cfg.speed or cfg.jump then
                if not humState then humState={humanoid=h,values={}} end
                local function property(key,value)
                    local pair=humState.values[key]
                    if not pair then pair={original=h[key]} humState.values[key]=pair end
                    pair.applied=value h[key]=value
                end
                if cfg.speed then property("WalkSpeed",cfg.walkSpeed) end
                if cfg.jump then
                    if h.UseJumpPower then property("JumpPower",cfg.jumpPower)
                    elseif World.Gravity>0 then property("JumpHeight",cfg.jumpPower^2/(2*World.Gravity)) end
                end
            elseif humState then restoreHumanoid() end
            if flying and flying.root~=root then stopFly() end
            if cfg.fly then
                if not flying then
                    local attachment=Instance.new("Attachment") attachment.Name="AtlantaFlight" attachment.Parent=root
                    local velocity=Instance.new("LinearVelocity")
                    velocity.Attachment0=attachment velocity.RelativeTo=Enum.ActuatorRelativeTo.World
                    velocity.MaxForce=math.huge velocity.VectorVelocity=Vector3.zero velocity.Parent=root
                    flying={root=root,humanoid=h,autoRotate=h.AutoRotate,attachment=attachment,velocity=velocity}
                    h.AutoRotate=false
                end
                local direction=Vector3.zero
                for _,axis in ipairs({{"W",cam.CFrame.LookVector},{"S",-cam.CFrame.LookVector},
                    {"D",cam.CFrame.RightVector},{"A",-cam.CFrame.RightVector},
                    {"Space",Vector3.yAxis},{"LeftControl",-Vector3.yAxis}}) do
                    if UIS:IsKeyDown(Enum.KeyCode[axis[1]]) then direction+=axis[2] end
                end
                flying.velocity.VectorVelocity=direction.Magnitude>0 and direction.Unit*cfg.flySpeed or Vector3.zero
            else stopFly() end
            if cfg.animation and cfg.animationId~="" then
                if trackId~=cfg.animationId then
                    stopTrack()
                    local animator=h:FindFirstChildOfClass("Animator")
                    if animator then
                        local animation=Instance.new("Animation") animation.AnimationId="rbxassetid://"..cfg.animationId
                        local ok,value=pcall(animator.LoadAnimation,animator,animation)
                        animation:Destroy()
                        if ok then track=value trackId=cfg.animationId track.Looped=true track:Play()
                        else status.lastError=tostring(value) controls.animation.set(false) end
                    end
                end
            else stopTrack() end
        end
        local function guarded(fn,...)
            local ok,err=pcall(fn,...)
            if not ok then
                status.lastError=tostring(err) reset()
                runtimeLabel.set("Error: "..status.lastError)
                movementLabel.set("Error: "..status.lastError)
            end
        end
        local renderKey="AtlantaCombat_"..game:GetService("HttpService"):GenerateGUID(false)
        Run:BindToRenderStep(renderKey,Enum.RenderPriority.Last.Value-1,function(dt) guarded(render,dt) end)
        connect(Run.PreSimulation,function() guarded(physics) end)
        window.open_combat=page.open_tab
        return function()
            alive=false
            Run:UnbindFromRenderStep(renderKey)
            for _,connection in ipairs(connections) do connection:Disconnect() end
            if hooks.owner==owner then hooks.dispatch=nil hooks.mouse=nil hooks.owner=nil end
            reset()
            for _,drawing in pairs(drawings) do drawing:Remove() end
        end
    end
    
    end)()
    -- END EMBEDDED COMBAT
    
    local function makeESP(...)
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
        material="ForceField", breathing=true, breathIntensity=100, breathSpeed=100, effect="None", effectInterval=9,
        transparency=0, reflectance=70, accessories=true, boneColor=white, boneWidth=2, boneOutline=true,
        highlight = options.showSettings == true, shade = 0,
        accent = rgb(148,191,255), tint = rgb(230,203,255), weaponColor = white,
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
    -- Classic R6 SpecialMesh heads ignore the material on their parent Part.
    -- Use the same native mesh fallback as the comparison scene when available.
    local function headTemplate(part)
        if part.Name~="Head" or not part:IsA("Part") then return end
        local mesh=part:FindFirstChildOfClass("SpecialMesh")
        if not mesh or mesh.MeshType~=Enum.MeshType.Head then return end
        local character=players.LocalPlayer.Character
        local head=character and character:FindFirstChild("Head")
        if head and head:IsA("MeshPart") then return head end
    end
    
    local function surface(part)
        local template=headTemplate(part)
        local source=template or part
        local original=source.Archivable
        if not original then source.Archivable=true end
        local ok,copy=pcall(source.Clone,source)
        if not original then source.Archivable=false end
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
        copy.CastShadow,copy.LocalTransparencyModifier,copy.MaterialVariant = false,0,""
        if template then
            copy.Size=Vector3.one*part.Size.Y*1.23
            copy.CFrame=part.CFrame
        end
        return copy,template~=nil
    end
    
    local contour=(function()
        local V=Vector3.new
        local pi,abs,cos,floor,clamp=math.pi,math.abs,math.cos,math.floor,math.clamp
        local assets=game:GetService("AssetService")
        local image,content,closed
        local bind={}
        local function region(name,x0,x1,y0,y1,depth)
            bind[name]={V((x0+x1)/2,(y0+y1)/2,0),V(x1-x0,y1-y0,depth)*.5}
        end
        region("Head",-.625,.625,1,2.25,1.25)
        region("Torso",-1,1,-1,1,1)
        region("UpperTorso",-1,1,-.35,1,1)
        region("LowerTorso",-1,1,-1,-.35,1)
        for _,sign in ipairs({-1,1}) do
            local side=sign<0 and "Left" or "Right"
            local arm,leg=1.5*sign,.5*sign
            region(side.." Arm",arm-.5,arm+.5,-1,1,1)
            region(side.." Leg",leg-.5,leg+.5,-3,-1,1)
            region(side.."UpperArm",arm-.5,arm+.5,0,1,1)
            region(side.."LowerArm",arm-.5,arm+.5,-.75,0,1)
            region(side.."Hand",arm-.5,arm+.5,-1,-.75,1)
            region(side.."UpperLeg",leg-.5,leg+.5,-2,-1,1)
            region(side.."LowerLeg",leg-.5,leg+.5,-2.75,-2,1)
            region(side.."Foot",leg-.5,leg+.5,-3,-2.75,1)
        end
        local names={"None","Contour","Open Contour","Rising Lines","Double Layer","Radial Flow","Light Sweep"}
        -- One compressed clip per selected pattern, one decoded frame shared
        -- by every rig and the menu. The clip is data only, never executed.
        local clips={}
        local files={Contour="contour",["Open Contour"]="open",["Rising Lines"]="rising",
            ["Double Layer"]="double",["Radial Flow"]="radial",["Light Sweep"]="sweep"}
        local width,height,frames=480,576,101
        local pixels=Vector2.new(width,height)
        local encoding=game:GetService("EncodingService")
        local function fetch(file)
            local url="https://raw.githubusercontent.com/eduardonash/esp-lib.lua/759adba7b2f9318d0f2e1ae16278b9a9210c2915/patterns/"..file..".ff"
            local bytes=buffer.fromstring(game:HttpGet(url))
            assert(buffer.readstring(bytes,0,4)=="FF01" and buffer.readu16(bytes,4)==width
                and buffer.readu16(bytes,6)==height and buffer.readu32(bytes,8)==frames,"Invalid pattern header")
            local offsets,pos={},12
            for i=0,frames-1 do
                local n=buffer.readu32(bytes,pos)
                assert(n>0 and pos+4+n<=buffer.len(bytes),"Incomplete pattern")
                offsets[i]=pos+4
                pos+=4+n
            end
            assert(pos==buffer.len(bytes),"Unexpected pattern data")
            return {bytes=bytes,offsets=offsets}
        end
        local function request(file)
            clips[file]=false
            task.defer(function()
                for attempt=1,3 do
                    if closed then return end
                    local ok,result=pcall(fetch,file)
                    if closed then return end
                    if ok then clips[file]=result return end
                    if attempt==3 then
                        warn("ForceField pattern download failed",file,result)
                        clips[file]={retry=os.clock()+15}
                        return
                    end
                    task.wait(attempt)
                end
            end)
        end
        local variant,cycle,previous,last,failed
        local started,interval,envelope
        local renderPass,worked=0,-1
        local function step() renderPass+=1 end
        local function update(style)
            local file=files[style.effect]
            if not file or closed then return end
            if worked==renderPass and variant==file then return last and content end
            worked=renderPass
            local now=os.clock()
            if variant~=file then
                variant,cycle,last,previous=file,0,nil,now
            end
            local clip=clips[file]
            if clip==nil or (clip and clip.retry and now>=clip.retry) then request(file) end
            if not clip or clip.retry then previous=now return end
            if not content then
                image=assert(assets:CreateEditableImage({Size=pixels}))
                content=Content.fromObject(image)
            end
            local period=style.effectInterval or 9
            if not last or period~=interval then started,interval=now,period end
            envelope=1
            if period>0 then
                local elapsed=(now-started)%period
                local duration=math.min(3,period*.75)
                local f=clamp(math.min(elapsed,duration-elapsed)/math.min(.65,duration*.4),0,1)
                envelope=f*f*(3-2*f)
            end
            cycle=(cycle+(now-previous)*style.breathSpeed/420)%1
            previous=now
            if envelope==0 and last then return content end
            local frame=floor(cycle*frames)
            if last~=frame then
                local offset=clip.offsets[frame]
                local packed=buffer.create(buffer.readu32(clip.bytes,offset-4))
                buffer.copy(packed,0,clip.bytes,offset,buffer.len(packed))
                local rgba=encoding:DecompressBuffer(packed,Enum.CompressionAlgorithm.Zstd)
                assert(buffer.len(rgba)==width*height*4,"Invalid ForceField frame")
                image:WritePixelsBuffer(Vector2.zero,pixels,rgba)
                last=frame
            end
            return content
        end
        local function prepare(style,alpha)
            if not style.enabled or not style.highlight or style.material~="ForceField" or not style.effect or style.effect=="None" or alpha>=1 or failed then return end
            local ok,map=pcall(update,style)
            if not ok then
                failed=true
                warn("ForceField pattern unavailable",map)
                return
            end
            if map then
                local strength=style.breathing and style.breathIntensity/100 or 0
                -- Keep line cores visible at maximum breathing intensity.
                -- The interval and transparency controls still fade to zero.
                local pulse=1-clamp(strength,0,1.5)*.10*(1+cos(2*pi*last/frames))
                return 1-(1-alpha)*envelope*pulse
            end
        end
        local function release(state)
            if not state.pattern then return end
            for _,tex in ipairs(state.pattern) do tex:Destroy() end
            state.pattern,state.fade,state.cap=nil,nil,nil
        end
        local function apply(state,p,fade,eye,cf)
            if not fade then release(state) return end
            if fade>=1 then
                if state.pattern and state.fade~=1 then
                    for _,tx in ipairs(state.pattern) do tx.Transparency=1 end
                    state.fade=1
                end
                return
            end
            if not state.pattern or state.dim~=p.Size then
                release(state)
                state.dim=p.Size
                state.pattern={}
                state.right,state.up,state.front=nil,nil,nil
                local region=bind[p.Name]
                local center=region and region[1] or Vector3.zero
                local span=region and region[2]*2 or p.Size
                state.cx,state.cy=center.X,center.Y
                state.span=span
                -- Skip internal end caps. On transparent joints these show
                -- through the adjoining limb as a second, crossing pattern.
                local name=p.Name
                state.top=not region or name=="Head" or name=="Torso" or name=="UpperTorso"
                    or name:find("Arm$") and not name:find("Lower") or name:find("Foot$")
                state.bottom=not region or name:find("Hand$") or name:find("Foot$")
                    or name:find(" Arm$") or name:find(" Leg$")
                for _,face in ipairs({Enum.NormalId.Right,Enum.NormalId.Top,Enum.NormalId.Front}) do
                    local dir=Vector3.FromNormalId(face)
                    local side,cap=dir.X~=0,dir.Y~=0
                    if cap and not state.top and not state.bottom then continue end
                    local width=side and p.Size.Z or p.Size.X
                    local height=cap and p.Size.Z or p.Size.Y
                    local u=side and span.Z or span.X
                    local v=cap and span.Z or span.Y
                    local tx=Instance.new("Texture")
                    tx.Name="ForceFieldPattern"
                    tx.Face=face
                    tx.TextureContent=content
                    tx.Color3=Color3.new(2,2,2)
                    tx.StudsPerTileU=5*width/u
                    tx.StudsPerTileV=6*height/v
                    -- Texture offsets increase to the right and down. Use the
                    -- same vertical interval on each upright face at a joint.
                    tx.OffsetStudsV=(2.5-center.Y-v/2)*height/v
                    if cap then tx.OffsetStudsU=(2.5+center.X-u/2)*width/u end
                    tx.Transparency=fade
                    tx.Parent=p
                    table.insert(state.pattern,tx)
                    if cap then state.cap=tx end
                end
                state.fade=fade
            elseif abs(state.fade-fade)>.015 then
                for _,tex in ipairs(state.pattern) do
                    if tex~=state.cap or state.capVisible then tex.Transparency=fade end
                end
                state.fade=fade
            end
            -- Reuse one texture per axis. Avoid a second layer of lines showing
            -- through from the opposite side of a transparent limb.
            local view=(cf or p.CFrame):PointToObjectSpace(eye)
            local right,up,front=view.X>=0,view.Y>=0,view.Z<0
            -- Unfold the visible side from its shared edge with the front/back.
            -- The front looks down local +Z, so its horizontal axis is -X.
            local span=state.span
            if right~=state.right or front~=state.front then
                local edge=2.5+(front and -1 or 1)*(state.cx+(right and .5 or -.5)*span.X)
                state.pattern[1].OffsetStudsU=(edge-(right==front and span.Z or 0))*state.dim.Z/span.Z
                state.pattern[1].Face=right and Enum.NormalId.Right or Enum.NormalId.Left
                state.right=right
            end
            if state.cap and up~=state.up then
                state.capVisible=(up and state.top) or (not up and state.bottom)
                state.cap.Transparency=state.capVisible and fade or 1
                local edge=2.5-state.cy+(up and -.5 or .5)*span.Y
                state.pattern[2].OffsetStudsV=(edge-(up and span.Z or 0))*state.dim.Z/span.Z
                state.pattern[2].Face=up and Enum.NormalId.Top or Enum.NormalId.Bottom
                state.up=up
            end
            if front~=state.front then
                state.pattern[#state.pattern].OffsetStudsU=(2.5+(front and -state.cx or state.cx)-span.X*.5)*state.dim.X/span.X
                state.pattern[#state.pattern].Face=front and Enum.NormalId.Front or Enum.NormalId.Back
                state.front=front
            end
        end
        local function destroy()
            closed=true
            table.clear(clips)
            if image then image:Destroy() end
            content,image=nil,nil
        end
        return {step=step,names=names,prepare=prepare,apply=apply,release=release,destroy=destroy}
    end)()
    
    local materialNames = {"ForceField","Glass","Neon","SmoothPlastic"}
    local materials = {}
    for _,name in ipairs(materialNames) do materials[name] = Enum.Material[name] end
    local function chamsAppearance(style)
        local material = materials[style.material] or Enum.Material.SmoothPlastic
        local transparency = 1 - math.clamp(style.alpha/100,0,1) * (1-math.clamp(style.transparency/100,0,1))
        local reflectance = material == Enum.Material.Glass and math.clamp(style.reflectance/100,0,1) or 0
        return material,transparency,reflectance,style.tint,contour.prepare(style,transparency)
    end
    
    local function setSurface(part,material,color,transparency,reflectance)
        if part.Material~=material then part.Material=material end
        part.Color = color
        if part.Reflectance~=reflectance then part.Reflectance=reflectance end
        part.Transparency = transparency
    end
    
    -- The menu ViewportFrame needs its own approximation of the world fill.
    local function previewTint(state,p,enabled)
        local core=state.core
        if not enabled then
            if core then core:Destroy() state.core=nil end
            return
        end
        if not core then
            core=p:Clone()
            for _,child in ipairs(core:GetChildren()) do
                if not child:IsA("SpecialMesh") then child:Destroy() end
            end
            core.Name="ForceFieldTint"
            core.Material=Enum.Material.SmoothPlastic
            core.Reflectance=0
            state.core=core
            state.coreColor,state.coreSize,state.coreAlpha=nil,nil,nil
        end
        if state.coreSize~=p.Size then state.coreSize=p.Size core.Size=p.Size*.985 end
        if state.coreColor~=p.Color then state.coreColor=p.Color core.Color=p.Color end
        if state.coreAlpha~=p.Transparency then
            state.coreAlpha=p.Transparency
            core.Transparency=1-.17*(1-p.Transparency)
        end
        core.CFrame=p.CFrame
        if not core.Parent then core.Parent=p end
    end
    
    -- Transparent materials must replace the local appearance. Leaving the original
    -- underneath would show the opaque shirt through the ForceField.
    local function conceal(mesh,object)
        local value = object.LocalTransparencyModifier
        if value ~= 1 then
            mesh.original[object] = value
            object.LocalTransparencyModifier = 1
        end
    end
    
    local function releaseSurface(mesh)
        contour.release(mesh)
        for object,value in pairs(mesh.original) do
            if object.LocalTransparencyModifier == 1 then object.LocalTransparencyModifier = value end
        end
        mesh.fill:Destroy()
    end
    
    local function clearChams(data)
        if not data.shell then return end
        for _,mesh in pairs(data.meshes) do releaseSurface(mesh) end
        data.shell:Destroy()
        data.shell,data.meshes,data.fieldFill,data.fieldRig=nil,nil,nil,nil
    end
    
    local function chams(instance,data,style,height)
        local cache=bodycache[instance]
        local material,transparency,reflectance,color,fade=chamsAppearance(style)
        if not cache or transparency>=1 then return end
        if data.shell and not data.shell.Parent then clearChams(data) end
        if not data.shell then
            data.shell=Instance.new("Model")
            data.shell.Name="AtlantaChams"
            data.meshes={}
        end
        if data.shell.Parent~=camera then data.shell.Parent=camera end
        -- One depth-tested fill follows the whole rig without per-limb copies.
        if material==Enum.Material.ForceField then
            local fill=data.fieldFill
            if not fill then
                -- Roblox excludes translucent surfaces from a plain model's
                -- highlight pass. Only the local render model needs this stub.
                local rig=Instance.new("Humanoid")
                rig.Name="ForceFieldRig"
                rig.RequiresNeck=false
                rig.EvaluateStateMachine=false
                rig.BreakJointsOnDeath=false
                rig.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
                rig.Parent=data.shell
                data.fieldRig=rig
                fill=Instance.new("Highlight")
                fill.Name="ForceFieldFill"
                fill.DepthMode=Enum.HighlightDepthMode.Occluded
                fill.OutlineTransparency=1
                fill.Adornee=data.shell
                data.fieldFill=fill
            end
            if fill.FillColor~=color then fill.FillColor=color end
            local alpha=1-.17*(1-transparency)
            if math.abs(fill.FillTransparency-alpha)>1e-5 then fill.FillTransparency=alpha end
            if not fill.Parent then fill.Parent=data.shell end
        elseif data.fieldFill then
            data.fieldFill:Destroy()
            data.fieldRig:Destroy()
            data.fieldFill,data.fieldRig=nil,nil
        end
        data.lit=true
        for _,part in ipairs(cache.surfaces) do
            if not part.Parent or part.Name=="HumanoidRootPart" or part.Transparency>=1 then continue end
            if not style.accessories and part.Parent:IsA("Accessory") then continue end
            local mesh=data.meshes[part]
            if not mesh then
                if part.LocalTransparencyModifier>=1 then continue end
                local fill,classicHead=surface(part)
                if not fill then continue end
                mesh={fill=fill,original={},classicHead=classicHead}
                data.meshes[part]=mesh
                fill.Parent=data.shell
            end
            mesh.frame=data.frame
            local fill=mesh.fill
            if mesh.size~=part.Size then
                mesh.size=part.Size
                fill.Size=mesh.classicHead and Vector3.one*mesh.size.Y*1.23 or mesh.size
            end
            local cf=part.CFrame
            fill.CFrame=cf
            if mesh.material~=material or mesh.color~=color or mesh.transparency~=transparency or mesh.reflectance~=reflectance then
                setSurface(fill,material,color,transparency,reflectance)
                mesh.material,mesh.color,mesh.transparency,mesh.reflectance=material,color,transparency,reflectance
            end
            local body=part.Parent==instance
            contour.apply(mesh,fill,body and fade,camera.CFrame.Position,cf)
            conceal(mesh,part)
            if mesh.scan~=cache.nextScan then
                mesh.scan=cache.nextScan
                for _,child in ipairs(part:GetChildren()) do
                    if child:IsA("Decal") then conceal(mesh,child) end
                end
            end
        end
        for part,mesh in pairs(data.meshes) do
            if mesh.frame~=data.frame then
                releaseSurface(mesh)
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
        if data.box and style.highlight and not data.sampleHealth and style.alpha>0 then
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
            local start = data.origin or origin(esplib)
            local head=instance:FindFirstChild("Head")
            local target=vec(x,a.Y)
            if head and head:IsA("BasePart") then
                if data.project then
                    target=data.project(head.Position)
                else
                    local point=camera:WorldToViewportPoint(head.Position)
                    if point.Z>0 then target=vec(point.X,point.Y)+esplib.offset end
                end
            end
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
        contour.step()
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
        local function layer(name, z)
            local v = Instance.new("ViewportFrame")
            v.Name, v.ZIndex = name, 21+z
            v.BackgroundTransparency = 1
            v.AnchorPoint, v.Position = vec(0.5,0.5), UDim2.fromScale(0.5,0.5)
            v.Size = UDim2.fromScale(1,1)
            v.CurrentCamera = cam
            v.Ambient = rgb(205,205,205)
            v.LightDirection = Vector3.new(-0.5,-1,-0.5)
            v.Parent = scene
            return v
        end
        local body = layer("Avatar",2)
        local tint = layer("Chams",3)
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
        if headTemplate(head) then
            local replacement=surface(head)
            if replacement then
                mask.Head:Destroy()
                replacement.Parent=mask
            end
        end
        local previewParts=mask:GetChildren()
        local patternStates={}
        for _,p in ipairs(previewParts) do patternStates[p]={} end
        mask.Parent=tint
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
            local material,transparency,reflectance,color,fade=chamsAppearance(style)
            local lit = style.enabled and style.highlight and transparency<1
            body.Visible,tint.Visible = not lit,lit
            if not style.enabled then
                body.Position=UDim2.fromScale(0.5,0.5)
                return
            end
            if lit and (preview.material~=material or preview.color~=color or preview.transparency~=transparency or preview.reflectance~=reflectance) then
                preview.material,preview.color,preview.transparency,preview.reflectance=material,color,transparency,reflectance
                for _,p in ipairs(previewParts) do setSurface(p,material,color,transparency,reflectance) end
            end
            for p,state in pairs(patternStates) do
                previewTint(state,p,lit and material==Enum.Material.ForceField)
                contour.apply(state,p,lit and fade,data.eye)
            end
            local inset = game:GetService("GuiService"):GetGuiInset()
            local start = scene.AbsolutePosition + inset
            data.clipStart, data.clipEnd = start+vec(4,4), start+area-vec(4,4)
            local center = start + area/2
            local low, high = vec(1e6,1e6),vec(-1e6,-1e6)
            for _,point in ipairs(points) do
                local p = cf:PointToObjectSpace(point)
                local pixel = vec(p.X,-p.Y)*(focal/-p.Z)
                low, high = low:Min(pixel), high:Max(pixel)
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
            body.Position = UDim2.new(0.5,shift.X,0.5,shift.Y)
            tint.Position = body.Position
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
            local visible=window.opened and preview.enabled and panel.Visible and window.panel.Enabled
            if not visible and not wasVisible then return end
            elapsedFrame+=dt
            if visible and not drag and elapsedFrame<1/30 then return end
            data.frame+=1
            if visible then update(elapsedFrame) end
            if not visible or not style.enabled then
                for _,state in pairs(patternStates) do contour.release(state) end
            end
            elapsedFrame,wasVisible=0,visible
            sweep(data)
        end)
        local onPlayers=true
        function preview.setPage(active)
            onPlayers=active
            panel.Visible=active and preview.enabled
        end
        function preview.show(value)
            preview.enabled=value
            panel.Visible=value and onPlayers
        end
        function preview.dispose()
            for _,state in pairs(patternStates) do contour.release(state) end
            panel:Destroy()
            for _,entry in pairs(data.objects) do entry.object:Remove() end
        end
        return preview
    end
    
    
    local previewPanel, iconLayer
    local screenTools, combatCleanup
    local function mountScreenTools(visuals,misc,watermark)
        local visualColumn=visuals:compact_column()
        ui:create("UISizeConstraint",{Parent=visualColumn.holder,MaxSize=Vector2.new(340,10000)})
        local visualPanel=visualColumn:section({name=""})
        local pages,selectPage=visualPanel:subtabs({"Visuals","Other"})
        local cross,tone=pages.Visuals,pages.Other
        local shortcuts=misc:compact_column():section({name="Keybinds"})
        local stats=misc:compact_column():section({name="Performance"})
        local cfg,controls={},{}
        local hud={frame=0,objects={},profile={style={alpha=100}}}
        local updateVisibility=function() end
        local function add(section,kind,key,title,value,extra)
            local opt=extra or {}
            cfg[key]=value
            opt.flag,opt.name,opt.default="screen_"..key,title,value
            opt.callback=function(v) cfg[key]=v updateVisibility() end
            controls[key]=section[kind](section,opt)
            return controls[key]
        end
        local function toggle(section,key,name,on)
            return add(section,"toggle",key,name,on or false)
        end
        local function slider(section,key,name,val,lo,hi,suffix)
            return add(section,"slider",key,name,val,{min=lo,max=hi,interval=1,suffix=suffix or ""})
        end
        local function picker(row,key,title,value)
            cfg[key]=value
            cfg[key.."Alpha"]=1
            controls[key]=row:colorpicker({name=title,flag="screen_"..key,color=value,alpha=1,
                callback=function(c,a) cfg[key],cfg[key.."Alpha"]=c,a or 1 end})
        end
        picker(toggle(cross,"cross","Crosshair"),"ink","Crosshair Color",Color3.new(1,1,1))
        add(cross,"dropdown","shape","Shape","Cross",{items={"Cross","T","Dot"}})
        toggle(cross,"dot","Center Dot",true)
        toggle(cross,"outline","Outline",true)
        slider(cross,"length","Length",7,1,30," px")
        slider(cross,"gap","Gap",4,0,24," px")
        slider(cross,"width","Thickness",2,1,6," px")
        picker(toggle(tone,"grade","Color Correction"),"tint","Scene Tint",Color3.new(1,1,1))
        slider(tone,"brightness","Brightness",0,-50,50,"%")
        slider(tone,"contrast","Contrast",0,-100,100,"%")
        slider(tone,"saturation","Saturation",0,-100,100,"%")
        local colorActions=tone:button_holder({})
        local resetColors=tone:button({name="Reset Colors",callback=function()
            for _,k in ipairs({"brightness","contrast","saturation"}) do controls[k].set(0) end
            controls.tint.set(Color3.new(1,1,1),1)
        end})
        toggle(stats,"monitor","Show Performance Monitor")
        toggle(stats,"fps","FPS",true)
        toggle(stats,"ping","Ping",true)
        toggle(stats,"time","Frame Time",true)
        slider(stats,"refresh","Update Interval",500,250,2000," ms")
        local readings=stats:label({name="Waiting for samples"})
        local bindings={Crosshair="cross",
            ["Color Correction"]="grade",["Performance Monitor"]="monitor"}
        for _,name in ipairs({"Crosshair","Color Correction","Performance Monitor"}) do
            local key=bindings[name]
            local id=key.."Key"
            controls[id]=shortcuts:label({name=name}):keybind({flag="screen_"..id,key="None",
                allowMouse=false,
                changed=function(v) cfg[id]=v end})
        end
        shortcuts:label({name="Menu  |  Right Shift"})
        shortcuts:label({name="Recenter  |  Ctrl + Right Shift"})
        ui:connection(user_input_service.InputBegan,function(input,used)
            if used or ui.binding or ui.capturedInput==input or user_input_service:GetFocusedTextBox()
                or input.UserInputType~=Enum.UserInputType.Keyboard then return end
            for _,key in pairs(bindings) do
                local binding=cfg[key.."Key"]
                if binding and binding~="None" and binding~="Unknown" and input.KeyCode.Name==binding then
                    controls[key].set(not cfg[key])
                    break
                end
            end
        end)
        updateVisibility=function()
            for _,pair in ipairs({{"shape","cross"},{"dot","cross"},{"outline","cross"},{"length","cross"},
                {"gap","cross"},{"width","cross"},
                {"brightness","grade"},{"contrast","grade"},{"saturation","grade"}}) do
                controls[pair[1]].set_element_visible(cfg[pair[2]])
            end
            resetColors.set_element_visible(cfg.grade)
            colorActions.set_element_visible(cfg.grade)
        end
        updateVisibility()
        window.visual_pages=pages
        window.select_visual_page=selectPage
        local filter
        local function cameraEffects(cam)
            if cfg.grade and cam then
                if not filter then
                    filter=Instance.new("ColorCorrectionEffect")
                    filter.Name="AtlantaColorCorrection"
                end
                local tint=Color3.new(1,1,1):Lerp(cfg.tint,cfg.tintAlpha)
                if filter.TintColor~=tint then filter.TintColor=tint end
                if math.abs(filter.Brightness-cfg.brightness/100)>.00001 then filter.Brightness=cfg.brightness/100 end
                if math.abs(filter.Contrast-cfg.contrast/100)>.00001 then filter.Contrast=cfg.contrast/100 end
                if math.abs(filter.Saturation-cfg.saturation/100)>.00001 then filter.Saturation=cfg.saturation/100 end
                if filter.Parent~=cam then filter.Parent=cam end
            elseif filter then filter:Destroy() filter=nil end
        end
        local function mark(id,x,y,w,h)
            local pos,size=vec(round(x-w/2),round(y-h/2)),vec(w,h)
            if cfg.outline then rect(hud,id.."Border",pos-vec(1,1),size+vec(2,2),black,10,true,1,cfg.inkAlpha) end
            rect(hud,id,pos,size,cfg.ink,11,true,1,cfg.inkAlpha)
        end
        local function paint(cam)
            hud.frame+=1
            if cam and cfg.cross then
                local center=cam.ViewportSize/2
                if cfg.cross then
                    local x,y,w,l=center.X,center.Y,cfg.width,cfg.length
                    local d=cfg.gap+l/2
                    if cfg.shape~="Dot" then
                        mark("left",x-d,y,l,w)
                        mark("right",x+d,y,l,w)
                        mark("down",x,y+d,w,l)
                        if cfg.shape=="Cross" then mark("up",x,y-d,w,l) end
                    end
                    if cfg.dot or cfg.shape=="Dot" then mark("dot",x,y,w,w) end
                end
            end
            sweep(hud)
        end
        local elapsed,count,shown=0,0,false
        watermark.set_visible(false)
        ui:connection(run_service.RenderStepped,function(dt)
            local cam=workspace.CurrentCamera
            cameraEffects(cam)
            paint(cam)
            if shown~=cfg.monitor then
                shown=cfg.monitor
                watermark.set_visible(shown)
                elapsed,count=0,0
            end
            if not shown and not window.opened then return end
            elapsed,count=elapsed+dt,count+1
            if elapsed*1000<cfg.refresh then return end
            local values={}
            if cfg.fps then table.insert(values,round(count/elapsed).." FPS") end
            if cfg.time then table.insert(values,string.format("%.1f ms/frame",elapsed*1000/count)) end
            if cfg.ping then table.insert(values,round(players.LocalPlayer:GetNetworkPing()*1000).." ms ping") end
            local text=#values>0 and table.concat(values,"  |  ") or "Select a metric"
            readings.set(text)
            if shown then watermark.change_text(text) end
            elapsed,count=0,0
        end)
        window.screen=controls
        return function()
            if filter then filter:Destroy() end
            for _,entry in pairs(hud.objects) do entry.object:Remove() end
        end
    end
    
    function espfunctions.show_settings()
        if window then window.set_menu_visibility(true); return window end
        ui = options.atlanta or makeAtlanta()
        local view = workspace.CurrentCamera.ViewportSize
        local side=math.clamp(math.min(view.X-32,view.Y-90),350,650)
        window = ui:window({name="Atlanta", size=UDim2.fromOffset(side,math.clamp(view.Y-110,350,630))})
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
        window.set_preview_page=function(visible) if previewPanel then previewPanel.setPage(visible) end end
        ui:set_ui_size(12)
        local watermark = ui:watermark({default="Player ESP"})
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
    
        local function page(name)
            return window:tab({name=name,onOpen=function()
                if previewPanel then previewPanel.setPage(name=="ESP") end
            end})
        end
        local firstTab=page("ESP")
        local visuals=page("Visuals")
        local misc=page("Misc")
        local client=page("Settings")
        local general=firstTab:column():section({name="Players, Boxes & Labels"})
        local appearance=firstTab:column():section({name="Effects & Presets"})
        local settingsColumn=client:compact_column()
        local menu=settingsColumn:section({name="Interface"})
        local combatConfig=settingsColumn:section({name="Combat Config"})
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
            swatch(toggle("armor","Armor Bar"),"accent","Armor Color")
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
            swatch(toggle("highlight","Chams"),"tint","Chams Color")
            -- Older slots store just the active look in the normal controls.
            -- Save the other materials alongside those flags.
            local function newPalette()
                return {
                    ForceField={color="E6CBFF",transparency=0},
                    Glass={color="C9E7FF",transparency=36},
                    Neon={color="FF285A",transparency=0},
                    SmoothPlastic={color="37DEAE",transparency=0},
                }
            end
            local palette=newPalette()
            local rainbowFlag=flags.."tint_RAINBOW_FLAG"
            local function showMaterialControls(value)
                g.controls.reflectance.set_element_visible(value=="Glass")
                local enabled=value=="ForceField"
                g.controls.effect.set_element_visible(enabled)
                local active=enabled and style.effect~="None"
                for _,id in ipairs({"breathing","breathIntensity","breathSpeed","effectInterval"}) do
                    g.controls[id].set_element_visible(active)
                end
            end
            local function selectMaterial(value)
                if not materials[value] then return end
                if g.controls.effectInterval then showMaterialControls(value) end
                if value==style.material then return end
                local current=palette[style.material] or palette.SmoothPlastic
                current.color=(g.saved.tint or style.tint):ToHex()
                current.transparency=style.transparency
                current.rainbow=g.rainbows[rainbowFlag] or ui.flags[rainbowFlag] or false
                style.material=value
                local nextLook=palette[value]
                local color=Color3.fromHex(nextLook.color)
                if synced then
                    -- Theme sync is a temporary override of the selected material.
                    g.saved.tint=color
                    g.rainbows[rainbowFlag]=nextLook.rainbow or nil
                else
                    ui.config_flags[rainbowFlag](nextLook.rainbow==true)
                    g.controls.tint.set(color,1)
                end
                g.controls.transparency.set(nextLook.transparency)
            end
            g.controls.material=section:dropdown({name="Material",flag=flags.."material",items=materialNames,
                default=style.material,callback=selectMaterial})
            slide("transparency","Chams Transparency (%)",0,100)
            slide("reflectance","Glass Reflectance (%)",0,100)
            g.controls.effect=section:dropdown({name="ForceField Effect",flag=flags.."effect",items=contour.names,
                default=style.effect,callback=function(value)
                    style.effect=value
                    if g.controls.effectInterval then showMaterialControls(style.material) end
                end})
            toggle("breathing","Effect Breathing")
            slide("breathIntensity","Breathing Intensity (%)",0,150)
            slide("breathSpeed","Effect Speed (%)",25,300)
            slide("effectInterval","Effect Interval (s, 0 = Always)",0,30)
            showMaterialControls(style.material)
            toggle("accessories","Include Accessories")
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
                    local inactive=table.clone(palette)
                    inactive[style.material]=nil
                    if synced then values[rainbowFlag]=g.rainbows[rainbowFlag]==true end
                    writefile(path,http:JSONEncode({sync=synced,values=values,materials=inactive}))
                    return "Saved "..slot
                end
                if not isfile(path) then return slot.." is empty" end
                local cfg=http:JSONDecode(readfile(path))
                local values={}
                for key,value in pairs(cfg.values) do
                    if key:sub(1,#flags)==flags then values[key]=value end
                end
                -- Older slots used opacity and could reference a removed finish.
                local materialKey=flags.."material"
                if values[materialKey]=="Contour" then
                    values[materialKey]="ForceField"
                    values[flags.."effect"]="Contour"
                end
                values[flags.."veins"]=nil
                if not table.find(contour.names,values[flags.."effect"] or "") then values[flags.."effect"]="None" end
                if values[materialKey] and not materials[values[materialKey]] then
                    values[materialKey]="SmoothPlastic"
                end
                if not values[flags.."transparency"] and type(values[flags.."opacity"])=="number" then
                    values[flags.."transparency"]=100-math.clamp(values[flags.."opacity"],0,100)
                end
                -- Select first so unordered config callbacks cannot write the saved
                -- swatch and transparency to the previously selected material.
                local selected=values[materialKey] or style.material
                values[materialKey]=nil
                values[flags.."reflectance"]=values[flags.."reflectance"] or 70
                values[flags.."breathIntensity"]=values[flags.."breathIntensity"] or 100
                values[flags.."fieldTint"]=nil
                values[flags.."effectInterval"]=values[flags.."effectInterval"] or 9
                values[flags.."breathSpeed"]=values[flags.."breathSpeed"] or 100
                setSync(false)
                g.controls.material.set(selected)
                palette=newPalette()
                if type(cfg.materials)=="table" then
                    for key,look in pairs(cfg.materials) do
                        if palette[key] and type(look)=="table" and type(look.color)=="string"
                            and look.color:match("^%x%x%x%x%x%x$") and type(look.transparency)=="number" then
                            palette[key]=look
                        end
                    end
                end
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
        combatCleanup=mountCombat(esplib,ui,window,combatConfig)
        screenTools=mountScreenTools(visuals,misc,watermark)
        window.open_visuals=visuals.open_tab
        window.open_misc=misc.open_tab
        section:slider({name="Control Size",flag="overlay_control_size",
            min=12,max=15,interval=1,default=12,callback=function(level) ui:set_ui_size(level) end})
        section:button_holder({})
        section:button({name="Hide Menu (Right Shift)",callback=function() window.set_menu_visibility(false) end})
        if not ui:apply_preset(options.theme or "Atlanta") then ui:apply_preset("Atlanta") end
        setSync(options.syncTheme == true)
        window.open_settings = client.open_tab
        window.set_theme = function(name) return ui:apply_preset(name) end
        window.get_theme = function() return table.clone(ui:theme_colors()) end
        window.open_style = client.open_tab
        window.open_players = firstTab.open_tab
        window.open_esp = firstTab.open_tab
        window.set_sync = setSync
        window.set_material = ui.config_flags.esp_Players_material
        window.set_chams_color = ui.config_flags.esp_Players_tint
        window.set_chams_transparency = ui.config_flags.esp_Players_transparency
        window.set_tracers = ui.config_flags.esp_Players_lines
        window.set_breath_intensity = ui.config_flags.esp_Players_breathIntensity
        window.set_effect_interval = ui.config_flags.esp_Players_effectInterval
        window.set_breath_speed = ui.config_flags.esp_Players_breathSpeed
        window.set_effect = ui.config_flags.esp_Players_effect
        window.set_breathing = ui.config_flags.esp_Players_breathing
        window.set_glass_reflectance = ui.config_flags.esp_Players_reflectance
        keyConnection = user_input_service.InputBegan:Connect(function(input, consumed)
            if not consumed and not ui.binding and ui.capturedInput~=input and input.KeyCode == Enum.KeyCode.RightShift then
                if user_input_service:IsKeyDown(Enum.KeyCode.LeftControl) or user_input_service:IsKeyDown(Enum.KeyCode.RightControl) then
                    window.set_menu_visibility(true)
                    task.defer(centerMenu)
                else
                    window.set_menu_visibility(not window.opened)
                end
            end
        end)
        window.open_combat()
        return window
    end
    
    function espfunctions.unload()
        if combatCleanup then combatCleanup() combatCleanup=nil end
        if screenTools then screenTools() screenTools=nil end
        if keyConnection then keyConnection:Disconnect(); keyConnection = nil end
        if previewPanel then previewPanel.dispose(); previewPanel = nil end
        if iconLayer then iconLayer:Destroy(); iconLayer=nil end
        if ui then ui:unload_menu(); window, ui = nil, nil end
    
        if renderKey then run_service:UnbindFromRenderStep(renderKey); renderKey = nil end
        for instance in pairs(espinstances) do espfunctions.remove(instance) end
        contour.destroy()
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
    end
    
    local mode = ...
    if mode == "atlanta" then return makeAtlanta() end
    if type(mode) == "table" then return makeESP(mode) end
    
    local players = game:GetService("Players")
    local env = getgenv()
    if env.Priv9PlayerOverlay then env.Priv9PlayerOverlay.unload() end
    if env.AtlantaPlayerOverlay then env.AtlantaPlayerOverlay.unload() end
    
    local esp = makeESP({
        isolated = true, excludeAccessories = true, showSettings = true, preview = true, theme = "Bordeaux", syncTheme = true,
    })
    
    local connections = {}
    local function attach(character)
        esp.add_box(character)
        esp.add_healthbar(character)
        esp.add_name(character)
        esp.add_distance(character)
        esp.add_tracer(character)
    end
    
    local function watch(player)
        if player == players.LocalPlayer or connections[player] then return end
        connections[player] = {
            player.CharacterAdded:Connect(attach),
            player.CharacterRemoving:Connect(esp.remove),
        }
        if player.Character then attach(player.Character) end
    end
    
    local function forget(player)
        if not connections[player] then return end
        for _, connection in ipairs(connections[player]) do connection:Disconnect() end
        connections[player] = nil
        if player.Character then esp.remove(player.Character) end
    end
    
    local joined = players.PlayerAdded:Connect(watch)
    local left = players.PlayerRemoving:Connect(forget)
    for _, player in ipairs(players:GetPlayers()) do watch(player) end
    
    local unload = esp.unload
    function esp.unload()
        joined:Disconnect()
        left:Disconnect()
        for player in pairs(connections) do forget(player) end
        unload()
        if env.AtlantaPlayerOverlay == esp then env.AtlantaPlayerOverlay = nil end
    end
    env.AtlantaPlayerOverlay = esp
    return esp
    
