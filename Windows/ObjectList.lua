Initialize.add_hotloadable(function()
    TabController.tabs.ObjectList = {}
    local ObjectList = Window.Create(0, 0, 1000, 1000)
    table.insert(TabController.tabs.ObjectList, ObjectList)

    local listContainer = Create_ScrollContainer(0, 55, 1000, 945, ObjectList)
    local surface = gm.surface_create(gm.camera_get_view_width(gm.camera_get_active()), gm.camera_get_view_height(gm.camera_get_active()))

    local function draw_surface(surface)
        if gm.surface_exists(surface) == 0 then
            surface = gm.surface_create(gm.camera_get_view_width(gm.camera_get_active()), gm.camera_get_view_height(gm.camera_get_active()))
        end
        gm.draw_surface(surface, 0, 0)
        gm.surface_set_target(surface)
        gm.draw_clear_alpha(0, 0)
        gm.surface_reset_target()
        return surface
    end
    surface = draw_surface(surface)

    local function UpdateList(searchstring)
        listContainer.scroll = 0
        listContainer.list = {}
        local index = 0
        -- for i = 0, #Global.object_depths - 1 do
        for i = 0, Object.CUSTOM_START + Global.custom_object_number do
            local object = Object.wrap(i)
            if object ~= nil and (searchstring == nil or (string.find(string.lower(object.NAMESPACE.."-"..object.IDENTIFIER), string.lower(searchstring)) ~= nil)) then
                local objectWindow = Window.Create(0, index * 110, 1000, 100, listContainer)
                table.insert(listContainer.list, objectWindow)
                objectWindow.object = object
                Window_Callback_Add(objectWindow, Window.on_click, function(mouse, windowPos, windowScale, held)
                -- objectWindow.on_click = function(mouse, windowPos, windowScale, held)
                    if mouse.held > 0 then
                        if objectWindow.state == 0 then
                            objectWindow.state = 1
                        end
                        if objectWindow.state == 4 then
                            objectWindow.state = 2
                        end
                    end
                    if mouse.held == 0 then
                        objectWindow.state = 0
                    end
                    if mouse.button == 1 then
                        if mouse.held == -1 then
                            if objectWindow.state == 1 then
                                objectWindow.state = 4
                            end
                            if objectWindow.state == 2 then
                                objectWindow.state = 0
                            end
                        end
                    end
                    if mouse.button == 2 then
                        if mouse.held == -1 then
                            TabController.tabs.ObjectInspector[1].object = objectWindow.object
                            TabController.switch_tab("ObjectInspector")
                        end
                    end
                end)
                Window_Callback_Add(objectWindow, Window.on_draw, function(posX, posY, scaleX, scaleY)
                -- objectWindow.on_draw = function(posX, posY, scaleX, scaleY)
                    if LastFocused ~= objectWindow then
                        objectWindow.state = 0
                    end
                    if objectWindow.state ~= 4 then
                        if objectWindow.hover then
                            gm.draw_rectangle_color(posX, posY, posX + scaleX * 1000, posY + scaleY * 1000, Color.LTGRAY, Color.LTGRAY, Color.LTGRAY, Color.LTGRAY, false)
                        else
                            gm.draw_rectangle_color(posX, posY, posX + scaleX * 1000, posY + scaleY * 1000, Color.GRAY, Color.GRAY, Color.GRAY, Color.GRAY, false)
                        end
                    else
                        gm.draw_rectangle_color(posX, posY, posX + scaleX * 1000, posY + scaleY * 1000, Color.AQUA, Color.AQUA, Color.AQUA, Color.AQUA, false)
                    end
                    gm.draw_rectangle_color(posX + 5, posY + 5, posX + scaleX * 400, posY + scaleY * 1000 - 5, Color(0x303030), Color(0x303030), Color(0x303030), Color(0x303030), false)
                    
                    if objectWindow.object.OBJ_SPRITE ~= -1 then
                        Set_Surface(surface)
                        local height = gm.sprite_get_height(objectWindow.object.OBJ_SPRITE)
                        local offsetX = gm.sprite_get_xoffset(objectWindow.object.OBJ_SPRITE) * scaleY * 900 / height
                        local offsetY = gm.sprite_get_yoffset(objectWindow.object.OBJ_SPRITE) * scaleY * 900 / height
                        gm.draw_sprite_ext(objectWindow.object.OBJ_SPRITE, 0, posX + offsetX + 10, posY + offsetY + 5, scaleY * 800 / height, scaleY * 800 / height, 0, Color.WHITE, 1)
                        gm.gpu_set_blendmode(3)
                        gm.draw_rectangle_color(posX + scaleX * 400, 0, gm.camera_get_view_width(gm.camera_get_active()), gm.camera_get_view_height(gm.camera_get_active()), Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE, false)
                        gm.gpu_set_blendmode(0)
                        gm.surface_reset_target()
                        
                        surface = draw_surface(surface)
                    end

                    gm.draw_set_color(Color.WHITE)
                    gm.scribble_set_starting_format("fntLarge", Color.WHITE, 0)
                    gm.scribble_draw(posX + scaleX * 400 + 10, posY + scaleY * 10, objectWindow.object.NAMESPACE.."-"..objectWindow.object.IDENTIFIER)
                    gm.scribble_reset()
                end)
                index = index + 1
            end
        end
    end
    UpdateList()

    local searchbar = Create_InputTextContainer(0, 0, 1000, 50, ObjectList, Color.GRAY)
    Window_Callback_Add(searchbar, Window.on_text_change, UpdateList)
    -- searchbar.on_text_change = UpdateList

    GameClick = function(held)
        if LastFocused ~= nil and LastFocused.object ~= nil and LastFocused.state == 4 then
            if held == -1 and not Util.bool(Instance.find(gm.constants.oPauseMenu).visible) and Util.bool(gm._mod_game_ingame()) then
                local object = LastFocused.object:create(gm.input_mouse_x(), gm.input_mouse_y())
                object.parent = Player.get_local()
            end
        end
    end

    TabController.switch_tab("ObjectList")
end)

