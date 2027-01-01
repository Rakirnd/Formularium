local _, ns = ...
local L = ns.L

-- Adds a "Source" field below the materials of an unlearned recipe, with a map pin next to each
-- source whose place is known.

local MAX_LINES = 3 -- sources shown at once. The tooltip lists all of them.
local MAX_TRAINERS = 5 -- in the tooltip of a pin
local TYPE_ORDER = { trainer = 1, vendor = 2, quest = 3 }
local OTHER_TYPES = 4 -- after those
local WIDTH = 305   -- same as Blizzard's recipe description
local LABEL_GAP = 6
local BLOCK_GAP = 5 -- between the teaching item and each source

local PIN_SIZE = 16
local PIN_GAP = 3   -- between a pin and its text
local PIN_ATLAS = "waypoint-mappin-minimap-untracked"

-- In money, or in the items or currency that the vendor wants. Nil if the game does not know them.
-- The name of an item can arrive late: until then, only its icon is shown.
local function FormatPrice(source)
    if source.priceItem then
        local icon = C_Item.GetItemIconByID(source.priceItem)
        local name = C_Item.GetItemNameByID(source.priceItem)
        return icon and FormattingUtil.GetCostString(icon, source.price) .. (name and " " .. name or "")
    end
    if not source.currency then
        return GetMoneyString(source.price)
    end
    local info = C_CurrencyInfo.GetCurrencyInfo(source.currency)
    return info and GetCurrencyString(source.currency, source.price) .. " " .. info.name
end

local field -- created when first needed, then reused
local shownRecipeID

-- For example "Vendor: Balai Lok'Wein, Dustwallow Marsh (36.6, 30.6), 47s 64c"
local function FormatSource(source)
    local label = L.SOURCE_TYPES[source.type]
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
        table.insert(parts, FormatPrice(source)) -- adds nothing if it is nil
    end
    if source.minLevel then
        table.insert(parts, source.minLevel == source.maxLevel and L.DROP_LEVEL:format(source.minLevel)
            or L.DROP_LEVELS:format(source.minLevel, source.maxLevel))
    end
    if source.requires then
        -- At the start of the line if nothing else is known: "Requires Lunar Festival"
        local text = (label or #parts > 0) and L.SOURCE_REQUIRES or L.REQUIRES
        table.insert(parts, text:format(source.requires))
    end
    local details = table.concat(parts, ", ")
    if not label then
        return details ~= "" and details or UNKNOWN
    end
    return details ~= "" and label .. ": " .. details or label
end

-- By type: trainers, vendors, quests, then all others. Within a type, those with coordinates or
-- known trainers come first, then zones and dungeons whose entrance is known, so that pins are not
-- pushed out.
local function GetUsableSources(recipe, faction, data)
    local groups = {}
    for _, source in ipairs(recipe.sources or {}) do
        if ns.IsForFaction(source, faction) then
            local hasPlace = source.x or source.teachers and ns.HasTrainer(data, source.teachers, faction)
            local place = hasPlace and 1 or (source.type == "zone" or data.entrances[source.zone]) and 2 or 3
            local order = ((TYPE_ORDER[source.type] or OTHER_TYPES) - 1) * 3 + place
            groups[order] = groups[order] or {}
            table.insert(groups[order], source)
        end
    end
    local usable = {}
    for order = 1, OTHER_TYPES * 3 do
        if groups[order] then
            tAppendAll(usable, groups[order])
        end
    end
    return usable
end

-- The trainers who teach the shown recipe, nearest first. Worked out only when the pin is used,
-- because the player moves. The data is still loaded: the pin is only visible with the window open.
local function GetPinTrainers(pin)
    local professionInfo = ProfessionsFrame.CraftingPage.professionInfo
    local data = professionInfo and ns.GetData(professionInfo)
    if not data or not data.teachers then
        return {}
    end
    return ns.GetTrainers(data, pin.teachers, (UnitFactionGroup("player")))
end

local function OnPinClick(self)
    -- The game does not let addons open the map in combat
    if InCombatLockdown() then
        UIErrorsFrame:AddExternalErrorMessage(ERR_NOT_IN_COMBAT)
        return
    end
    local place = self
    if self.teachers then
        place = GetPinTrainers(self)[1]
        if not place then
            return
        end
    end
    if place.x then -- a zone drop has no point: then only the map opens
        C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(place.mapID, place.x / 100, place.y / 100))
        PlaySound(SOUNDKIT.UI_MAP_WAYPOINT_CONTROL_CLICK)
    end
    -- Not the global OpenWorldMap: that would run all of the map's code as part of this addon
    C_Map.OpenWorldMap(place.mapID)
end

local function OnPinEnter(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    if self.teachers then
        GameTooltip_SetTitle(GameTooltip, L.SHOW_TRAINER_ON_MAP)
        local trainers = GetPinTrainers(self)
        for i = 1, math.min(#trainers, MAX_TRAINERS) do
            local line = ("%s, %s"):format(trainers[i].name, trainers[i].zone)
            -- The first one is where the pin goes
            if i == 1 then
                GameTooltip_AddHighlightLine(GameTooltip, line)
            else
                GameTooltip_AddDisabledLine(GameTooltip, line)
            end
        end
        if #trainers > MAX_TRAINERS then
            GameTooltip_AddDisabledLine(GameTooltip, L.SOURCE_MORE:format(#trainers - MAX_TRAINERS))
        end
    else
        GameTooltip:SetText(not self.x and L.SHOW_ZONE_ON_MAP or self.isEntrance and L.SHOW_ENTRANCE_ON_MAP
            or L.SHOW_ON_MAP)
    end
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

-- Whether the source gets a pin
local function HasPlace(source, faction, data)
    if source.teachers then
        return ns.HasTrainer(data, source.teachers, faction)
    end
    if source.type == "zone" then
        return data.maps[source.zone] ~= nil
    end
    return ns.FindPlace(data, source.zone, source.x, source.y) ~= nil
end

-- Shows a pin next to the block if its source can be shown on the map, and hides it otherwise
local function SetPin(frame, i, source, faction, data)
    local pin = frame.Pins[i]
    if not source or not HasPlace(source, faction, data) then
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
    pin.teachers = source.teachers -- only the number of the group, so that no data is kept
    if source.type == "zone" then
        pin.mapID, pin.x, pin.y = data.maps[source.zone], nil, nil
    elseif not source.teachers then
        pin.mapID, pin.x, pin.y = ns.FindPlace(data, source.zone, source.x, source.y)
        pin.isEntrance = not source.x
    end
    pin:Show()
end

local UpdateText

-- For example "Recipe: Transmute Elemental Fire (300)", and below it "Binds when picked up" if other
-- players cannot sell it
local function AddTeachingItems(lines, recipeID, recipe, data)
    for _, teachingItem in ipairs(recipe.items) do
        local itemID, skill = teachingItem[1], teachingItem[2]
        local item = Item:CreateFromItemID(itemID)
        if item:IsItemDataCached() then
            local name = item:GetItemQualityColor().color:WrapTextInColorCode(item:GetItemName())
            table.insert(lines, skill and L.TEACHING_ITEM:format(name, skill) or name)
            if select(14, C_Item.GetItemInfo(itemID)) == Enum.ItemBind.OnAcquire then
                table.insert(lines, ITEM_BIND_ON_PICKUP) -- the game's own text, as in the item's tooltip
            end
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
    for i = 1, math.min(#sources, MAX_LINES) do
        local priceItem = sources[i].priceItem
        if priceItem and not C_Item.IsItemDataCachedByID(priceItem) then
            Item:CreateFromItemID(priceItem):ContinueOnItemLoad(function()
                if shownRecipeID == recipeID then
                    UpdateText(recipeID, recipe, data)
                end
            end)
            break -- one refresh is enough: a vendor's prices are all in the same item
        end
    end
    local firstSource = #blocks + 1
    local hasPins = false
    for i = 1, math.min(#sources, MAX_LINES) do
        table.insert(blocks, FormatSource(sources[i]))
        hasPins = hasPins or HasPlace(sources[i], faction, data)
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
        SetPin(field, i, index <= MAX_LINES and sources[index] or nil, faction, data)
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

-- Shows the sources of a recipe or rank below the given frame. The ID tells it from others.
function ns.ShowSourceField(form, id, recipe, data, above)
    field = field or CreateField(form)
    shownRecipeID = id
    UpdateText(id, recipe, data)
    field:ClearAllPoints()
    field:SetPoint("TOPLEFT", above, "BOTTOMLEFT", 0, -20)
    field:Show()
end

-- Hides "Optional Target: Select Item to Enchant", which is of no use until the recipe is learned.
-- Nothing has to be undone: Blizzard's Init hides the part and shows it again where it is needed.
local function HideEnchantTarget(form, recipeInfo)
    if recipeInfo and not recipeInfo.learned and not form.isRecraft and Professions.InLocalCraftingMode()
        and form.enchantSlot and form.enchantSlot:IsShown() then
        form.OptionalReagents:Hide()
    end
end

local function OnRecipeShown(form, recipeInfo)
    HideEnchantTarget(form, recipeInfo) -- at every refresh, because Blizzard shows it again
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

    local above = form.OptionalReagents:IsShown() and form.OptionalReagents or form.Reagents
    ns.ShowSourceField(form, recipeInfo.recipeID, recipe, data, above)
end

EventUtil.ContinueOnAddOnLoaded("Blizzard_Professions", function()
    local craftingPage = ProfessionsFrame and ProfessionsFrame.CraftingPage
    local form = craftingPage and craftingPage.SchematicForm
    if form and form.Init and form.Reagents and form.OptionalReagents then
        hooksecurefunc(form, "Init", OnRecipeShown)
    end
end)
