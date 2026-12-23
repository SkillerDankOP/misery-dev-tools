local Inspect = require("inspect")
local Teleport = require("teleport")

local T = Hub.translate({ ru = {
    ["Dev Tools"] = "Инструменты разработчика",
    ["For mod makers: inspect what you look at and the widgets on screen, run Lua on the game thread, teleport safely, read the mod log and reload local mods."] = "Для авторов модов: осмотр того, на что вы смотрите, и виджетов на экране, Lua на игровом потоке, безопасная телепортация, журнал модов и перезагрузка локальных модов.",
    ["Inspector"] = "Инспектор",
    ["Inspector panel"] = "Панель инспектора",
    ["Always"] = "Всегда",
    ["On screen"] = "На экране",
    ["With the inventory"] = "С инвентарём",
    ["Off"] = "Выкл",
    ["Show or hide the panel"] = "Показать или скрыть панель",
    ["Panel shows"] = "Панель показывает",
    ["What I look at"] = "То, на что я смотрю",
    ["Widgets on screen"] = "Виджеты на экране",
    ["Mod log"] = "Журнал модов",
    ["Console output"] = "Вывод консоли",
    ["Text styles"] = "Стили текста",
    ["No frame"] = "Без рамки",
    ["Next panel view"] = "Следующий вид панели",
    ["Next widget"] = "Следующий виджет",
    ["Write the details to a file"] = "Записать подробности в файл",
    ["Write"] = "Записать",
    ["Every property of what the panel shows goes to MiseryMods.MiseryDevTools.result.txt in the saved games folder."] = "Все свойства того, что показывает панель, попадают в MiseryMods.MiseryDevTools.result.txt в папке сохранений.",
    ["Console"] = "Консоль",
    ["Lua console"] = "Консоль Lua",
    ["Open"] = "Открыть",
    ["Run console.lua"] = "Запустить console.lua",
    ["Run"] = "Запустить",
    ["Runs MiseryMods.MiseryDevTools.console.lua from the saved games folder, so you can write longer code in an editor."] = "Запускает MiseryMods.MiseryDevTools.console.lua из папки сохранений, чтобы писать длинный код в редакторе.",
    ["Teleport"] = "Телепортация",
    ["Teleport where I look"] = "Телепорт туда, куда я смотрю",
    ["Teleport back"] = "Телепорт обратно",
    ["Teleports check the ground and keep away from anomalies and radiation."] = "Телепорт проверяет землю и держится подальше от аномалий и радиации.",
    ["Log and reload"] = "Журнал и перезагрузка",
    ["UE4SS log"] = "Журнал UE4SS",
    ["Reload local mods"] = "Перезагрузить локальные моды",
    ["Reload local mods now"] = "Перезагрузить локальные моды сейчас",
    ["Reload"] = "Перезагрузить",
    ["Close"] = "Закрыть",
    ["Runs on the game thread. Use say(...) to print; the last value is shown."] = "Выполняется на игровом потоке. say(...) печатает; последнее значение показывается.",
    ["Looking at %s (%s)"] = "Смотрю на %s (%s)",
    ["Nothing within 50 m"] = "Ничего в пределах 50 м",
    ["No player"] = "Нет игрока",
    ["Widgets on screen: %d"] = "Виджетов на экране: %d",
    ["Console: nothing run yet"] = "Консоль: ещё ничего не запускалось",
    ["Teleported"] = "Телепортация выполнена",
    ["Teleport refused: %s"] = "Телепортация отменена: %s",
    ["Reloaded %d of %d local mods"] = "Перезагружено локальных модов: %d из %d",
} })

local settings = Hub.settings({
    title = "Dev Tools",
    translate = T,
    description = "For mod makers: inspect what you look at and the widgets on screen, run Lua on the game thread, teleport safely, read the mod log and reload local mods.",
    { key = "panel", label = "Inspector panel", type = "choice", default = "off", group = "Inspector",
      choices = { { value = "always", label = "Always" }, { value = "hud", label = "On screen" }, { value = "inventory", label = "With the inventory" }, { value = "off", label = "Off" } } },
    { key = "panelKey", label = "Show or hide the panel", type = "keybind", default = "Ctrl+F7", group = "Inspector" },
    { key = "view", label = "Panel shows", type = "choice", default = "look", group = "Inspector",
      choices = { { value = "look", label = "What I look at" }, { value = "widgets", label = "Widgets on screen" }, { value = "log", label = "Mod log" }, { value = "console", label = "Console output" }, { value = "styles", label = "Text styles" } } },
    { key = "viewKey", label = "Next panel view", type = "keybind", default = "", group = "Inspector" },
    { key = "widgetKey", label = "Next widget", type = "keybind", default = "", group = "Inspector" },
    { key = "dump", label = "Write the details to a file", type = "button", text = "Write", group = "Inspector",
      description = "Every property of what the panel shows goes to MiseryMods.MiseryDevTools.result.txt in the saved games folder." },
    { key = "consoleKey", label = "Lua console", type = "keybind", default = "Ctrl+F8", group = "Console" },
    { key = "consoleOpen", label = "Lua console", type = "button", text = "Open", group = "Console" },
    { key = "runFile", label = "Run console.lua", type = "button", text = "Run", group = "Console",
      description = "Runs MiseryMods.MiseryDevTools.console.lua from the saved games folder, so you can write longer code in an editor." },
    { key = "lookKey", label = "Teleport where I look", type = "keybind", default = "", group = "Teleport",
      description = "Teleports check the ground and keep away from anomalies and radiation." },
    { key = "backKey", label = "Teleport back", type = "keybind", default = "", group = "Teleport" },
    { key = "openLog", label = "UE4SS log", type = "button", text = "Open", group = "Log and reload" },
    { key = "reloadKey", label = "Reload local mods", type = "keybind", default = "", group = "Log and reload" },
    { key = "reloadNow", label = "Reload local mods now", type = "button", text = "Reload", group = "Log and reload" },
})

local VIEWS = { "look", "widgets", "log", "console", "styles" }
local REFRESH_MS, COMMAND_MS, WIDGET_SECONDS = 500, 500, 5
local LOG_LINES, WIDGET_LINES, TREE_LINES, TEXT_LIMIT = 14, 10, 14, 110
local INSTRUCTION_LIMIT = 5e7

local plain = Hub.view.panel({ id = "styles", edge = "bottomright", order = 90, frame = false })
local panel = Hub.view.panel({
    id = "inspector", title = T("Dev Tools"), edge = "left", order = 90, step = "small",
    settings = settings, modeKey = "panel", toggleKey = "panelKey", cycle = { "always", "off" },
    labels = { always = T("Always"), hud = T("On screen"), inventory = T("With the inventory"), off = T("Off") },
})

local state = { widgets = {}, widgetIndex = 1, widgetsAt = -100, console = nil, lastCode = "", teleport = nil, view = nil }

local function clip(text)
    text = tostring(text):gsub("[\r\n]+", " ")
    if #text > TEXT_LIMIT then text = text:sub(1, TEXT_LIMIT - 3) .. "..." end
    return text
end

local function writeResult(lines)
    Hub.writeData("result.txt", table.concat(lines, "\n") .. "\n")
end

local function run(code, source)
    local output = {}
    local env = setmetatable({
        say = function(...)
            local parts = table.pack(...)
            for index = 1, parts.n do parts[index] = Inspect.describe(parts[index]) end
            output[#output + 1] = table.concat(parts, " ", 1, parts.n)
        end,
        I = Inspect, Teleport = Teleport, look = Inspect.look, describe = Inspect.describe,
    }, { __index = _ENV })
    local chunk, problem = load("return " .. code, "=" .. source, "t", env)
    if not chunk then chunk, problem = load(code, "=" .. source, "t", env) end
    local results
    if chunk then
        debug.sethook(function() error("stopped after " .. math.floor(INSTRUCTION_LIMIT) .. " Lua instructions", 2) end, "", INSTRUCTION_LIMIT)
        results = table.pack(pcall(chunk))
        debug.sethook()
    else
        results = { false, problem, n = 2 }
    end
    local values = {}
    for index = 2, results.n do values[#values + 1] = results[1] and Inspect.describe(results[index]) or tostring(results[index]) end
    local text = #values > 0 and table.concat(values, ", ") or "nil"
    state.console = { code = code, ok = results[1], text = text, output = output }
    state.lastCode = code
    local lines = { "ok=" .. tostring(results[1]) }
    for _, line in ipairs(output) do lines[#lines + 1] = line end
    lines[#lines + 1] = "result=" .. text
    writeResult(lines)
    Hub.log(string.format("console %s: %s -> %s", source, clip(code), clip((results[1] and "" or "error: ") .. text)))
    return results[1], text, output
end

local function runFile()
    local code = Hub.readData("console.lua")
    if not code then
        Hub.log("console: no file at " .. Hub.dataPath("console.lua"))
        return false
    end
    return run(code, "console.lua")
end

local function inventoryOpen()
    return Inspect.try(function() return Hub.player().InventoryOpen end) == true
end

local function openConsole()
    if Hub.modal.isOpen() and inventoryOpen() then return end
    if not inventoryOpen() then
        Hub.modal.close()
        local player = Hub.player()
        if Inspect.valid(player) then pcall(function() player:ToggleInventory() end) end
        state.consoleWanted = true
        return
    end
    state.consoleWanted = nil
    local last = state.console
    Hub.modal.open({
        title = T("Lua console"),
        text = last and clip((last.ok and "" or "error: ") .. last.text) or T("Runs on the game thread. Use say(...) to print; the last value is shown."),
        input = { value = state.lastCode, hint = "return Hub.player()" },
        confirm = T("Run"), cancel = T("Close"),
        onConfirm = function(text)
            if type(text) ~= "string" or text:match("^%s*$") then return end
            local ok, result = run(text, "console")
            Hub.notify(clip((ok and "= " or "error: ") .. result))
        end,
    })
end

local function refreshWidgets(force)
    if not force and os.clock() - state.widgetsAt < WIDGET_SECONDS then return state.widgets end
    state.widgetsAt = os.clock()
    state.widgets = Inspect.widgets()
    if state.widgetIndex > #state.widgets then state.widgetIndex = 1 end
    return state.widgets
end

local function selectedWidget()
    local widget = state.widgets[state.widgetIndex]
    return Inspect.valid(widget) and widget or nil
end

local function lookLines()
    local seen = Inspect.look()
    if not seen then return { { text = T("No player"), tone = "dim" } } end
    local lines = {}
    local spot = Teleport.where()
    if spot then lines[#lines + 1] = { text = string.format("Player %.0f %.0f %.0f  yaw %.0f", spot.X, spot.Y, spot.Z, spot.yaw), tone = "dim" } end
    if not seen.actor then
        lines[#lines + 1] = { text = T("Nothing within 50 m"), tone = "dim" }
        return lines
    end
    local actor = seen.actor
    lines[#lines + 1] = { text = T("Looking at %s (%s)", Inspect.shortName(actor), Inspect.className(actor)), tone = "heading" }
    lines[#lines + 1] = { text = clip(Inspect.fullName(actor)), tone = "dim" }
    if seen.component then
        lines[#lines + 1] = { text = clip("Component " .. Inspect.shortName(seen.component) .. " (" .. Inspect.className(seen.component) .. ")") }
    end
    local location = Inspect.try(function() return actor:K2_GetActorLocation() end)
    if location then
        lines[#lines + 1] = { text = string.format("Location %.0f %.0f %.0f  distance %.1f m", location.X, location.Y, location.Z, (seen.distance or 0) / 100) }
    end
    return lines
end

local function widgetLines()
    local widgets = refreshWidgets(false)
    local lines = { { text = T("Widgets on screen: %d", #widgets), tone = "heading" } }
    local first = math.max(1, math.min(state.widgetIndex - 2, #widgets - WIDGET_LINES + 1))
    for index = first, math.min(#widgets, first + WIDGET_LINES - 1) do
        local widget = widgets[index]
        local visibility = Inspect.visibility[Inspect.try(function() return widget:GetVisibility() end) or -1] or "?"
        lines[#lines + 1] = { text = (index == state.widgetIndex and "> " or "  ") .. Inspect.className(widget) .. "  " .. visibility, tone = index == state.widgetIndex and "warning" or "text" }
    end
    local widget = selectedWidget()
    if widget then
        local tree = Inspect.tree(Inspect.try(function() return widget.WidgetTree.RootWidget end), TREE_LINES)
        for index = 1, math.min(#tree, TREE_LINES) do lines[#lines + 1] = { text = clip(tree[index]), tone = "dim" } end
    end
    return lines
end

local function logLines()
    local lines = {}
    for _, entry in ipairs(Hub.dev.log(LOG_LINES)) do
        lines[#lines + 1] = { text = clip(entry.time .. " " .. entry.source .. ": " .. entry.text), tone = entry.severity == "error" and "danger" or (entry.severity == "warning" and "warning" or "text") }
    end
    return lines
end

local function consoleLines()
    local last = state.console
    if not last then return { { text = T("Console: nothing run yet"), tone = "dim" } } end
    local lines = { { text = clip("> " .. last.code), tone = "heading" } }
    for index = 1, math.min(#last.output, LOG_LINES - 2) do lines[#lines + 1] = { text = clip(last.output[index]) } end
    lines[#lines + 1] = { text = clip((last.ok and "= " or "error: ") .. last.text), tone = last.ok and "good" or "danger" }
    return lines
end

local function styleLines()
    local lines = {}
    for _, step in ipairs({ "large", "heading", "body", "small" }) do lines[#lines + 1] = { text = step .. " 0123 MISERY", step = step } end
    for _, tone in ipairs(Hub.view.tones()) do lines[#lines + 1] = { text = tone .. ": the quick brown fox, 12:45", tone = tone, step = "body" } end
    return lines
end

local BUILDERS = { look = lookLines, widgets = widgetLines, log = logLines, console = consoleLines, styles = styleLines }

local function currentView()
    return state.view or settings.view
end

local function refresh()
    local allowed = panel.allowed()
    if allowed and currentView() == "styles" then
        plain.show({ { text = T("No frame"), tone = "heading", step = "heading" }, { text = "text 12:45" }, { text = "danger 12:45", tone = "danger" } })
    else
        plain.hide()
    end
    if not allowed then
        panel.hide()
        return
    end
    panel.show((BUILDERS[currentView()] or lookLines)())
end

local function nextView()
    local index = 1
    for position, view in ipairs(VIEWS) do if view == currentView() then index = position end end
    state.view = VIEWS[index % #VIEWS + 1]
    settings.set("view", state.view)
    if state.view == "widgets" then refreshWidgets(true) end
    Hub.notify(T("Panel shows") .. ": " .. state.view)
end

local function nextWidget()
    local widgets = refreshWidgets(true)
    if #widgets == 0 then return end
    state.widgetIndex = state.widgetIndex % #widgets + 1
end

local function details()
    local lines
    if currentView() == "widgets" then
        local widget = selectedWidget()
        lines = { "WIDGET " .. Inspect.fullName(widget) }
        for _, line in ipairs(Inspect.tree(widget)) do lines[#lines + 1] = line end
        for _, line in ipairs(Inspect.reflect(widget)) do lines[#lines + 1] = line end
    else
        local seen = Inspect.look()
        lines = Inspect.reflect(seen and seen.actor)
    end
    writeResult(lines)
    Hub.log(string.format("details: %d lines in %s", #lines, Hub.dataPath("result.txt")))
    return #lines
end

local function teleportResult(ok, text)
    state.teleport = { ok = ok, text = text }
    Hub.log("teleport " .. (ok and "ok " or "refused: ") .. tostring(text))
    Hub.notify(ok and T("Teleported") or T("Teleport refused: %s", tostring(text)))
    return ok, text
end

local function reload()
    local loaded, total = Hub.dev.reload()
    Hub.notify(T("Reloaded %d of %d local mods", loaded, total))
end

local COMMANDS = {}
function COMMANDS.lua(rest) local ok, text = run(rest, "command"); return (ok and "ok " or "error ") .. text end
function COMMANDS.file() runFile(); return "ran console.lua" end
function COMMANDS.console(rest)
    if rest ~= "" then state.lastCode = rest end
    Hub.modal.close()
    openConsole()
    return Hub.modal.isOpen() and "console open" or "console opens with the inventory"
end
function COMMANDS.confirm()
    if not Hub.modal.isOpen() then return "no dialog open" end
    Hub.modal.confirm()
    return state.console and ("ran " .. clip(state.console.code) .. " = " .. clip(state.console.text)) or "confirmed"
end
function COMMANDS.inspect(rest)
    if rest == "" then return "details " .. details() end
    local object = Inspect.find(rest)
    local lines = Inspect.reflect(object)
    writeResult(lines)
    return string.format("%s: %d lines", Inspect.fullName(object), #lines)
end
function COMMANDS.widgets(rest)
    local lines = {}
    for _, widget in ipairs(refreshWidgets(true)) do
        local name = Inspect.className(widget)
        lines[#lines + 1] = name .. " " .. Inspect.fullName(widget)
        if rest ~= "" and name:lower():find(rest:lower(), 1, true) then
            for _, line in ipairs(Inspect.tree(widget)) do lines[#lines + 1] = "    " .. line end
        end
    end
    writeResult(lines)
    return string.format("%d widgets on screen", #state.widgets)
end
function COMMANDS.teleport(rest)
    local x, y, z = rest:match("^(%-?[%d.]+)%s+(%-?[%d.]+)%s*(%-?[%d.]*)")
    local ok, text
    if x then ok, text = Teleport.to(tonumber(x), tonumber(y), tonumber(z))
    elseif rest == "look" then ok, text = Teleport.look()
    elseif rest == "back" then ok, text = Teleport.back()
    else
        local spot = Teleport.where()
        return spot and string.format("at %.0f %.0f %.0f yaw %.0f", spot.X, spot.Y, spot.Z, spot.yaw) or "no player"
    end
    teleportResult(ok, text)
    return (ok and "ok " or "refused ") .. tostring(text)
end
function COMMANDS.view(rest)
    for _, view in ipairs(VIEWS) do
        if view == rest then state.view = view; settings.set("view", view); refreshWidgets(true); return "view " .. view end
    end
    return "views: " .. table.concat(VIEWS, ", ")
end
function COMMANDS.panel(rest) settings.set("panel", rest ~= "" and rest or "always"); return "panel " .. (rest ~= "" and rest or "always") end
function COMMANDS.widget() nextWidget(); return "widget " .. state.widgetIndex .. " " .. Inspect.className(selectedWidget()) end
function COMMANDS.reload() local loaded, total = Hub.dev.reload(); return string.format("reloaded %d of %d", loaded, total) end
function COMMANDS.log(rest)
    local lines = {}
    for _, entry in ipairs(Hub.dev.log(tonumber(rest) or 40)) do lines[#lines + 1] = entry.time .. " " .. entry.source .. ": " .. entry.text end
    writeResult(lines)
    return #lines .. " log lines"
end

local function pollCommand()
    local path = Hub.dataPath("command.txt")
    local text = Hub.readData("command.txt")
    if not text then return end
    os.remove(path)
    local verb, rest = text:match("^%s*(%a+)%s*(.-)%s*$")
    local command = verb and COMMANDS[verb:lower()]
    local ok, result = false, "unknown command"
    if command then ok, result = pcall(command, rest or "") end
    Hub.log(string.format("command %s: %s", tostring(verb), clip(tostring(result))))
    if not command then writeResult({ "commands: lua, file, console, confirm, inspect, widgets, teleport, view, panel, widget, reload, log" }) end
    return ok
end

settings.onPress("consoleKey", openConsole)
settings.onPress("consoleOpen", openConsole)
settings.onPress("runFile", runFile)
settings.onPress("viewKey", nextView)
settings.onPress("widgetKey", nextWidget)
settings.onPress("dump", details)
settings.onPress("lookKey", function() teleportResult(Teleport.look()) end)
settings.onPress("backKey", function() teleportResult(Teleport.back()) end)
settings.onPress("openLog", function() Hub.dev.openLog() end)
settings.onPress("reloadKey", reload)
settings.onPress("reloadNow", reload)
settings.onChange(function(changed)
    for _, key in ipairs(changed) do if key == "view" then state.view = nil end end
end)

LoopInGameThreadWithDelay(REFRESH_MS, function() refresh() end)
LoopInGameThreadWithDelay(COMMAND_MS, function()
    if state.consoleWanted and inventoryOpen() then openConsole() end
    pollCommand()
end)
Hub.share({
    debug = function()
        return {
            view = currentView(), panel = settings.panel, shown = panel.visible(), lines = panel.debug().rows,
            console = state.console and { code = state.console.code, ok = state.console.ok, text = state.console.text } or nil,
            teleport = state.teleport, widgets = #state.widgets, where = Teleport.where(),
        }
    end,
})
