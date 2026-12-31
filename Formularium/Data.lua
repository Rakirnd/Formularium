local addonName, ns = ...

-- Recipe data of the open profession. One profession is held at a time.
local loadedID, loadedData

local reminded = {} -- by skill line ID

-- Returns the data (nil if there is none) and the profession it belongs to
function ns.GetData(professionInfo)
    -- The window reports First Aid as its child line (2942). The data uses the parent (129).
    local skillLineID = professionInfo.parentProfessionID
    if ns.DataLoaders[skillLineID] == nil then
        skillLineID = professionInfo.professionID
    end
    if loadedID ~= skillLineID then
        local load = ns.DataLoaders[skillLineID]
        loadedID = skillLineID
        loadedData = load and load() or nil
        if load == false and not reminded[skillLineID] then
            -- Learned after the data was dropped. Only a reload reads the files again.
            reminded[skillLineID] = true
            print(ns.L.RELOAD_NEEDED:format(addonName, C_TradeSkillUI.GetTradeSkillDisplayName(skillLineID)))
        end
    end
    return loadedData, loadedID
end

function ns.FreeData()
    loadedID, loadedData = nil, nil
end

-- True if a character of this faction ("Alliance" or "Horde") can use the source, or learn the
-- recipe. Without a faction, both can. The trainers of a source have their own.
function ns.IsForFaction(source, faction)
    return not source.faction or source.faction == "Both" or source.faction == faction
end

-- The skill lines of the character's professions, or nil if that is not certain
local function GetKnownSkillLines()
    if C_SkillInfo.GetNumSkillLines() == 0 then
        return nil -- the game has not sent the skills
    end
    local known = {}
    local indices = { GetProfessions() }
    for i = 1, table.maxn(indices) do -- there are gaps for professions the character lacks
        if indices[i] then
            local skillLineID = select(7, GetProfessionInfo(indices[i]))
            if ns.DataLoaders[skillLineID] == nil then
                local info = C_TradeSkillUI.GetProfessionInfoBySkillLineID(skillLineID)
                skillLineID = info and info.parentProfessionID
                if not skillLineID or ns.DataLoaders[skillLineID] == nil then
                    return nil
                end
            end
            known[skillLineID] = true
        end
    end
    return known
end

-- The game reads every data file at login. This drops those of professions the character does
-- not have, so that their memory is freed. "false" means dropped.
local function DropUnknownProfessions()
    local known = GetKnownSkillLines()
    if known then
        for skillLineID in pairs(ns.DataLoaders) do
            if not known[skillLineID] then
                ns.DataLoaders[skillLineID] = false
            end
        end
    end
end

EventUtil.RegisterOnceFrameEventAndCallback("PLAYER_LOGIN", function()
    -- The skills may arrive a little after login
    C_Timer.After(10, DropUnknownProfessions)
end)
