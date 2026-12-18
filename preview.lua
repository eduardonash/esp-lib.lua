-- Mount the sample in a new SfixUiLib window. All geometry is local to the card.
return function(library)
    local window = library:window({ name = "ESP", suffix = "Preview", gameInfo = "Local sample" })
    local page = window:tab({ name = "Settings", icon = "settings" })
    local controls = page:column({}):section({ name = "Overlay" })
    local sample = page:column({}):section({ name = "Sample target" })

    local function frame(parent, name, color, position, size)
        local object = Instance.new("Frame")
        object.Name = name
        object.BorderSizePixel = 0
        object.BackgroundColor3 = color
        object.Position = position
        object.Size = size
        object.Parent = parent
        return object
    end

    local white = Color3.fromRGB(238, 242, 249)
    local dark = Color3.fromRGB(17, 20, 28)
    local slate = Color3.fromRGB(85, 99, 122)
    local card = frame(sample.Body, "Card", dark, UDim2.new(), UDim2.new(1, 0, 0, 240))
    card.ClipsDescendants = true

    local function part(name, x, y, width, height)
        return frame(card, name, slate, UDim2.new(0.5, x, 0, y), UDim2.fromOffset(width, height))
    end

    part("Head", -10, 48, 20, 20)
    part("Torso", -17, 70, 34, 43)
    part("LeftArm", -29, 70, 10, 42)
    part("RightArm", 19, 70, 10, 42)
    part("LeftLeg", -17, 115, 15, 43)
    part("RightLeg", 2, 115, 15, 43)

    local box = part("Box", -34, 43, 68, 120)
    box.BackgroundTransparency = 1
    local stroke = Instance.new("UIStroke")
    stroke.Color = white
    stroke.Parent = box

    local health = part("HealthBar", -42, 43, 4, 120)
    health.BackgroundColor3 = Color3.fromRGB(46, 52, 65)
    local fill = frame(health, "Fill", Color3.fromRGB(90, 210, 130),
        UDim2.fromScale(0, 1), UDim2.fromScale(1, 0.75))
    fill.AnchorPoint = Vector2.new(0, 1)

    local function label(name, value, y)
        local object = Instance.new("TextLabel")
        object.Name = name
        object.BackgroundTransparency = 1
        object.Position = UDim2.fromOffset(0, y)
        object.Size = UDim2.new(1, 0, 0, 22)
        object.Font = Enum.Font.Gotham
        object.TextSize = 13
        object.TextColor3 = white
        object.Text = value
        object.Parent = card
        return object
    end

    local nameLabel = label("Name", "Sample", 17)
    local distance = label("Distance", "48 studs", 166)
    local tracer = part("Tracer", 0, 190, 2, 50)
    tracer.BackgroundColor3 = white

    local function overlay(key, title, object, coloredObject, property)
        local toggle = controls:toggle({
            name = title, flag = "preview_" .. key, default = true,
            callback = function(enabled) object.Visible = enabled end,
        })
        toggle:colorpicker({
            flag = "preview_" .. key .. "_color", color = coloredObject[property],
            callback = function(color) coloredObject[property] = color end,
        })
    end

    overlay("box", "Box", box, stroke, "Color")
    overlay("health", "Health bar", health, fill, "BackgroundColor3")
    overlay("name", "Name", nameLabel, nameLabel, "TextColor3")
    overlay("distance", "Distance", distance, distance, "TextColor3")
    overlay("tracer", "Tracer", tracer, tracer, "BackgroundColor3")

    controls:slider({
        name = "Sample health", flag = "preview_hp", min = 0, max = 100, default = 75, suffix = "%",
        callback = function(percent) fill.Size = UDim2.fromScale(1, percent / 100) end,
    })
    controls:slider({
        name = "Sample distance", flag = "preview_studs", min = 0, max = 250, default = 48,
        callback = function(studs) distance.Text = tostring(studs) .. " studs" end,
    })
    return window
end
