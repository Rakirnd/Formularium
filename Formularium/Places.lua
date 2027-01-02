local _, ns = ...

-- Finds places on the map: of a source, and of the trainers or vendors of a recipe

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

-- Sorts places by their distance from the player, nearest first. Those on another continent come last, in
-- the order of the data.
local function SortByDistance(places)
    local continentID, player = GetPlayerPosition()
    for order, place in ipairs(places) do
        place.order, place.distance = order, math.huge
        if player then
            local placeContinentID, position =
                C_Map.GetWorldPosFromMapPos(place.mapID, CreateVector2D(place.x / 100, place.y / 100))
            if placeContinentID == continentID then
                place.distance = CalculateDistanceSq(player.x, player.y, position.x, position.y)
            end
        end
    end
    table.sort(places, IsNearer)
    return places
end

-- The trainers of the group who serve the faction, nearest first. In the data, capital cities come first.
function ns.GetTrainers(data, group, faction)
    local trainers = {}
    for _, npcID in ipairs(data.teachers[group]) do
        local mapID, x, y = FindTrainer(data, npcID, faction)
        if mapID then
            local trainer = data.trainers[npcID]
            table.insert(trainers, { name = trainer[1], zone = trainer[3], mapID = mapID, x = x, y = y })
        end
    end
    return SortByDistance(trainers)
end

-- The same for vendors or trainers that are sources of their own, and all have a place
function ns.GetPlaces(data, sources)
    local places = {}
    for _, source in ipairs(sources) do
        local mapID, x, y = ns.FindPlace(data, source.zone, source.x, source.y)
        if mapID then
            table.insert(places, { name = source.name, zone = source.zone, mapID = mapID, x = x, y = y })
        end
    end
    return SortByDistance(places)
end
