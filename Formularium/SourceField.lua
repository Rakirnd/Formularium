local _, ns = ...
local L = ns.L

-- Adds a "Source" field below the materials of an unlearned recipe, with a map pin next to each
-- source whose place is known.

local MAX_LINES = 3 -- sources shown at once. The tooltip lists all of them.
local WIDTH = 305   -- same as Blizzard's recipe description
local LABEL_GAP = 6
local BLOCK_GAP = 5 -- between the teaching item and each source

local PIN_SIZE = 16
local PIN_GAP = 3   -- between a pin and its text
local PIN_ATLAS = "waypoint-mappin-minimap-untracked"

local field -- created when first needed, then reused
local shownRecipeID

-- For example "Vendor: Balai Lok'Wein, Dustwallow Marsh (36.6, 30.6), 47s 64c"
local function FormatSource(source)
    local parts = {}
    if source.name then
        table.insert(parts, source.name)
    end
    local coordinates = source.x and ("(%.1f, %.1f)"):format(source.x, source.y)
    if source.zone then
        table.insert(parts, coordinates and source.zone .. " " .. coordinates or source.zone)
    elseif coordinates then
        table.insert(parts, coordinates)
    end
    if source.price then
        table.insert(parts, GetMoneyString(source.price))
    end
    if source.requires then
        table.insert(parts, source.requires)
    end
    local details = table.concat(parts, ", ")
    local label = L.SOURCE_TYPES[source.type]
    if not label then
        return details ~= "" and details or UNKNOWN
    end
    return details ~= "" and label .. ": " .. details or label
end

-- Sources with a place come first, so that their pins are always among those shown: first those
-- with coordinates, then dungeons whose entrance is known
local function GetUsableSources(recipe, faction, data)
    local usable, dungeons, others = {}, {}, {}
    for _, source in ipairs(recipe.sources or {}) do
        if ns.IsForFaction(source, faction) then
            local list = source.x and usable or data.entrances[source.zone] and dungeons or others
            table.insert(list, source)
        end
    end
    tAppendAll(usable, dungeons)
    tAppendAll(usable, others)
    return usable
end

-- The map and coordinates to show for the source, or nil if it cannot be shown. In a dungeon,
-- this is the entrance.
local function GetPlace(source, data)
    local mapID, x, y
    if source.x then
        mapID, x, y = data.maps[source.zone], source.x, source.y
    elseif data.entrances[source.zone] then
        mapID, x, y = unpack(data.entrances[source.zone])
    end
    if mapID and C_Map.CanSetUserWaypointOnMap(mapID) then
        return mapID, x, y
    end
end

local function OnPinClick(self)
    -- The game does not let addons open the map in combat
    if InCombatLockdown() then
        UIErrorsFrame:AddExternalErrorMessage(ERR_NOT_IN_COMBAT)
        return
    end
    C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(self.mapID, self.x / 100, self.y / 100))
    PlaySound(SOUNDKIT.UI_MAP_WAYPOINT_CONTROL_CLICK)
    -- Not the global OpenWorldMap: that would run all of the map's code as part of this addon
    C_Map.OpenWorldMap(self.mapID)
end

local function OnPinEnter(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(self.isEntrance and L.SHOW_ENTRANCE_ON_MAP or L.SHOW_ON_MAP)
    GameTooltip:Show()
end

local function OnEnter(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip_SetTitle(GameTooltip, L.SOURCE)
    for _, source in ipairs(self.sources) do
        GameTooltip_AddHighlightLine(GameTooltip, FormatSource(source))
    end
    GameTooltip:Show()
end

local function CreateField(form)
    local frame = CreateFrame("Frame", nil, form)
    frame:SetWidth(WIDTH)
    -- Same font and place as Blizzard's "Reagents:" label
    frame.Label = frame:CreateFontString(nil, "BACKGROUND", "GameFontNormalSmall")
    frame.Label:SetPoint("TOPLEFT")
    frame.Label:SetText(L.SOURCE)
    frame.Blocks = {}
    frame.Pins = {}
    frame:SetScript("OnEnter", OnEnter)
    frame:SetScript("OnLeave", GameTooltip_Hide)
    return frame
end

-- Shows one text per block, with a small gap between them. The texts are created when
-- first needed, then reused. The blocks from firstSource on are moved to the right, to make
-- room for pins. Without pins, leave it out.
local function SetBlocks(frame, blocks, firstSource)
    local height = frame.Label:GetStringHeight()
    for i, text in ipairs(blocks) do
        local block = frame.Blocks[i]
        local gap = i == 1 and LABEL_GAP or BLOCK_GAP
        if not block then
            block = frame:CreateFontString(nil, "BACKGROUND", "GameFontHighlightSmall")
            block:SetJustifyH("LEFT")
            frame.Blocks[i] = block
        end
        -- Each block hangs from the one above, which may be further left
        local indent = firstSource and i >= firstSource and PIN_SIZE + PIN_GAP or 0
        local offset = i == firstSource and indent or 0
        block:SetPoint("TOPLEFT", frame.Blocks[i - 1] or frame.Label, "BOTTOMLEFT", offset, -gap)
        block:SetWidth(WIDTH - indent)
        block:SetText(text)
        block:Show()
        height = height + gap + block:GetStringHeight()
    end
    for i = #blocks + 1, #frame.Blocks do
        frame.Blocks[i]:Hide()
    end
    frame:SetHeight(height)
end

-- Shows a pin next to the block if its source can be shown on the map, and hides it otherwise
local function SetPin(frame, i, source, data)
    local pin = frame.Pins[i]
    local mapID, x, y
    if source then
        mapID, x, y = GetPlace(source, data)
    end
    if not mapID then
        if pin then
            pin:Hide()
        end
        return
    end
    if not pin then
        pin = CreateFrame("Button", nil, frame)
        pin:SetSize(PIN_SIZE, PIN_SIZE)
        pin:SetNormalAtlas(PIN_ATLAS)
        pin:SetHighlightAtlas(PIN_ATLAS, "ADD")
        pin:SetPoint("TOPRIGHT", frame.Blocks[i], "TOPLEFT", -PIN_GAP, 2)
        pin:SetScript("OnClick", OnPinClick)
        pin:SetScript("OnEnter", OnPinEnter)
        pin:SetScript("OnLeave", GameTooltip_Hide)
        frame.Pins[i] = pin
    end
    pin.mapID, pin.x, pin.y, pin.isEntrance = mapID, x, y, not source.x
    pin:Show()
end

local UpdateText

-- For example "Recipe: Transmute Elemental Fire (300)"
local function AddTeachingItems(lines, recipeID, recipe, data)
    for _, teachingItem in ipairs(recipe.items) do
        local itemID, skill = teachingItem[1], teachingItem[2]
        local item = Item:CreateFromItemID(itemID)
        if item:IsItemDataCached() then
            local name = item:GetItemQualityColor().color:WrapTextInColorCode(item:GetItemName())
            table.insert(lines, skill and L.TEACHING_ITEM:format(name, skill) or name)
        else
            -- Fill in the name when it arrives, unless another recipe is open by then
            item:ContinueOnItemLoad(function()
                if shownRecipeID == recipeID then
                    UpdateText(recipeID, recipe, data)
                end
            end)
        end
    end
end

-- The data is only passed on, never kept: it must be freed when the window closes
function UpdateText(recipeID, recipe, data)
    local faction, factionName = UnitFactionGroup("player")
    local sources = GetUsableSources(recipe, faction, data)
    local blocks = {}
    if recipe.items then
        local lines = {}
        AddTeachingItems(lines, recipeID, recipe, data)
        if #lines > 0 then -- empty while the item's name is still loading
            table.insert(blocks, table.concat(lines, "\n"))
        end
    end
    local firstSource = #blocks + 1
    local hasPins = false
    for i = 1, math.min(#sources, MAX_LINES) do
        table.insert(blocks, FormatSource(sources[i]))
        hasPins = hasPins or GetPlace(sources[i], data) ~= nil
    end
    if #sources > MAX_LINES then
        table.insert(blocks, L.SOURCE_MORE:format(#sources - MAX_LINES))
    elseif #sources == 0 then
        if recipe.sources then
            table.insert(blocks, L.SOURCE_UNKNOWN_FOR_FACTION:format(factionName))
        else
            table.insert(blocks, recipe.items and L.ITEM_SOURCE_UNKNOWN or UNKNOWN)
        end
    end

    field.sources = sources
    SetBlocks(field, blocks, hasPins and firstSource or nil)
    for i = 1, #field.Blocks do
        local index = i - firstSource + 1
        SetPin(field, i, index <= MAX_LINES and sources[index] or nil, data)
    end
    field:EnableMouse(#sources > MAX_LINES)
end

local function HideField()
    shownRecipeID = nil
    if field then
        field.sources = nil
        field:Hide()
    end
end

local function OnRecipeShown(form, recipeInfo)
    if not recipeInfo or recipeInfo.learned or form.isRecraft
        or ProfessionsUtil.IsCraftingMinimized() or not Professions.InLocalCraftingMode() then
        return HideField()
    end
    if shownRecipeID == recipeInfo.recipeID then
        return -- only a refresh: the text is already right
    end
    -- When the window opens, Blizzard shows the last recipe again before the profession is
    -- known. It draws the recipe once more when it is.
    local professionInfo = ProfessionsFrame.CraftingPage.professionInfo
    if not professionInfo then
        return HideField()
    end
    local data = ns.GetData(professionInfo)
    local recipe = data and data.recipes[recipeInfo.recipeID]
    if not recipe then
        return HideField()
    end

    field = field or CreateField(form)
    shownRecipeID = recipeInfo.recipeID
    UpdateText(shownRecipeID, recipe, data)
    local above = form.OptionalReagents:IsShown() and form.OptionalReagents or form.Reagents
    field:ClearAllPoints()
    field:SetPoint("TOPLEFT", above, "BOTTOMLEFT", 0, -20)
    field:Show()
end

EventUtil.ContinueOnAddOnLoaded("Blizzard_Professions", function()
    local craftingPage = ProfessionsFrame and ProfessionsFrame.CraftingPage
    local form = craftingPage and craftingPage.SchematicForm
    if form and form.Init and form.Reagents and form.OptionalReagents then
        hooksecurefunc(form, "Init", OnRecipeShown)
    end
end)
