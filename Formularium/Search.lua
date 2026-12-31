local _, ns = ...

-- The game's search never returns unlearned recipes, so this applies the same rules to them:
-- recipe name, material names, or item level.

local searchTexts = {}    -- by recipe ID: the lowercase recipe name and material names
local itemLoader          -- waits for material names the game has not downloaded yet
local requestedItems = {} -- item IDs, so that none is asked for twice

-- strlower only knows plain English letters. This does the accented and Cyrillic ones.
local function LowerLetter(first, second)
    local byte = second:byte()
    if first == "\195" and byte <= 0x9E then
        return first .. string.char(byte + 0x20)
    elseif first == "\208" and byte == 0x81 then
        return "\209\145"
    elseif first == "\208" and byte >= 0x90 and byte <= 0x9F then
        return first .. string.char(byte + 0x20)
    elseif first == "\208" and byte >= 0xA0 and byte <= 0xAF then
        return "\209" .. string.char(byte - 0x20)
    end
end

local function ToLower(text)
    return (strlower(text):gsub("([\195\208])([\128-\191])", LowerLetter))
end

local function GetSearchText(recipeInfo)
    local recipeID = recipeInfo.recipeID
    if searchTexts[recipeID] then
        return searchTexts[recipeID]
    end
    local names, isComplete = { recipeInfo.name }, true
    local schematic = C_TradeSkillUI.GetRecipeSchematic(recipeID, false)
    for _, slot in ipairs(schematic.reagentSlotSchematics) do
        for _, reagent in ipairs(slot.reagents) do
            if reagent.itemID then
                local name = C_Item.GetItemNameByID(reagent.itemID)
                if name then
                    table.insert(names, name)
                else
                    isComplete = false
                    if not requestedItems[reagent.itemID] then
                        requestedItems[reagent.itemID] = true
                        itemLoader = itemLoader or ContinuableContainer:Create()
                        itemLoader:AddContinuable(Item:CreateFromItemID(reagent.itemID))
                    end
                end
            end
        end
    end
    -- A line break cannot be typed in the search box, so no match can span two names
    local text = ToLower(table.concat(names, "\n"))
    if isComplete then
        searchTexts[recipeID] = text
    end
    return text
end

-- Same format as Blizzard's Professions.OnRecipeListSearchTextChanged:
-- "35", "30-40", or "~35" for 2 levels either way
local function GetLevelRange(text)
    local approximate = tonumber(text:match("^~(%d+)"))
    if approximate then
        return approximate - 2, approximate + 2
    end
    local low, high = text:match("^(%d+)%s*-*%s*(%d*)$")
    low, high = tonumber(low), tonumber(high)
    return low, low and math.max(low, high or low)
end

-- Returns a function that tells whether a recipe matches the text in the search box
function ns.CreateSearchFilter(text)
    local low, high = GetLevelRange(text)
    if low then
        return function(recipeInfo)
            return not recipeInfo.rank and recipeInfo.itemLevel >= low and recipeInfo.itemLevel <= high
        end
    end
    text = ToLower(text)
    return function(recipeInfo)
        if recipeInfo.rank then -- not a recipe, so it has no materials
            return ToLower(recipeInfo.name):find(text, 1, true) ~= nil
        end
        return GetSearchText(recipeInfo):find(text, 1, true) ~= nil
    end
end

-- Calls back once the material names missing from the last search have arrived, if any were
function ns.WhenNamesLoaded(callback)
    if itemLoader then
        itemLoader:ContinueOnLoad(function()
            itemLoader = nil
            callback()
        end)
    end
end

function ns.FreeSearch()
    if itemLoader then
        itemLoader:Cancel()
    end
    itemLoader = nil
    wipe(requestedItems)
    wipe(searchTexts)
end
