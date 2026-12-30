local _, ns = ...

-- Recipe data of the open profession. One profession is held at a time.
local loadedID, loadedData

-- Returns the data (nil if there is none) and the profession it belongs to
function ns.GetData(professionInfo)
    -- The window reports First Aid as its child line (2942). The data uses the parent (129).
    local skillLineID = professionInfo.parentProfessionID
    if not ns.DataLoaders[skillLineID] then
        skillLineID = professionInfo.professionID
    end
    if loadedID ~= skillLineID then
        local load = ns.DataLoaders[skillLineID]
        loadedID = skillLineID
        loadedData = load and load()
    end
    return loadedData, loadedID
end

function ns.FreeData()
    loadedID, loadedData = nil, nil
end

-- True if a character of this faction ("Alliance" or "Horde") can use the source
function ns.IsForFaction(source, faction)
    return source.faction == "Both" or source.faction == faction
end
