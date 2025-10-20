log.info("Successfully loaded " .. _ENV["!guid"] .. ".")
mods["ReturnsAPI-ReturnsAPI"].auto{
    namespace = "CheatMenu"
}
PATH = _ENV["!plugins_mod_folder_path"]


local function init()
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

    require("window.lua")
    require("CheatMenu.lua")
    require("ObjectList.lua")
    require("InstanceList.lua")
    require("ObjectInspector.lua")
    require("Cheats.lua")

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

    Switch_Tab("ObjectList")

    Hotload = true
end

Initialize.add(init)
if Hotload then
    init()
end