Initialize.add_hotloadable(Callback.Priority.BEFORE, function()
    local draw_windows = {}
    WindowHeld = nil
    WindowFocused = nil
    LastFocused = nil
    local id = 0
    GameClick = nil

    Window = {
        on_click = 1,
        on_draw = 2,
        post_draw = 3,
        on_text_change = 4,
        on_press_enter = 5
    }

    function Window_Callback_Add(window, callback, func)
        table.insert(window.callbacks[callback], func)
    end

    function Window_Callback_execute(window, callback, ...)
        for _, func in ipairs(window.callbacks[callback]) do
            func(...)
        end
    end

    function Window_Add_Draw(window)
        table.insert(draw_windows, window)
    end

    Window.Create = function(x, y, width, height, parent)
    -- function Create_Window()
        local window  = {}
        window.callbacks = {{}, {}, {}, {}, {}}
        window.posX = x
        window.posY = y
        window.width = width
        window.height = height
        window.sections = {}
        -- window.focused = false
        window.visible = true
        window.parent = parent
        window.frame = 0
        window.state = 0
        window.hover = false
        window.id = id
        id = id + 1
        if parent ~= nil then
            table.insert(parent.sections, window)
        end
        
        return window
    end

    local mouse = {}
    mouse.button = 0
    mouse.held = 0

    local lastheld = false
    -- local doPause = false
    Hook.add_post("gml_Object_oInit_Draw_64", function(self)
        
        local input = Global.__input_players[1].__verb_state_dict[Keybind.verb]
        if Util.bool(input.held) and not lastheld then
            Save.open = not Save.open
            Toml:write(Save)
        end
        lastheld = Util.bool(input.held)
        if not Save.open then
            return
        end
        
        mouse.x = (gm.input_mouse_x() - gm.camera_get_view_x(gm._mod_camera_get_instance())) * Global.current_zoom_scale / Global.___ui_mode_zoom_scale
        mouse.y = (gm.input_mouse_y() - gm.camera_get_view_y(gm._mod_camera_get_instance())) * Global.current_zoom_scale / Global.___ui_mode_zoom_scale

        if Util.bool(gm.mouse_check_button(1)) or Util.bool(gm.mouse_check_button(2)) then
            if Util.bool(gm.mouse_check_button(1)) then
                mouse.button = 1
            end
            if Util.bool(gm.mouse_check_button(2)) then
                mouse.button = 2
            end
            mouse.held = mouse.held + 1
        else
            if mouse.held > 0 then
                mouse.held = -1
            else
                mouse.held = 0
            end
            WindowHeld = nil
        end

        local clicked = false
        function Draw_Window(window, offsetX, offsetY, scaleX, scaleY)
            window.hover = false
            local windowPosX = window.posX * scaleX + offsetX
            local windowPosY = window.posY * scaleY + offsetY
            local windowWidth = window.width * scaleX
            local windowHeight = window.height * scaleY

            window.frame = window.frame + 1
            if Util.bool(gm.point_in_rectangle(mouse.x, mouse.y, windowPosX, windowPosY, windowPosX + windowWidth, windowPosY + windowHeight)) then
                if mouse.held ~= 0 then
                    WindowFocused = window
                    LastFocused = window
                    if #window.callbacks[Window.on_click] > 0 then
                        clicked = true
                        Window_Callback_execute(window, Window.on_click, mouse, {windowPosX, windowPosY}, {windowWidth / 1000, windowHeight / 1000}, mouse.held)
                    end
                end
                window.hover = true
            end

            Window_Callback_execute(window, Window.on_draw, windowPosX * Global.___ui_mode_zoom_scale, windowPosY * Global.___ui_mode_zoom_scale, windowWidth / 1000 * Global.___ui_mode_zoom_scale, windowHeight / 1000 * Global.___ui_mode_zoom_scale)
            for _, section in ipairs(window.sections) do
                if section.visible then
                    Draw_Window(section, windowPosX, windowPosY, windowWidth / 1000, windowHeight / 1000)
                end
            end
            if window.post_draw ~= nil then
                window.post_draw(windowPosX * Global.___ui_mode_zoom_scale, windowPosY * Global.___ui_mode_zoom_scale, windowWidth / 1000 * Global.___ui_mode_zoom_scale, windowHeight / 1000 * Global.___ui_mode_zoom_scale)
            end
        end

        for _, window in ipairs(draw_windows) do
            if window.visible then
                Draw_Window(window, 0, 0, 1, 1)
            end
        end
        
        if mouse.held ~= 0 then
            if clicked == false then
                WindowFocused = nil
                if GameClick ~= nil then
                    GameClick(mouse.held)
                end
            end
        end

        if WindowHeld then
            local minWidth = 200
            local minHeight = 200
            if WindowHeld.type == "drag" then
                WindowHeld.window.posX = mouse.x - WindowHeld.posX
                WindowHeld.window.posY = mouse.y - WindowHeld.posY
            end
            if WindowHeld.type == "scale" then
                if WindowHeld.corner == 1 then
                    WindowHeld.window.width = WindowHeld.window.width + WindowHeld.window.posX - mouse.x + WindowHeld.posX
                    WindowHeld.window.height = WindowHeld.window.height + WindowHeld.window.posY - mouse.y + WindowHeld.posY
                    WindowHeld.window.posX = mouse.x - WindowHeld.posX
                    WindowHeld.window.posY = mouse.y - WindowHeld.posY
                    if WindowHeld.window.width < minWidth then
                        WindowHeld.window.posX = WindowHeld.window.posX + WindowHeld.window.width - minWidth
                        WindowHeld.window.width = minWidth
                    end
                    if WindowHeld.window.height < minHeight then
                        WindowHeld.window.posY = WindowHeld.window.posY + WindowHeld.window.height - minHeight
                        WindowHeld.window.height = minHeight
                    end
                end
                if WindowHeld.corner == 2 then
                    WindowHeld.posX = WindowHeld.posX - WindowHeld.window.width
                    WindowHeld.window.width = mouse.x - WindowHeld.window.posX - WindowHeld.posX
                    WindowHeld.posX = WindowHeld.posX + WindowHeld.window.width
                    WindowHeld.window.height = WindowHeld.window.height + WindowHeld.window.posY - mouse.y + WindowHeld.posY
                    WindowHeld.window.posY = mouse.y - WindowHeld.posY

                    if WindowHeld.window.width < minWidth then
                        WindowHeld.window.width = minWidth
                    end
                    if WindowHeld.window.height < minHeight then
                        WindowHeld.window.posY = WindowHeld.window.posY + WindowHeld.window.height - minHeight
                        WindowHeld.window.height = minHeight
                    end
                end
                if WindowHeld.corner == 3 then
                    WindowHeld.posY = WindowHeld.posY - WindowHeld.window.height
                    WindowHeld.window.width = WindowHeld.window.width + WindowHeld.window.posX - mouse.x + WindowHeld.posX
                    WindowHeld.window.height = mouse.y - WindowHeld.window.posY - WindowHeld.posY
                    WindowHeld.window.posX = mouse.x - WindowHeld.posX
                    WindowHeld.posY = WindowHeld.posY + WindowHeld.window.height
                    
                    if WindowHeld.window.width < minWidth then
                        WindowHeld.window.posX = WindowHeld.window.posX + WindowHeld.window.width - minWidth
                        WindowHeld.window.width = minWidth
                    end
                    if WindowHeld.window.height < minHeight then
                        WindowHeld.window.height = minHeight
                    end
                end
                if WindowHeld.corner == 4 then
                    WindowHeld.posY = WindowHeld.posY - WindowHeld.window.height
                    WindowHeld.posX = WindowHeld.posX - WindowHeld.window.width
                    WindowHeld.window.width = mouse.x - WindowHeld.window.posX - WindowHeld.posX
                    WindowHeld.window.height = mouse.y - WindowHeld.window.posY - WindowHeld.posY
                    WindowHeld.posY = WindowHeld.posY + WindowHeld.window.height
                    WindowHeld.posX = WindowHeld.posX + WindowHeld.window.width

                    if WindowHeld.window.width < minWidth then
                        WindowHeld.window.width = minWidth
                    end
                    if WindowHeld.window.height < minHeight then
                        WindowHeld.window.height = minHeight
                    end
                end
            end

            Save.posX = WindowHeld.window.posX
            Save.posY = WindowHeld.window.posY
            Save.Width = WindowHeld.window.width
            Save.height = WindowHeld.window.height
            Toml:write(Save)
        end

        Global.keyboard_string = ""
        gm.draw_sprite(gm.constants.sCursor, mouse.held ~= 0, mouse.x * Global.___ui_mode_zoom_scale, mouse.y * Global.___ui_mode_zoom_scale);
    end)

    function Create_ScrollContainer(x, y, width, height, parent)
        local window = Window.Create(x, y, width, height, parent)
        window.scroll = 0
        window.list = {}
        window.surface = -1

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
        window.surface = draw_surface(window.surface)

        Window_Callback_Add(window, Window.on_draw, function(posX, posY, scaleX, scaleY)
            if #window.list == 0 then return end
            if window.hover then
                if Util.bool(gm.mouse_wheel_down()) then
                    window.scroll = window.scroll + 1
                end
                if Util.bool(gm.mouse_wheel_up()) then
                    window.scroll = window.scroll - 1
                end
                window.scroll = Math.clamp(window.scroll, 0, (window.list[#window.list].posY) / 50 * Global.___ui_mode_zoom_scale - 1)
            end
            window.sections = window.list

            local startIndex = 1
            local endIndex = #window.sections
            for i = 1, #window.sections do
                if window.sections[i].posY >= window.scroll * 50 / Global.___ui_mode_zoom_scale then
                    startIndex = i
                    break
                end
            end
            for i = 1, #window.sections do
                if window.sections[i].posY >= (window.scroll * 50 + scaleY * 1000) / Global.___ui_mode_zoom_scale then
                    endIndex = i - 1
                    break
                end
            end

            if gm.surface_exists(window.surface) == 0 then
                window.surface = gm.surface_create(gm.camera_get_view_width(gm.camera_get_active()), gm.camera_get_view_height(gm.camera_get_active()))
            end
            gm.surface_set_target(window.surface)
            if startIndex ~= 1 then
                Draw_Window(window.sections[startIndex - 1], posX / Global.___ui_mode_zoom_scale, (posY + -window.scroll * 50) / Global.___ui_mode_zoom_scale, scaleX / Global.___ui_mode_zoom_scale, 1)
            end
            for i = startIndex, endIndex do
                Draw_Window(window.sections[i], posX / Global.___ui_mode_zoom_scale, (posY + -window.scroll * 50) / Global.___ui_mode_zoom_scale, scaleX / Global.___ui_mode_zoom_scale, 1)
            end
            gm.gpu_set_blendmode(3)
            gm.draw_rectangle_color(posX, 9, posX + 1000 * scaleX, posY, Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE, false)
            gm.draw_rectangle_color(posX, posY + scaleY * 1000, posX + 1000 * scaleX, gm.camera_get_view_height(gm.camera_get_active()), Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE, false)
            gm.gpu_set_blendmode(0)
            gm.surface_reset_target()

            draw_surface(window.surface)
            window.sections = {}
        end)
        return window
    end

    function Create_TextContainer(x, y, width, height, parent, color)
        local window = Window.Create(x, y, width, height, parent)
        window.color = color
        window.text = ""
        window.scribbleWidth = nil

        Window_Callback_Add(window, Window.on_draw, function(posX, posY, scaleX, scaleY)
            if window.color ~= nil then
                gm.draw_rectangle_color(posX, posY, posX + scaleX * 1000, posY + scaleY * 1000, window.color, window.color, window.color, window.color, false)
            end

            gm.scribble_reset()
            gm.scribble_set_starting_format("fntLarge", Color.WHITE, 0)
            if window.scribbleWidth == nil then
                gm.scribble_set_transform(
                math.min(scaleY * 40, scaleX / gm.scribble_get_width(window.text) * 450), 
                math.min(scaleY * 40, scaleX / gm.scribble_get_width(window.text) * 450), 0)
            else
                gm.scribble_set_transform(
                math.min(scaleY * 40, scaleX / window.scribbleWidth * 10), 
                math.min(scaleY * 40, scaleX / window.scribbleWidth * 10), 0)
            end
            
            gm.scribble_draw(posX + 10 * scaleX, posY, window.text)
            gm.scribble_reset()
        end)
        return window
    end

    function Create_InputTextContainer(x, y, width, height, parent, color)
        local window = Window.Create(x, y, width, height, parent)
        window.text = ""
        window.cursorPos = 0
        window.color = color

        local backspaceTimer = 15
        Window_Callback_Add(window, Window.on_draw, function(posX, posY, scaleX, scaleY)
            gm.draw_rectangle_color(posX, posY, posX + scaleX * 1000, posY + scaleY * 1000, window.color, window.color, window.color, window.color, false)

            gm.scribble_set_starting_format("fntLarge", Color.WHITE, 0)
            if WindowFocused == window then
                if Global.keyboard_string ~= "" then
                    window.text = window.text..Global.keyboard_string
                    window.cursorPos = window.cursorPos + 1
                    Global.keyboard_string = ""
                    
                    Window_Callback_execute(window, Window.on_text_change, window.text)
                end

                if Util.bool(gm.keyboard_check_pressed(8)) then
                    window.text = string.sub(window.text, 1, string.len(window.text) - 1)
                    window.cursorPos = math.max(window.cursorPos - 1, 0)
                    Window_Callback_execute(window, Window.on_text_change, window.text)
                end
                if Util.bool(gm.keyboard_check(8)) then -- Backspace
                    backspaceTimer = backspaceTimer - 1
                    if backspaceTimer <= 0 then
                        window.text = string.sub(window.text, 1, string.len(window.text) - 1)
                        window.cursorPos = math.max(window.cursorPos - 1, 0)
                        Window_Callback_execute(window, Window.on_text_change, window.text)
                        backspaceTimer = 5
                    end
                else
                    backspaceTimer = 15
                end

                if Util.bool(gm.keyboard_check_pressed(13)) then --Enter
                    Window_Callback_execute(window, Window.on_press_enter, window.text)
                end

                if window.frame % 60 >= 30 then
                    local drawCursorPos = gm.scribble_get_width(window.text) * 40
                    gm.draw_line_colour(posX + 10 * scaleX + drawCursorPos * scaleY, posY, posX + 10 * scaleX + drawCursorPos * scaleY, posY + scaleY * 1000, Color.WHITE, Color.WHITE);
                end
            end

            gm.scribble_set_transform(scaleY * 40, scaleY * 40, 0)
            gm.scribble_draw(posX + 10 * scaleX, posY, window.text)
            gm.scribble_reset()
        end)
        return window
    end

    function Create_CheckBox(x, y, width, height, parent)
        local window = Window.Create(x, y, width, height, parent)
        local textWindow = Create_TextContainer(150, 0, 850, 1000, window)
        window.text = nil

        Window_Callback_Add(window, Window.on_click, function(mouse, windowPos, windowScale)
            if mouse.held == -1 then
                if window.state == 0 then
                    window.state = 1
                else
                    window.state = 0
                end
            end
        end)

        Window_Callback_Add(window, Window.on_draw, function(posX, posY, scaleX, scaleY)
            textWindow.text = window.text
            if window.color ~= nil then
                gm.draw_rectangle_color(posX, posY, posX + scaleX * 1000, posY + scaleY * 1000, Color.GRAY, Color.GRAY, Color.GRAY, Color.GRAY, false)
            end

            local size = 40
            local offsetX = gm.sprite_get_xoffset(gm.constants.sUICheckbox) * scaleY * size
            local offsetY = gm.sprite_get_yoffset(gm.constants.sUICheckbox) * scaleY * size
            gm.draw_sprite_ext(gm.constants.sUICheckbox, window.state * 9, posX + offsetX + scaleX * 10, posY + offsetY + scaleY * 50, scaleY * size, scaleY * size, 0, Color.WHITE, 1)
        end)
        return window
    end
end)
