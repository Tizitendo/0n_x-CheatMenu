
Initialize.add_hotloadable(function()
    local Cheats = Window.Create(0, 0, 1000, 1000, nil)
    TabController.tabs.Cheats = {}
    table.insert(TabController.tabs.Cheats, Cheats)

    local scrollWindow = Create_ScrollContainer(0, 0, 1000, 1000, Cheats)

    local GodOption = Create_CheckBox(0, 0, 1000, 100, scrollWindow)
    table.insert(scrollWindow.list, GodOption)
    GodOption.color = Color.GRAY
    GodOption.text = "God"
    Window_Callback_Add(GodOption, Window.on_click, function(mouse, windowPos, windowScale)
        if GodOption.state == 1 then
            local player = Player.get_local()
            if Instance.exists(player) then
                player.invincible = 1
            end
        else
            local player = Player.get_local()
            if Instance.exists(player) then
                player.invincible = 0
            end
        end
    end)
    Callback.add(Callback.ON_PLAYER_STEP, function(player)
        if GodOption.state == 1 then player.invincible = 1 end
    end)
    -- local GodOption = Create_Window(0, 0, 1000, 100, scrollWindow)
    -- table.insert(scrollWindow.list, GodOption)
    -- Window_Callback_Add(GodOption, Window.on_draw, function(posX, posY, scaleX, scaleY)
    -- -- GodOption.on_draw = function(posX, posY, scaleX, scaleY)
    --     gm.draw_rectangle_color(posX, posY, posX + scaleX * 1000, posY + scaleY * 1000, Color.GRAY, Color.GRAY, Color.GRAY, Color.GRAY, false)
        
    --     local size = 40
    --     local offsetX = gm.sprite_get_xoffset(gm.constants.sUICheckbox) * scaleY * size
    --     local offsetY = gm.sprite_get_yoffset(gm.constants.sUICheckbox) * scaleY * size
    --     gm.draw_sprite_ext(gm.constants.sUICheckbox, GodOption.state * 9, posX + offsetX + scaleX * 10, posY + offsetY + scaleY * 50, scaleY * size, scaleY * size, 0, Color.WHITE, 1)

    --     gm.draw_set_color(Color.WHITE)
    --     gm.scribble_set_starting_format("fntLarge", Color.WHITE, 0)
    --     gm.scribble_draw(posX + scaleX * 100, posY + scaleY * 10, "God")
    --     gm.scribble_reset()

    --     if GodOption.state == 1 then
    --         local player = Player.get_local()
    --         if Instance.exists(player) then
    --             player.invincible = math.huge
    --         end
    --     end
    -- end)
    -- Window_Callback_Add(GodOption, Window.on_click, function(mouse, windowPos, windowScale)
    -- -- GodOption.on_click = function(mouse, windowPos, windowScale, held)
    --     if mouse.held == -1 then
    --         if GodOption.state == 0 then
    --             GodOption.state = 1
    --         else
    --             GodOption.state = 0
    --             local player = Player.get_local()
    --             if Instance.exists(player) then
    --                 player.invincible = 0
    --             end
    --         end
    --     end
    -- end)

    local gamespeed = Window.Create(0, 110, 1000, 100, scrollWindow)
    table.insert(scrollWindow.list, gamespeed)
    Window_Callback_Add(gamespeed, Window.on_draw, function(posX, posY, scaleX, scaleY)
    -- gamespeed.on_draw = function(posX, posY, scaleX, scaleY)
        gm.draw_rectangle_color(posX, posY, posX + scaleX * 1000, posY + scaleY * 1000, Color.GRAY, Color.GRAY, Color.GRAY, Color.GRAY, false)
        gm.scribble_set_starting_format("fntLarge", Color.WHITE, 0)
        gm.scribble_draw(posX, posY + scaleY * 10, "Game Speed")
        gm.scribble_reset()
    end)

    local speedText = Create_InputTextContainer(300, 100, 680, 800, gamespeed, Color.DKGRAY)
    speedText.text = "60"
    Window_Callback_Add(speedText, Window.on_press_enter, function(text)
        local number = tonumber(text)
        if number == nil then return end
        number = math.max(number, 1)
        gm.game_set_speed(number, 0)
    end)

    local peaceOption = Create_CheckBox(0, 220, 1000, 100, scrollWindow)
    table.insert(scrollWindow.list, peaceOption)
    peaceOption.color = Color.GRAY
    peaceOption.text = "Peace"
    Window_Callback_Add(peaceOption, Window.on_click, function(mouse, windowPos, windowScale)
        if peaceOption.state == 1 then
            local director = gm._mod_game_getDirector()
            if director ~= -4 then
                director.peace = true
            else
                peaceOption.state = 0
            end
        else
            local director = gm._mod_game_getDirector()
            if director ~= -4 then
                director.peace = false
                director:alarm_set(1, 1)
            end
        end
    end)

    Callback.add(Callback.ON_GAME_END, function()
        peaceOption.state = 0
    end)
end)
