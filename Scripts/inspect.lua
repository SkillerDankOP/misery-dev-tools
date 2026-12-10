local Inspect = {}

local UI = Hub.ui
local valid, try = UI.valid, UI.try

local VISIBILITY = { [0] = "Visible", "Collapsed", "Hidden", "HitTestInvisible", "SelfHitTestInvisible" }
local LOOK_REACH, TREE_DEPTH, TREE_NODES, SAME_CLASS_RUN = 5000, 12, 400, 3
local NO_COLOR = { R = 0, G = 0, B = 0, A = 0 }

local function fullName(object)
    if not valid(object) then return "none" end
    return try(function() return object:GetFullName() end) or "?"
end

local function shortName(object)
    if not valid(object) then return "none" end
    return try(function() return object:GetFName():ToString() end) or "?"
end

local function className(object)
    if not valid(object) then return "none" end
    return shortName(try(function() return object:GetClass() end))
end

local function isInstance(object)
    if not valid(object) then return false end
    local name = fullName(object)
    return not name:find("Default__", 1, true) and not name:find("GEN_VARIABLE", 1, true)
end

local function num(value)
    if type(value) ~= "number" then return tostring(value) end
    if value == math.floor(value) and math.abs(value) < 1e9 then return string.format("%d", value) end
    return string.format("%.4g", value)
end

local function describe(value, depth)
    depth = depth or 0
    local kind = type(value)
    if kind == "number" then return num(value) end
    if kind == "boolean" or kind == "nil" then return tostring(value) end
    if kind == "string" then return string.format("%q", value) end
    if kind == "table" and getmetatable(value) == nil then
        if depth >= 3 then return "{...}" end
        local parts, count = {}, 0
        for key, item in pairs(value) do
            count = count + 1
            if count > 12 then parts[#parts + 1] = "..."; break end
            parts[#parts + 1] = tostring(key) .. "=" .. describe(item, depth + 1)
        end
        return "{" .. table.concat(parts, ", ") .. "}"
    end
    if try(function() return value.IsValid ~= nil end) then return valid(value) and fullName(value) or "none" end
    local text = try(function() return value:ToString() end)
    if type(text) == "string" then return string.format("%q", text) end
    if depth < 3 then
        local fields = try(function()
            local out = {}
            value:ForEach(function(index, element) if index <= 8 then out[#out + 1] = describe(element:get(), depth + 1) end end)
            return "[" .. table.concat(out, ", ") .. "]"
        end)
        if fields then return fields end
        local vector = try(function() return string.format("(%s, %s, %s)", num(value.X), num(value.Y), num(value.Z)) end)
        if vector then return vector end
    end
    return "<" .. kind .. ">"
end

local function children(widget)
    local list = {}
    local count = try(function() return widget:GetChildrenCount() end)
    if type(count) == "number" then
        for index = 0, count - 1 do
            local child = try(function() return widget:GetChildAt(index) end)
            if valid(child) then list[#list + 1] = child end
        end
    end
    return list
end

function Inspect.tree(root, limit)
    local lines, nodes = {}, 0
    limit = limit or TREE_NODES
    local function visit(widget, depth)
        if nodes >= limit then return end
        nodes = nodes + 1
        local visibility = VISIBILITY[try(function() return widget:GetVisibility() end) or -1] or "?"
        lines[#lines + 1] = string.format("%s%s '%s' %s", string.rep("  ", depth), className(widget), shortName(widget), visibility)
        if depth >= TREE_DEPTH then return end
        local tree = try(function() return widget.WidgetTree end)
        local nested = valid(tree) and try(function() return tree.RootWidget end)
        if valid(nested) then visit(nested, depth + 1) end
        local list = children(widget)
        local index = 1
        while index <= #list do
            local runClass, runEnd = className(list[index]), index
            while runEnd + 1 <= #list and className(list[runEnd + 1]) == runClass do runEnd = runEnd + 1 end
            local runLength = runEnd - index + 1
            local shown = runLength > SAME_CLASS_RUN * 2 and SAME_CLASS_RUN or runLength
            for offset = 0, shown - 1 do visit(list[index + offset], depth + 1) end
            if shown < runLength then
                lines[#lines + 1] = string.format("%s  ... %d more %s", string.rep("  ", depth), runLength - shown, runClass)
            end
            index = runEnd + 1
        end
    end
    if valid(root) then visit(root, 0) end
    if nodes >= limit then lines[#lines + 1] = "<node limit reached>" end
    return lines
end

function Inspect.reflect(object)
    local lines = { "OBJECT " .. fullName(object) }
    local current = valid(object) and try(function() return object:GetClass() end)
    local seen = {}
    while valid(current) do
        local path = fullName(current)
        if seen[path] then break end
        seen[path] = true
        lines[#lines + 1] = "CLASS " .. path
        if path:find(" /Script/", 1, true) then lines[#lines + 1] = "  (native class; members omitted)"; break end
        pcall(function()
            current:ForEachProperty(function(property)
                local name = try(function() return property:GetFName():ToString() end) or "?"
                local kind = try(function() return property:GetClass():GetFName():ToString() end) or "?"
                local value = try(function() return object[name] end)
                lines[#lines + 1] = "  " .. name .. " : " .. kind .. " = " .. describe(value, 1)
            end)
        end)
        pcall(function()
            current:ForEachFunction(function(fn) lines[#lines + 1] = "  func " .. shortName(fn) .. "()" end)
        end)
        current = try(function() return current:GetSuperStruct() end)
    end
    return lines
end

function Inspect.pawn()
    local inventory = Hub.player()
    local pawn = inventory and try(function() return inventory.SGKCharacter end)
    return valid(pawn) and pawn or nil
end

function Inspect.view()
    local pawn = Inspect.pawn()
    local controller = pawn and try(function() return pawn:GetController() end)
    local manager = valid(controller) and try(function() return controller.PlayerCameraManager end)
    if not valid(manager) then return nil end
    local from = try(function() return manager:GetCameraLocation() end)
    local rotation = try(function() return manager:GetCameraRotation() end)
    if not from or not rotation then return nil end
    local pitch, yaw = math.rad(rotation.Pitch), math.rad(rotation.Yaw)
    local direction = { X = math.cos(pitch) * math.cos(yaw), Y = math.cos(pitch) * math.sin(yaw), Z = math.sin(pitch) }
    return pawn, { X = from.X, Y = from.Y, Z = from.Z }, direction, rotation
end

function Inspect.look()
    local pawn, from, direction = Inspect.view()
    if not pawn then return nil end
    local to = { X = from.X + direction.X * LOOK_REACH, Y = from.Y + direction.Y * LOOK_REACH, Z = from.Z + direction.Z * LOOK_REACH }
    local kismet = StaticFindObject("/Script/Engine.Default__KismetSystemLibrary")
    if not valid(kismet) then return nil end
    local hit = {}
    local ok, blocked = pcall(function()
        return kismet:LineTraceSingle(pawn, from, to, 0, false, { pawn }, 0, hit, true, NO_COLOR, NO_COLOR, 0)
    end)
    if not ok or not blocked or not hit.bBlockingHit then return { pawn = pawn, from = from, direction = direction } end
    local component = try(function() return hit.Component:Get() end)
    local actor = valid(component) and try(function() return component:GetOwner() end)
    local point = hit.ImpactPoint
    return {
        pawn = pawn, from = from, direction = direction,
        actor = valid(actor) and actor or nil, component = valid(component) and component or nil,
        point = point and { X = point.X, Y = point.Y, Z = point.Z } or nil, distance = hit.Distance,
    }
end

function Inspect.widgets()
    local list = {}
    for _, widget in ipairs(FindAllOf("UserWidget") or {}) do
        if isInstance(widget) and try(function() return widget:IsInViewport() end) == true then list[#list + 1] = widget end
    end
    table.sort(list, function(a, b) return className(a) < className(b) end)
    return list
end

function Inspect.find(target)
    if type(target) ~= "string" or target == "" then return nil end
    if target:find("/", 1, true) then
        local object = StaticFindObject(target)
        if valid(object) then return object end
    end
    for _, object in ipairs(FindAllOf(target) or {}) do
        if isInstance(object) then return object end
    end
end

Inspect.valid, Inspect.try = valid, try
Inspect.fullName, Inspect.shortName, Inspect.className, Inspect.isInstance = fullName, shortName, className, isInstance
Inspect.describe, Inspect.num, Inspect.visibility = describe, num, VISIBILITY

return Inspect
