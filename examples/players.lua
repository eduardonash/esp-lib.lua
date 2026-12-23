local esplib = loadstring(game:HttpGet('https://raw.githubusercontent.com/eduardonash/esp-lib.lua/refs/heads/fix/overlay-alignment/source.lua'))({ isolated = true, excludeAccessories = true, showSettings = true })

for _, plr in ipairs(game.Players:GetPlayers()) do
    if plr ~= game.Players.LocalPlayer then
        if plr.Character then
            esplib.add_box(plr.Character)
            esplib.add_healthbar(plr.Character)
            esplib.add_name(plr.Character)
            esplib.add_distance(plr.Character)
            esplib.add_tracer(plr.Character)
        end

        plr.CharacterAdded:Connect(function(character)
            esplib.add_box(character)
            esplib.add_healthbar(character)
            esplib.add_name(character)
            esplib.add_distance(character)
            esplib.add_tracer(character)
        end)
    end
end

game.Players.PlayerAdded:Connect(function(plr)
    if plr ~= game.Players.LocalPlayer then
        plr.CharacterAdded:Connect(function(character)
            esplib.add_box(character)
            esplib.add_healthbar(character)
            esplib.add_name(character)
            esplib.add_distance(character)
            esplib.add_tracer(character)
        end)
    end
end)
