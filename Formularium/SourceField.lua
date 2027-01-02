local _, ns = ...
local L = ns.L

-- Adds a "Source" field below the materials of an unlearned recipe, with a map pin next to each
-- source whose place is known. Below the sources follows a "Requires" section, if a reputation is needed.

local MAX_LINES = 3 -- sources shown at once. The tooltip lists all of them.
local MAX_PLACES = 5 -- in the tooltip of a pin
local TYPE_ORDER = { trainer = 1, vendor = 2, quest = 3 }
local OTHER_TYPES = 4 -- after those
local WIDTH = 305   -- same as Blizzard's recipe description
local SECTION_GAP = 20 -- above "Source"
local REQUIRES_GAP = 10 -- above "Requires". Small, because the window has little room.
local LABEL_GAP = 6
local BLOCK_GAP = 5 -- between the teaching item and each source

-- "item" or "currency", its ID, the amount and the icon. The icon is about as high as the text: the one of
-- FormattingUtil.GetCostString is higher, and touches the row above. Its border is cut off.
local PRICE_LINK = "|H%s:%d|h%s |T%d:12:12:0:0:64:64:5:59:5:59|t|h"

local ITEM_LINK = "|Hitem:%d|h%s|h" -- the teaching item: its ID and name

-- Whether the teaching item can be sold on the auction house. The icons are our own, drawn by
-- tools/draw-icons.py. The links have no ID, only a tooltip.
local SELLABLE_ICON = "|Hsellable|h|TInterface\\AddOns\\Formularium\\Icons\\Sellable:16:16|t|h"
local NOT_SELLABLE_ICON = "|Hnotsellable|h|TInterface\\AddOns\\Formularium\\Icons\\NotSellable:16:16|t|h"
local SELLABLE_BINDS = { [Enum.ItemBind.None] = true, [Enum.ItemBind.OnEquip] = true, [Enum.ItemBind.OnUse] = true }

local PIN_SIZE = 16
local PIN_GAP = 3   -- between a pin and its text
local PIN_ATLAS = "waypoint-mappin-minimap-untracked"

-- In money, or in the items or currency that the vendor wants. Nil if the game does not know them.
-- Items and currencies are links, so that the mouse can show what they are. Their name is only added where
-- the mouse cannot go: in a tooltip.
local function FormatPrice(source, withName)
    if source.priceItem then
        local icon = C_Item.GetItemIconByID(source.priceItem)
        local name = C_Item.GetItemNameByID(source.priceItem)
        return icon and PRICE_LINK:format("item", source.priceItem, BreakUpLargeNumbers(source.price), icon)
            .. (withName and name and " " .. name or "")
    end
    if not source.currency then
        return GetMoneyString(source.price)
    end
    local info = C_CurrencyInfo.GetCurrencyInfo(source.currency)
    return info and PRICE_LINK:format("currency", source.currency, BreakUpLargeNumbers(source.price), info.iconFileID)
        .. (withName and " " .. info.name or "")
end

-- The first vendor, if all vendors ask for the same price. Otherwise nil: also if a price is unknown.
local function GetPriceForAll(sources)
    local first
    for _, source in ipairs(sources) do
        if source.type == "vendor" then
            first = first or source
            if not source.price or source.price ~= first.price or source.currency ~= first.currency
                or source.priceItem ~= first.priceItem then
                return nil
            end
        end
    end
    return first
end

local field -- created when first needed, then reused
local shownRecipeID

-- For example "Vendor: Balai Lok'Wein, Dustwallow Marsh (36.6, 30.6), 47s 64c". Without the place, if the
-- pin's tooltip shows it, and without the price, if it is shown next to the teaching item.
local function FormatSource(source, withoutPlace, withoutPrice, inTooltip)
    local label = L.SOURCE_TYPES[source.type]
    local parts = {}
    if source.name then
        table.insert(parts, source.name)
    end
    local zone = not withoutPlace and source.zone
    local coordinates = not withoutPlace and not inTooltip and source.x and ("(%.1f, %.1f)"):format(source.x, source.y)
    if zone then
        table.insert(parts, coordinates and zone .. " " .. coordinates or zone)
    elseif coordinates then
        table.insert(parts, coordinates)
    end
    if source.price and not withoutPrice then
        table.insert(parts, FormatPrice(source, inTooltip)) -- adds nothing if it is nil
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

-- Whether the source gets a pin
local function HasPlace(source, faction, data)
    if source.isMerged then
        return true
    end
    if source.teachers then
        return ns.HasTrainer(data, source.teachers, faction)
    end
    if source.type == "zone" then
        return data.maps[source.zone] ~= nil
    end
    return ns.FindPlace(data, source.zone, source.x, source.y) ~= nil
end

-- Puts several vendors, or several trainers known by name, together into one source without a name, if it
-- does not matter which one the player visits. So they stay separate if their prices or requirements
-- differ, or if one has no place. Returns the sources, and those that were put together.
local function MergeSources(sources, sourceType, faction, data)
    local first
    local merged, group = {}, {}
    for _, source in ipairs(sources) do
        if source.type ~= sourceType then
            table.insert(merged, source)
        else
            if not first then
                first = source
                table.insert(merged, { type = sourceType, isMerged = true, price = first.price,
                    currency = first.currency, priceItem = first.priceItem, requires = first.requires })
            end
            if source.price ~= first.price or source.currency ~= first.currency
                or source.priceItem ~= first.priceItem or source.requires ~= first.requires
                or source.teachers or not HasPlace(source, faction, data) then
                return sources
            end
            table.insert(group, source)
        end
    end
    if #group < 2 then
        return sources
    end
    return merged, group
end

-- The trainers or vendors of the shown recipe, nearest first. Worked out only when the pin is used,
-- because the player moves. The data is still loaded: the pin is only visible with the window open.
local function GetPinPlaces(pin)
    local professionInfo = ProfessionsFrame.CraftingPage.professionInfo
    local data = professionInfo and ns.GetData(professionInfo)
    if not data then
        return {}
    end
    if pin.isMerged then
        return ns.GetPlaces(data, field.merged[pin.type] or {})
    end
    return data.teachers and ns.GetTrainers(data, pin.teachers, (UnitFactionGroup("player"))) or {}
end

local function OnPinClick(self)
    -- The game does not let addons open the map in combat
    if InCombatLockdown() then
        UIErrorsFrame:AddExternalErrorMessage(ERR_NOT_IN_COMBAT)
        return
    end
    local place = self
    if self.teachers or self.isMerged then
        place = GetPinPlaces(self)[1]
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
    -- "false" keeps each line in one piece: the tooltip gets as wide as the longest one
    GameTooltip_SetTitle(GameTooltip, L.SHOW_ON_MAP, NORMAL_FONT_COLOR, false)
    if self.teachers or self.isMerged then
        local places = GetPinPlaces(self)
        for i = 1, math.min(#places, MAX_PLACES) do
            local line = ("%s, %s"):format(places[i].name, places[i].zone)
            -- The first one is where the pin goes
            if i == 1 then
                GameTooltip_AddHighlightLine(GameTooltip, line, false)
            else
                GameTooltip_AddDisabledLine(GameTooltip, line, false)
            end
        end
        if #places > MAX_PLACES then
            GameTooltip_AddDisabledLine(GameTooltip, L.SOURCE_MORE:format(#places - MAX_PLACES))
        end
    else
        -- The zone, or the dungeon and the zone of its entrance: "Gnomeregan, Dun Morogh"
        local map = self.x and self.isEntrance and C_Map.GetMapInfo(self.mapID)
        GameTooltip_AddHighlightLine(GameTooltip, map and self.place .. ", " .. map.name or self.place, false)
    end
    GameTooltip:Show()
end

local function OnEnter(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip_SetTitle(GameTooltip, L.SOURCE)
    for _, source in ipairs(self.sources) do
        GameTooltip_AddHighlightLine(GameTooltip, FormatSource(source, false, false, true))
    end
    GameTooltip:Show()
end

-- The tooltip of a link: the game's own one for an item or currency, or whether the recipe can be sold.
-- Placed as in Blizzard's own recipe window.
local function OnLinkEnter(self, link, _, region, left, bottom, width)
    local kind, id = link:match("^(%a+):?(%d*)")
    GameTooltip:SetOwner(self, "ANCHOR_PRESERVE")
    GameTooltip:ClearAllPoints()
    GameTooltip:SetPoint("BOTTOMLEFT", region, "TOPLEFT", left + width, bottom)
    if kind == "item" then
        GameTooltip:SetItemByID(tonumber(id))
    elseif kind == "currency" then
        GameTooltip:SetCurrencyByID(tonumber(id))
    else
        GameTooltip:SetText(kind == "sellable" and L.SELLABLE or L.NOT_SELLABLE)
    end
    GameTooltip:Show()
end

-- Shift-click puts an item or currency into the chat, and Ctrl-click opens the dressing room, as
-- everywhere in the game
local function OnLinkClick(_, link, _, button)
    if button ~= "LeftButton" then
        return
    end
    local kind, id = link:match("^(%a+):?(%d*)")
    if kind == "item" then
        HandleModifiedItemClick((select(2, C_Item.GetItemInfo(tonumber(id)))))
    elseif kind == "currency" then
        HandleModifiedItemClick(C_CurrencyInfo.GetCurrencyLink(tonumber(id)))
    end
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
    frame.merged = {} -- by type: the vendors or trainers that are shown as one source
    frame:SetScript("OnEnter", OnEnter)
    frame:SetScript("OnLeave", GameTooltip_Hide)
    frame:SetHyperlinksEnabled(true)
    frame:SetScript("OnHyperlinkEnter", OnLinkEnter)
    frame:SetScript("OnHyperlinkLeave", GameTooltip_Hide)
    frame:SetScript("OnHyperlinkClick", OnLinkClick)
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

-- Shows the reputations in a section of their own below the blocks, one per line, or hides it if there
-- are none. The texts are created when first needed, then reused.
local function SetRequirements(frame, reputations)
    if not reputations then
        if frame.RequiresLabel then
            frame.RequiresLabel:Hide()
            frame.Requirements:Hide()
        end
        return
    end
    if not frame.RequiresLabel then
        frame.RequiresLabel = frame:CreateFontString(nil, "BACKGROUND", "GameFontNormalSmall")
        frame.RequiresLabel:SetText(L.REPUTATIONS)
        frame.Requirements = frame:CreateFontString(nil, "BACKGROUND", "GameFontHighlightSmall")
        frame.Requirements:SetJustifyH("LEFT")
        frame.Requirements:SetWidth(WIDTH)
        frame.Requirements:SetPoint("TOPLEFT", frame.RequiresLabel, "BOTTOMLEFT", 0, -LABEL_GAP)
    end
    local top = frame:GetHeight() + REQUIRES_GAP -- SetBlocks has just set the height
    frame.RequiresLabel:SetPoint("TOPLEFT", 0, -top)
    frame.Requirements:SetText(table.concat(reputations, "\n"))
    frame.RequiresLabel:Show()
    frame.Requirements:Show()
    frame:SetHeight(top + frame.RequiresLabel:GetStringHeight() + LABEL_GAP + frame.Requirements:GetStringHeight())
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
    pin.place = source.zone
    pin.type, pin.isMerged = source.type, source.isMerged
    pin.teachers = source.teachers -- only the number of the group, so that no data is kept
    if source.type == "zone" then
        pin.mapID, pin.x, pin.y = data.maps[source.zone], nil, nil
    elseif not source.teachers and not source.isMerged then
        pin.mapID, pin.x, pin.y = ns.FindPlace(data, source.zone, source.x, source.y)
        pin.isEntrance = not source.x
    end
    pin:Show()
end

local UpdateText

-- For example "Recipe: Transmute Elemental Fire (300)", followed by the price if there is one for all
-- vendors. An icon before it tells whether it can be sold on the auction house.
local function AddTeachingItems(lines, recipeID, recipe, data, price)
    for _, teachingItem in ipairs(recipe.items) do
        local itemID, skill = teachingItem[1], teachingItem[2]
        local item = Item:CreateFromItemID(itemID)
        if item:IsItemDataCached() then
            local name = item:GetItemQualityColor().color:WrapTextInColorCode(item:GetItemName())
            name = ITEM_LINK:format(itemID, name)
            local line = skill and L.TEACHING_ITEM:format(name, skill) or name
            line = price and line .. ", " .. price or line
            local bind = select(14, C_Item.GetItemInfo(itemID))
            table.insert(lines, (SELLABLE_BINDS[bind] and SELLABLE_ICON or NOT_SELLABLE_ICON) .. " " .. line)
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
    local priceIsShown
    if recipe.items then
        local lines = {}
        -- With several items it is not clear which one a vendor sells, so their prices stay with the vendors
        local priced = #recipe.items == 1 and GetPriceForAll(sources)
        local price = priced and FormatPrice(priced)
        AddTeachingItems(lines, recipeID, recipe, data, price)
        if #lines > 0 then -- empty while the item's name is still loading
            priceIsShown = price
            table.insert(blocks, table.concat(lines, "\n"))
        end
    end
    for _, source in ipairs(sources) do
        if source.priceItem then
            C_Item.RequestLoadItemDataByID(source.priceItem) -- so that its name is there for the tooltips
        end
    end
    field.sources = sources -- each vendor on its own, for the tooltip
    sources, field.merged.vendor = MergeSources(sources, "vendor", faction, data)
    sources, field.merged.trainer = MergeSources(sources, "trainer", faction, data)
    local firstSource = #blocks + 1
    local hasPins = false
    for i = 1, math.min(#sources, MAX_LINES) do
        local hasPlace = HasPlace(sources[i], faction, data)
        -- A source without a name is only known by its zone, so that one stays
        table.insert(blocks, FormatSource(sources[i], hasPlace and sources[i].name,
            priceIsShown and sources[i].type == "vendor"))
        hasPins = hasPins or hasPlace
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

    SetBlocks(field, blocks, hasPins and firstSource or nil)
    SetRequirements(field, recipe.reputations)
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
        wipe(field.merged)
        field:Hide()
    end
end

-- Shows the sources of a recipe or rank below the given frame. The ID tells it from others.
function ns.ShowSourceField(form, id, recipe, data, above)
    field = field or CreateField(form)
    shownRecipeID = id
    UpdateText(id, recipe, data)
    field:ClearAllPoints()
    field:SetPoint("TOPLEFT", above, "BOTTOMLEFT", 0, -SECTION_GAP)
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
