Initialize.add_hotloadable(function()
    TabController.tabs.ObjectInspector = {}
    local ObjectInspector = Window.Create(0, 0, 1000, 1000, nil)
    table.insert(TabController.tabs.ObjectInspector, ObjectInspector)

    ObjectInspector.object = nil

    local header = Window.Create(0, 0, 1000, 300, ObjectInspector)

    local surface = gm.surface_create(gm.camera_get_view_width(gm.camera_get_active()), gm.camera_get_view_height(gm.camera_get_active()))
    local function draw_surface(surface)
        gm.draw_surface(surface, 0, 0)
        gm.surface_set_target(surface)
        gm.draw_clear_alpha(0, 0)
        gm.surface_reset_target()
        return surface
    end

    local Infos = Create_ScrollContainer(500, 0, 500, 1000, header)

    local namespaceText = Create_TextContainer(0, 10, 1000, 30, Infos)
    namespaceText.scribbleWidth = 3
    table.insert(Infos.list, namespaceText)

    local identifierText = Create_TextContainer(0, 40, 1000, 30, Infos)
    identifierText.scribbleWidth = 3
    table.insert(Infos.list, identifierText)

    Window_Callback_Add(header, Window.on_draw, function(posX, posY, scaleX, scaleY)
    -- header.on_draw = function(posX, posY, scaleX, scaleY)
        gm.draw_rectangle_color(posX, posY, posX + scaleX * 1000, posY + scaleY * 1000, Color.GRAY, Color.GRAY, Color.GRAY, Color.GRAY, false)
        if ObjectInspector.object == nil then
            return
        end
        
        gm.draw_rectangle_color(posX + 5, posY + 5, posX + scaleX * 500, posY + scaleY * 1000 - 5, Color(0x303030), Color(0x303030), Color(0x303030), Color(0x303030), false)
        if ObjectInspector.object.OBJ_SPRITE ~= -1 then
            gm.surface_set_target(surface)
            local height = gm.sprite_get_height(ObjectInspector.object.OBJ_SPRITE)
            local offsetX = gm.sprite_get_xoffset(ObjectInspector.object.OBJ_SPRITE) * scaleY * 900 / height
            local offsetY = gm.sprite_get_yoffset(ObjectInspector.object.OBJ_SPRITE) * scaleY * 900 / height
            gm.draw_sprite_ext(ObjectInspector.object.OBJ_SPRITE, 0, posX + offsetX + 10, posY + offsetY + 5, scaleY * 800 / height, scaleY * 800 / height, 0, Color.WHITE, 1)
            gm.gpu_set_blendmode(3)
            gm.draw_rectangle_color(posX + scaleX * 500, 0, gm.camera_get_view_width(gm.camera_get_active()), gm.camera_get_view_height(gm.camera_get_active()), Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE, false)
            gm.gpu_set_blendmode(0)
            gm.surface_reset_target()
            surface = draw_surface(surface)
        end

        namespaceText.text = "Namespace: "..ObjectInspector.object.NAMESPACE
        identifierText.text = "Identifier: "..ObjectInspector.object.IDENTIFIER

        -- gm.scribble_set_starting_format("fntLarge", Color.WHITE, 0)
        -- gm.scribble_draw(posX + scaleX * 500 + 10, posY + 5, "Namespace: "..ObjectInspector.object.NAMESPACE)
        -- gm.scribble_draw(posX + scaleX * 500 + 10, posY + 30, "Identifier: "..ObjectInspector.object.IDENTIFIER)
        -- gm.scribble_reset()
    end)

    local InstanceField = Window.Create(5, 310, 995, 100, ObjectInspector)

    local Instances = Create_TextContainer(0, 150, 1000, 700, InstanceField)
    local InstanceButton = Window.Create(500, 0, 500, 1000, InstanceField)
    local InstanceButtonText = Create_TextContainer(0, 150, 500, 700, InstanceButton)
    InstanceButtonText.text = "Inspect"
    InstanceButtonText.color = Color.LIME
    InstanceButtonText.scribbleWidth = 1
    Window_Callback_Add(InstanceButtonText, Window.on_click, function(mouse, windowPos, windowScale)
    -- InstanceButtonText.on_click = function(mouse, windowPos, windowScale)
        if mouse.held == -1 then
            TabController.tabs.InstanceList[2].text = ObjectInspector.object.IDENTIFIER
            TabController.switch_tab("InstanceList")
        end
    end)

    local DestroyButton = Create_TextContainer(750, 150, 250, 700, InstanceField)
    DestroyButton.text = "Destroy Instances"
    DestroyButton.scribbleWidth = 2.2
    DestroyButton.color = Color.RED
    Window_Callback_Add(DestroyButton, Window.on_click, function(mouse, windowPos, windowScale)
    -- DestroyButton.on_click = function(mouse, windowPos, windowScale)
        if mouse.held == -1 then
            for _, inst in ipairs(Instance.find_all(ObjectInspector.object)) do
                inst:destroy()
            end
        end
    end)

    Window_Callback_Add(InstanceField, Window.on_draw, function(posX, posY, scaleX, scaleY)
    -- InstanceField.on_draw = function(posX, posY, scaleX, scaleY)
        gm.draw_rectangle_color(posX, posY, posX + scaleX * 1000, posY + scaleY * 1000, Color.GRAY, Color.GRAY, Color.GRAY, Color.GRAY, false)
        Instances.text = "Instances: "..Instance.count(ObjectInspector.object)
    end)
end)

