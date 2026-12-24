local players = game:GetService("Players")
local env = getgenv()
if env.Priv9PlayerOverlay then env.Priv9PlayerOverlay.unload() end
if env.AtlantaPlayerOverlay then env.AtlantaPlayerOverlay.unload() end

local url = "https://raw.githubusercontent.com/eduardonash/esp-lib.lua/f62279f050537656ff8f5fa29229f11f980f32e5/source.lua"
local esp = loadstring(game:HttpGet(url))({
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
