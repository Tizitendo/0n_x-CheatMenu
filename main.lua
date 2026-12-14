mods["ReturnsAPI-ReturnsAPI"].auto{
    namespace = "CheatMenu"
}
PATH = _ENV["!plugins_mod_folder_path"]
TabController = nil
Window = nil

function Set_Surface(surface)
    if gm.surface_exists(surface) == 0 then
        surface = gm.surface_create(gm.camera_get_view_width(gm.camera_get_active()), gm.camera_get_view_height(gm.camera_get_active()))
    end
    gm.surface_set_target(surface)
    return surface
end

for _, folder in ipairs({
    "Core",
    "Windows"
}) do
    local names = path.get_files(path.combine(PATH, folder))
    for _, name in ipairs(names) do 
        require(name) 
    end
end