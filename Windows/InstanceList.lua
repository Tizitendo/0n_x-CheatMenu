
Initialize.add_hotloadable(function()
    TabController.tabs.InstanceList = {}
    local listContainer = Create_ScrollContainer(0, 55, 1000, 945, nil)
    table.insert(TabController.tabs.InstanceList, listContainer)
    local function UpdateList(searchstring, noreset)
        if not noreset then
            listContainer.scroll = 0
        end
        listContainer.list = {}
        local index = 0
        for _, v in ipairs(gm.CInstance.instances_active) do
            local instance = Instance.wrap(v)
            local object = instance:get_object()
            if searchstring == nil or (string.find(string.lower(object.NAMESPACE.."-"..object.IDENTIFIER), string.lower(searchstring)) ~= nil) then
                local instanceWindow = Window.Create(0, index * 110, 1000, 100, listContainer)
                table.insert(listContainer.list, instanceWindow)
                instanceWindow.instance = instance
                instanceWindow.object = object
                Window_Callback_Add(instanceWindow, Window.on_click, function(mouse, windowPos, windowScale)
                -- instanceWindow.on_click = function(mouse, windowPos, windowScale, held)
                    if mouse.held > 0 then
                        if instanceWindow.state == 0 then
                            instanceWindow.state = 1
                        end
                        if instanceWindow.state == 4 then
                            instanceWindow.state = 2
                        end
                    end
                    if mouse.held == -1 then
                        if instanceWindow.state == 1 then
                            instanceWindow.state = 4
                        end
                        if instanceWindow.state == 2 then
                            instanceWindow.state = 0
                        end
                    end
                    if mouse.held == 0 then
                        instanceWindow.state = 0
                    end
                end)
                Window_Callback_Add(instanceWindow, Window.on_draw, function(posX, posY, scaleX, scaleY)
                -- instanceWindow.on_draw = function(posX, posY, scaleX, scaleY)
                    if LastFocused ~= instanceWindow then
                        instanceWindow.state = 0
                    end
                    if instanceWindow.state ~= 4 then
                        if instanceWindow.hover then
                            gm.draw_rectangle_color(posX, posY, posX + scaleX * 1000, posY + scaleY * 1000, Color.LTGRAY, Color.LTGRAY, Color.LTGRAY, Color.LTGRAY, false)
                        else
                            gm.draw_rectangle_color(posX, posY, posX + scaleX * 1000, posY + scaleY * 1000, Color.GRAY, Color.GRAY, Color.GRAY, Color.GRAY, false)
                        end
                    else
                        gm.draw_rectangle_color(posX, posY, posX + scaleX * 1000, posY + scaleY * 1000, Color.AQUA, Color.AQUA, Color.AQUA, Color.AQUA, false)
                    end
                    
                    if instanceWindow.object.OBJ_SPRITE ~= -1 then
                        local height = gm.sprite_get_height(instanceWindow.object.OBJ_SPRITE)
                        local offsetX = gm.sprite_get_xoffset(instanceWindow.object.OBJ_SPRITE) * scaleY * 900 / height
                        local offsetY = gm.sprite_get_yoffset(instanceWindow.object.OBJ_SPRITE) * scaleY * 900 / height
                        gm.draw_sprite_ext(instanceWindow.object.OBJ_SPRITE, 0, posX + offsetX, posY + offsetY, scaleY * 900 / height, scaleY * 900 / height, 0, Color.WHITE, 1)
                    end

                    gm.draw_set_color(Color.WHITE)
                    gm.scribble_set_starting_format("fntLarge", Color.WHITE, 0)
                    gm.scribble_draw(posX + scaleX * 100, posY + scaleY * 10, instanceWindow.object.NAMESPACE.."-"..instanceWindow.object.IDENTIFIER)
                    gm.scribble_reset()
                end)
                index = index + 1
            end
        end
    end
    UpdateList()

    local searchbar = Create_InputTextContainer(0, 0, 1000, 50, nil, Color.GRAY)
    table.insert(TabController.tabs.InstanceList, searchbar)
    Window_Callback_Add(searchbar, Window.on_text_change, UpdateList)
    -- searchbar.on_text_change = UpdateList

    local updater = Window.Create(0, 0, 0, 0, nil)
    table.insert(TabController.tabs.InstanceList, updater)
    Window_Callback_Add(updater, Window.on_draw, function()
    -- updater.on_draw = function()
        if updater.frame % 60 == 0 then
            UpdateList(searchbar.text, true)
        end
    end)
end)
