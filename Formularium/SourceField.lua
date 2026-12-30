local _, ns = ...
local L = ns.L

-- Adds a "Source" field below the materials of an unlearned recipe.

local MAX_LINES = 3 -- sources shown at once. The tooltip lists all of them.
local WIDTH = 305   -- same as Blizzard's recipe description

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

local function GetUsableSources(recipe, faction)
    local usable = {}
    for _, source in ipairs(recipe.sources or {}) do
        if ns.IsForFaction(source, faction) then
            table.insert(usable, source)
        end
    end
    return usable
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
    frame.Text = frame:CreateFontString(nil, "BACKGROUND", "GameFontHighlightSmall")
    frame.Text:SetPoint("TOPLEFT", frame.Label, "BOTTOMLEFT", 0, -6)
    frame.Text:SetWidth(WIDTH)
    frame.Text:SetJustifyH("LEFT")
    frame:SetScript("OnEnter", OnEnter)
    frame:SetScript("OnLeave", GameTooltip_Hide)
    return frame
end

local UpdateText

local function AddTeachingItems(lines, recipeID, recipe, skillLineID)
    for _, teachingItem in ipairs(recipe.items) do
        local itemID, skill = teachingItem[1], teachingItem[2]
        local item = Item:CreateFromItemID(itemID)
        if item:IsItemDataCached() then
            table.insert(lines, item:GetItemQualityColor().color:WrapTextInColorCode(item:GetItemName()))
        else
            -- Fill in the name when it arrives, unless another recipe is open by then
            item:ContinueOnItemLoad(function()
                if shownRecipeID == recipeID then
                    UpdateText(recipeID, recipe, skillLineID)
                end
            end)
        end
        if skill then
            table.insert(lines, L.REQUIRES_SKILL:format(C_TradeSkillUI.GetTradeSkillDisplayName(skillLineID), skill))
        end
    end
end

function UpdateText(recipeID, recipe, skillLineID)
    local faction, factionName = UnitFactionGroup("player")
    local sources = GetUsableSources(recipe, faction)
    local lines = {}
    if recipe.items then
        AddTeachingItems(lines, recipeID, recipe, skillLineID)
    end
    for i = 1, math.min(#sources, MAX_LINES) do
        table.insert(lines, FormatSource(sources[i]))
    end
    if #sources > MAX_LINES then
        table.insert(lines, L.SOURCE_MORE:format(#sources - MAX_LINES))
    elseif #sources == 0 then
        if recipe.sources then
            table.insert(lines, L.SOURCE_UNKNOWN_FOR_FACTION:format(factionName))
        else
            table.insert(lines, recipe.items and L.ITEM_SOURCE_UNKNOWN or UNKNOWN)
        end
    end

    field.sources = sources
    field.Text:SetText(table.concat(lines, "\n"))
    field:SetHeight(field.Label:GetStringHeight() + 6 + field.Text:GetStringHeight())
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
    local data, skillLineID = ns.GetData(professionInfo)
    local recipe = data and data.recipes[recipeInfo.recipeID]
    if not recipe then
        return HideField()
    end

    field = field or CreateField(form)
    shownRecipeID = recipeInfo.recipeID
    UpdateText(shownRecipeID, recipe, skillLineID)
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
