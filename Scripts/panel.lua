local Panel = {}

local UI = Hub.ui
local valid, try = UI.valid, UI.try

local COLLAPSED, PASS_THROUGH, LEFT = 1, 3, 0
local FONT_SHARE, PAD_FONTS = 0.62, 0.8
local TONES = {
    title = { R = 0.85, G = 0.82, B = 0.72, A = 1 },
    normal = { R = 1, G = 1, B = 1, A = 0.88 },
    attention = { R = 0.95, G = 0.72, B = 0.3, A = 1 },
    error = { R = 0.9, G = 0.45, B = 0.38, A = 1 },
    dim = { R = 1, G = 1, B = 1, A = 0.55 },
}

local state = { hud = nil, built = nil }

local function firstText(root)
    local pending = { root }
    while #pending > 0 do
        local widget = table.remove(pending, 1)
        if UI.className(widget) == "TextBlock" then return widget end
        for _, child in ipairs(UI.children(widget)) do pending[#pending + 1] = child end
    end
end

local function template(hud)
    local root = UI.treeRoot(hud)
    local itemName = try(function() return hud.BP_ItemName end)
    if not valid(itemName) then itemName = root and UI.find(root, "BP_ItemName") end
    local nested = valid(itemName) and UI.treeRoot(itemName)
    return nested and firstText(nested) or nil
end

local function build(hud)
    local text = template(hud)
    if not valid(text) then return nil end
    local box = UI.make(hud, "VerticalBox")
    if not valid(box) then return nil end
    pcall(function() box:SetVisibility(PASS_THROUGH) end)
    local font = UI.structValue(text, "Font", "font")
    local pad = (font and font.Size or 16) * FONT_SHARE * PAD_FONTS
    local plate = UI.surface(hud, box, { Left = pad * 1.5, Top = pad, Right = pad * 1.5, Bottom = pad })
    if not valid(plate) then return nil end
    return { plate = plate, box = box, template = text, rows = {}, hud = hud }
end

local function row(built, index)
    local entry = built.rows[index]
    if entry and valid(entry.block) then return entry end
    local block = UI.make(built.hud, "TextBlock")
    if not valid(block) then return nil end
    if valid(built.template) then UI.copyStyle(block, built.template) end
    local font = UI.structValue(block, "Font", "font")
    pcall(function()
        block:SetVisibility(PASS_THROUGH)
        block:SetJustification(LEFT)
        if font then
            font.Size = math.max(1, math.floor(font.Size * FONT_SHARE + 0.5))
            block:SetFont(font)
        end
    end)
    local slot = try(function() return built.box:AddChildToVerticalBox(block) end)
    if valid(slot) then pcall(function() slot:SetHorizontalAlignment(LEFT) end) end
    entry = { block = block }
    built.rows[index] = entry
    return entry
end

local function setRow(entry, line)
    if entry.text ~= line.text then
        entry.text = line.text
        UI.setText(entry.block, line.text)
    end
    if entry.tone ~= line.tone then
        entry.tone = line.tone
        pcall(function() entry.block:SetColorAndOpacity({ SpecifiedColor = TONES[line.tone] or TONES.normal, ColorUseRule = 0 }) end)
    end
    if not entry.shown then
        entry.shown = true
        pcall(function() entry.block:SetVisibility(PASS_THROUGH) end)
    end
end

function Panel.show(panel, hud, lines)
    if state.built and (state.hud ~= hud:GetAddress() or not valid(state.built.plate)) then Panel.destroy(panel) end
    if not state.built then
        state.built = build(hud)
        state.hud = state.built and hud:GetAddress() or nil
    end
    local built = state.built
    if not built or not panel.attach(hud, built.plate) then return false end
    for index, line in ipairs(lines) do
        local entry = row(built, index)
        if entry then setRow(entry, line) end
    end
    for index = #lines + 1, #built.rows do
        local entry = built.rows[index]
        if entry.shown and valid(entry.block) then
            entry.shown = false
            pcall(function() entry.block:SetVisibility(COLLAPSED) end)
        end
    end
    return panel.show(#lines > 0)
end

function Panel.destroy(panel)
    if panel then panel.detach() end
    if state.built and valid(state.built.plate) then pcall(function() state.built.plate:RemoveFromParent() end) end
    state.built, state.hud = nil, nil
end

function Panel.built() return state.built ~= nil end

function Panel.texts()
    local texts = {}
    for _, entry in ipairs(state.built and state.built.rows or {}) do
        if entry.shown then texts[#texts + 1] = entry.text end
    end
    return texts
end

return Panel
