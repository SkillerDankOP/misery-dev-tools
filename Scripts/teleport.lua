local Inspect = require("inspect")

local Teleport = {}

local valid, try = Inspect.valid, Inspect.try
local HAZARDS = { "BP_AnomalyZone_C", "BP_RadioactiveWaste_C", "BP_DamageZone_C", "BP_TeleportAnomaly_C", "BP_Tramplin_Anomaly_C", "BP_BlackHole_C", "BP_InsanityZone_C" }
local HAZARD_REACH, SKY, DEPTH, ABOVE_GROUND, ABOVE_TARGET, FOLIAGE_TRIES, LOOK_BACKOFF = 1500, 20000, 40000, 120, 200, 8, 80
local NO_COLOR = { R = 0, G = 0, B = 0, A = 0 }

local previous = nil

local function ground(pawn, x, y, top)
    local kismet = StaticFindObject("/Script/Engine.Default__KismetSystemLibrary")
    if not valid(kismet) then return nil, "no KismetSystemLibrary" end
    local from = top
    for _ = 1, FOLIAGE_TRIES do
        local hit = {}
        local ok = pcall(function()
            kismet:LineTraceSingle(pawn, { X = x, Y = y, Z = from }, { X = x, Y = y, Z = top - DEPTH }, 0, false, { pawn }, 0, hit, true, NO_COLOR, NO_COLOR, 0)
        end)
        if not ok or not hit.bBlockingHit then return nil, "no ground" end
        local owner = try(function() return hit.Component:Get():GetOwner() end)
        if not (valid(owner) and Inspect.className(owner) == "InstancedFoliageActor") then return hit.ImpactPoint.Z end
        from = hit.ImpactPoint.Z - 20
    end
    return nil, "only foliage below"
end

local function hazard(x, y)
    for _, class in ipairs(HAZARDS) do
        for _, actor in ipairs(FindAllOf(class) or {}) do
            if Inspect.isInstance(actor) then
                local spot = try(function() return actor:K2_GetActorLocation() end)
                if spot and (spot.X - x) ^ 2 + (spot.Y - y) ^ 2 < HAZARD_REACH ^ 2 then return class end
            end
        end
    end
end

function Teleport.to(x, y, z, yaw)
    local pawn = Inspect.pawn()
    if not pawn then return false, "no player" end
    local here = try(function() return pawn:K2_GetActorLocation() end)
    if not here then return false, "no player location" end
    local floor, problem = ground(pawn, x, y, z and (z + ABOVE_TARGET) or (here.Z + SKY))
    if not floor then return false, problem end
    local danger = hazard(x, y)
    if danger then return false, "hazard nearby: " .. danger end
    local rotation = try(function() return pawn:GetController():GetControlRotation() end)
    yaw = yaw or (rotation and rotation.Yaw) or 0
    previous = { X = here.X, Y = here.Y, Z = here.Z, yaw = rotation and rotation.Yaw or yaw }
    local ok = pcall(function() pawn:K2_TeleportTo({ X = x, Y = y, Z = floor + ABOVE_GROUND }, { Pitch = 0, Yaw = yaw, Roll = 0 }) end)
    if not ok then return false, "teleport refused" end
    local controller = try(function() return pawn:GetController() end)
    if valid(controller) then pcall(function() controller:SetControlRotation({ Pitch = 0, Yaw = yaw, Roll = 0 }) end) end
    return true, string.format("%.0f %.0f %.0f", x, y, floor + ABOVE_GROUND)
end

function Teleport.look()
    local seen = Inspect.look()
    if not seen then return false, "no player" end
    if not seen.point then return false, "nothing in reach" end
    local d = seen.direction
    return Teleport.to(seen.point.X - d.X * LOOK_BACKOFF, seen.point.Y - d.Y * LOOK_BACKOFF, seen.point.Z)
end

function Teleport.back()
    if not previous then return false, "no earlier spot" end
    local spot = previous
    return Teleport.to(spot.X, spot.Y, spot.Z, spot.yaw)
end

function Teleport.where()
    local pawn = Inspect.pawn()
    local here = pawn and try(function() return pawn:K2_GetActorLocation() end)
    if not here then return nil end
    local rotation = try(function() return pawn:GetController():GetControlRotation() end)
    return { X = here.X, Y = here.Y, Z = here.Z, yaw = rotation and rotation.Yaw or 0 }
end

return Teleport
