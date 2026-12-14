Keybind = nil
FreezeTime = nil

Initialize.add_hotloadable(Callback.Priority.BEFORE, function()
    Toml = TOML.new()
    Save = Toml:read()
    if Save == nil then
        Save = {}
        Save.posX = 100
        Save.posY = 100
        Save.width = 600
        Save.height = 600
        Save.open = true
        Toml:write(Save)
    end

    local options = ModOptions.new()
    local reset = options:add_button("reset")
    Keybind = options:add_keybind("openMenu", 49)
    FreezeTime = options:add_checkbox("freezeTime")

    reset:add_callback(function()
        CheatMenu.posX = 100
        CheatMenu.posY = 100
        CheatMenu.width = 600
        CheatMenu.height = 600
        Save.posX = 100
        Save.posY = 100
        Save.width = 600
        Save.height = 600
        Save.open = true
        Toml:write(Save)
    end)
end)
