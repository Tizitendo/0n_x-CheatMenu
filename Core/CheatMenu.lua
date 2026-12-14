Initialize.add_hotloadable(500, function()
    Util.print("CheatMenu_______________")
    CheatMenu = Window.Create(Save.posX, Save.posY, Save.width, Save.height, nil)
    CheatMenu.tabs = {}
    TabController = Window.Create(0, 0, 1000, 1000, CheatMenu)
    TabController.tabs = {}
    Window_Add_Draw(CheatMenu)

    TabController.switch_tab = function(tabname)
        if TabController.tabs[tabname] == nil then
            log.error("tabname<"..tabname..">doesn't exist")
            Util.gm_trace()
        end
        WindowHeld = nil
        TabController.sections = TabController.tabs[tabname]
        TabController.currentTab = tabname
    end

    Window_Callback_Add(CheatMenu, Window.on_click, function(mouse, windowPos, windowScale)
        local scalePrecision = 20
        local function hold_window(type, corner)
            if WindowHeld ~= nil then return end
            WindowHeld = {}
            WindowHeld.type = type
            WindowHeld.window = CheatMenu
            WindowHeld.corner = corner
            WindowHeld.posX = mouse.x - CheatMenu.posX
            WindowHeld.posY = mouse.y - CheatMenu.posY
        end
        if (Util.bool(gm.point_in_rectangle(mouse.x, mouse.y, windowPos[1] - scalePrecision, windowPos[2] - scalePrecision, windowPos[1] + scalePrecision, windowPos[2] + scalePrecision))) and mouse.held > 0 then
            hold_window("scale", 1)
        end
        if (Util.bool(gm.point_in_rectangle(mouse.x, mouse.y, windowPos[1] + windowScale[1] * 1000 - scalePrecision, windowPos[2] - scalePrecision, windowPos[1] + windowScale[1] * 1000 + scalePrecision, windowPos[2] + scalePrecision))) and mouse.held > 0 then
            hold_window("scale", 2)
        end
        if (Util.bool(gm.point_in_rectangle(mouse.x, mouse.y, windowPos[1] - scalePrecision, windowPos[2] + windowScale[2] * 1000 - scalePrecision, windowPos[1] + scalePrecision, windowPos[2] + windowScale[2] * 1000 + scalePrecision))) and mouse.held > 0 then
            hold_window("scale", 3)
        end
        if (Util.bool(gm.point_in_rectangle(mouse.x, mouse.y, windowPos[1] + windowScale[1] * 1000 - scalePrecision, windowPos[2] + windowScale[2] * 1000 - scalePrecision, windowPos[1] + windowScale[1] * 1000 + scalePrecision, windowPos[2] + windowScale[2] * 1000 + scalePrecision))) and mouse.held > 0 then
            hold_window("scale", 4)
        end
        if mouse.held > 30 and WindowHeld == nil then
            hold_window("drag", 0)
        end
    end)
    Window_Callback_Add(CheatMenu, Window.on_draw, function(posX, posY, scaleX, scaleY)
    -- CheatMenu.on_draw = function(posX, posY, scaleX, scaleY)
        gm.draw_rectangle_color(posX, posY, posX + scaleX * 1000, posY + scaleY * 1000, Color.DKGRAY, Color.DKGRAY, Color.DKGRAY, Color.DKGRAY, false)
    end)

    local CheatsTab = Window.Create(10, -50, 200, 50, CheatMenu)
    Window_Callback_Add(CheatsTab, Window.on_click, function(mouse, windowPos, windowScale)
    -- CheatsTab.on_click = function(mouse, windowPos, windowScale, held)
        if mouse.held == -1 then
            TabController.switch_tab("Cheats")
        end
    end)
    Window_Callback_Add(CheatsTab, Window.on_draw, function(posX, posY, scaleX, scaleY)
    -- CheatsTab.on_draw = function(posX, posY, scaleX, scaleY)
        gm.draw_rectangle_color(posX, posY, posX + scaleX * 1000, posY + scaleY * 1000, Color.DKGRAY, Color.DKGRAY, Color.DKGRAY, Color.DKGRAY, false)
        gm.draw_set_color(Color.WHITE)
        gm.scribble_set_starting_format("fntLarge", Color.WHITE, 0)
        gm.scribble_draw(posX + scaleX * 100, posY + scaleY * 10, "Cheats")
        gm.scribble_reset()
    end)

    local ObjectListTab = Window.Create(220, -50, 200, 50, CheatMenu)
    Window_Callback_Add(ObjectListTab, Window.on_click, function(mouse, windowPos, windowScale)
    -- ObjectListTab.on_click = function(mouse, windowPos, windowScale, held)
        if mouse.held == -1 then
            TabController.switch_tab("ObjectList")
        end
    end)
    Window_Callback_Add(ObjectListTab, Window.on_draw, function(posX, posY, scaleX, scaleY)
    -- ObjectListTab.on_draw = function(posX, posY, scaleX, scaleY)
        gm.draw_rectangle_color(posX, posY, posX + scaleX * 1000, posY + scaleY * 1000, Color.DKGRAY, Color.DKGRAY, Color.DKGRAY, Color.DKGRAY, false)
        gm.draw_set_color(Color.WHITE)
        gm.scribble_set_starting_format("fntLarge", Color.WHITE, 0)
        gm.scribble_draw(posX + scaleX * 100, posY + scaleY * 10, "Objects")
        gm.scribble_reset()
    end)

    local InstanceListTab = Window.Create(430, -50, 200, 50, CheatMenu)
    Window_Callback_Add(InstanceListTab, Window.on_click, function(mouse, windowPos, windowScale)
    -- InstanceListTab.on_click = function(mouse, windowPos, windowScale, held)
        if mouse.held == -1 then
            TabController.switch_tab("InstanceList")
        end
    end)
    Window_Callback_Add(InstanceListTab, Window.on_draw, function(posX, posY, scaleX, scaleY)
    -- InstanceListTab.on_draw = function(posX, posY, scaleX, scaleY)
        gm.draw_rectangle_color(posX, posY, posX + scaleX * 1000, posY + scaleY * 1000, Color.DKGRAY, Color.DKGRAY, Color.DKGRAY, Color.DKGRAY, false)
        gm.draw_set_color(Color.WHITE)
        gm.scribble_set_starting_format("fntLarge", Color.WHITE, 0)
        gm.scribble_draw(posX + scaleX * 100, posY + scaleY * 10, "Instances")
        gm.scribble_reset()
    end)
end)
