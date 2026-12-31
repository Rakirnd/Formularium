local _, ns = ...

-- Finds places on the map: of a source, and of the trainers who teach a recipe

-- The map and coordinates of a place, or nil if it cannot be shown. A dungeon has no coordinates
-- of its own: then this is its entrance.
function ns.FindPlace(data, zone, x, y)
    local mapID
    if x then
        mapID = data.maps[zone]
    elseif data.entrances[zone] then
        mapID, x, y = unpack(data.entrances[zone])
    end
    if mapID and C_Map.CanSetUserWaypointOnMap(mapID) then
        return mapID, x, y
    end
end

-- The trainer's map and coordinates, or nil if they do not serve the faction or have no place
local function FindTrainer(data, npcID, faction)
    local _, side, zone, x, y = unpack(data.trainers[npcID], 1, 5)
    if side == "Both" or side == faction then
        return ns.FindPlace(data, zone, x, y)
    end
end

-- Whether a trainer of the group can be shown to the player. Cheap: stops at the first one.
function ns.HasTrainer(data, group, faction)
    for _, npcID in ipairs(data.teachers[group]) do
        if FindTrainer(data, npcID, faction) then
            return true
        end
    end
    return false
end

-- The continent and position of the player in the world, or nil where the game does not say
local function GetPlayerPosition()
    local mapID = C_Map.GetBestMapForUnit("player")
    local position = mapID and C_Map.GetPlayerMapPosition(mapID, "player")
    if position then
        return C_Map.GetWorldPosFromMapPos(mapID, position)
    end
end

local function IsNearer(a, b)
    if a.distance ~= b.distance then
        return a.distance < b.distance
    end
    return a.order < b.order
end

-- The trainers of the group who serve the faction, nearest first. Those on another continent come
-- last, in the order of the data, where capital cities come first.
function ns.GetTrainers(data, group, faction)
    local continentID, player = GetPlayerPosition()
    local trainers = {}
    for order, npcID in ipairs(data.teachers[group]) do
        local mapID, x, y = FindTrainer(data, npcID, faction)
        if mapID then
            local distance = math.huge
            if player then
                local trainerContinentID, position =
                    C_Map.GetWorldPosFromMapPos(mapID, CreateVector2D(x / 100, y / 100))
                if trainerContinentID == continentID then
                    distance = CalculateDistanceSq(player.x, player.y, position.x, position.y)
                end
            end
            local trainer = data.trainers[npcID]
            table.insert(trainers, {
                name = trainer[1], zone = trainer[3], mapID = mapID, x = x, y = y,
                distance = distance, order = order,
            })
        end
    end
    table.sort(trainers, IsNearer)
    return trainers
end
