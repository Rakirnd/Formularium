local _, ns = ...
local L = ns.L

-- The ranks of a profession that the character still lacks (Journeyman, Expert, Artisan), and the
-- specializations it can still learn, as rows at the top of the Unlearned section, and a view of the
-- selected one. Below, "rank" means either.
--
-- A rank is not a recipe, so Blizzard's recipe view cannot show it: it would ask the game for its
-- materials. While a rank is open, that view is empty, and ours takes its place.

local TITLES = { [150] = JOURNEYMAN, [225] = EXPERT, [300] = ARTISAN }
local ORDER = { 150, 225, 300 }

local WIDTH = 305 -- same as Blizzard's recipe description
local ICON_SIZE = 53 -- same as the icon of a recipe

local view         -- created when first needed, then reused
local openSpellID  -- the rank that is open. Only its ID, so that no data is kept.
local isRebuilding -- while Blizzard builds its list again and selects a recipe of its own choice

-- The missing ranks, lowest first, then the specializations. They look like recipes to Blizzard's
-- rows, with the rank added.
function ns.GetMissingRanks(data, skillLineID, professionInfo)
    local ranks = {}
    if data.ranks and professionInfo.maxSkillLevel > 0 then
        local professionName = C_TradeSkillUI.GetTradeSkillDisplayName(skillLineID)
        for _, maxSkill in ipairs(ORDER) do
            local rank = data.ranks[maxSkill]
            if rank and professionInfo.maxSkillLevel < maxSkill then
                table.insert(ranks, {
                    recipeID = rank.spell,
                    name = L.RANK_NAME:format(TITLES[maxSkill], professionName),
                    learned = false,
                    rank = rank,
                    maxSkill = maxSkill,
                    professionName = professionName,
                })
            end
        end
    end
    ns.AddMissingSpecializations(ranks, data)
    return ranks
end

local function OnIconEnter(self)
    if self.itemID then
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetItemByID(self.itemID)
        GameTooltip:Show()
    end
end

local function CreateView(form)
    local frame = CreateFrame("Frame", nil, form)
    frame:SetPoint("TOPLEFT", 28, -28) -- where Blizzard shows the icon of a recipe
    frame:SetWidth(WIDTH)

    frame.Icon = CreateFrame("Frame", nil, frame)
    frame.Icon:SetSize(ICON_SIZE, ICON_SIZE)
    frame.Icon:SetPoint("TOPLEFT")
    frame.Icon.Texture = frame.Icon:CreateTexture(nil, "ARTWORK")
    frame.Icon.Texture:SetAllPoints()
    frame.Icon:EnableMouse(true)
    frame.Icon:SetScript("OnEnter", OnIconEnter)
    frame.Icon:SetScript("OnLeave", GameTooltip_Hide)

    frame.Name = frame:CreateFontString(nil, "ARTWORK", "GameFontHighlightLarge")
    frame.Name:SetPoint("LEFT", frame.Icon, "RIGHT", 14, 0)
    frame.Name:SetWidth(WIDTH - ICON_SIZE - 14)
    frame.Name:SetJustifyH("LEFT")

    frame.Details = frame:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    frame.Details:SetPoint("TOPLEFT", frame.Icon, "BOTTOMLEFT", 0, -12)
    frame.Details:SetWidth(WIDTH)
    frame.Details:SetJustifyH("LEFT")
    frame.Details:SetSpacing(4)
    return frame
end

-- For example "Requires Engineering 125, level 20". Only a rank raises the maximum skill.
local function GetDetails(rankInfo)
    local rank = rankInfo.rank
    local needs = {}
    if rank.skill then
        table.insert(needs, ("%s %d"):format(rankInfo.professionName, rank.skill))
    end
    if rank.parent then
        table.insert(needs, ns.GetSpecializationName(rank.parent))
    end
    if rank.level then
        table.insert(needs, L.LEVEL:format(rank.level))
    end
    local lines = {}
    if rankInfo.maxSkill then
        table.insert(lines, L.RANK_MAX_SKILL:format(rankInfo.maxSkill))
    end
    if #needs > 0 then
        table.insert(lines, L.REQUIRES:format(table.concat(needs, ", ")))
    end
    return table.concat(lines, "\n")
end

local function HideView()
    if view then
        view:Hide()
    end
end

local function ShowView(form, rankInfo, data)
    view = view or CreateView(form)
    local rank = rankInfo.rank
    view.Icon.itemID = rank.book
    view.Icon.Texture:SetTexture(rank.book and C_Item.GetItemIconByID(rank.book) or C_Spell.GetSpellTexture(rank.spell))
    view.Name:SetText(rankInfo.name)
    -- The tooltip of a book says what it needs
    view.Details:SetText(rank.book and "" or GetDetails(rankInfo))
    view.Details:SetShown(not rank.book)
    view:SetHeight(ICON_SIZE)
    view:Show()
    ns.ShowSourceField(form, rank.spell, rank, data, rank.book and view.Icon or view.Details)
end

local function MarkRows(recipeList)
    recipeList.ScrollBox:ForEachFrame(function(row, node)
        local recipeInfo = node:GetData().recipeInfo
        if recipeInfo and recipeInfo.rank then
            row:SetSelected(recipeInfo.recipeID == openSpellID)
        end
    end)
end

local function OpenRank(craftingPage, rankInfo)
    local professionInfo = craftingPage.professionInfo
    local data = professionInfo and ns.GetData(professionInfo)
    if not data then
        return
    end
    local form = craftingPage.SchematicForm
    openSpellID = rankInfo.recipeID
    -- The same steps as Blizzard's SelectRecipe, but with no recipe. This also hides "Create".
    craftingPage.RecipeList:ClearSelectedRecipe()
    form.Details:CancelAllAnims()
    form:ClearTransaction()
    form:Init(nil)
    craftingPage.GuildFrame:Clear()
    craftingPage:ValidateControls()
    ShowView(form, rankInfo, data)
    MarkRows(craftingPage.RecipeList)
end

function ns.CloseRank()
    openSpellID, isRebuilding = nil, nil
    HideView()
end

-- Called when the section is complete. Blizzard has selected a recipe while building its list, so
-- this brings back the rank that was open. A rank that was learned meanwhile, or a recipe opened
-- by a link, gives way to it.
function ns.RestoreRank(craftingPage, ranks, openedByLink)
    if openedByLink and isRebuilding then
        ns.CloseRank()
    end
    isRebuilding = nil
    if not openSpellID then
        return
    end
    for _, rankInfo in ipairs(ranks) do
        if rankInfo.recipeID == openSpellID then
            if not (view and view:IsShown()) then
                OpenRank(craftingPage, rankInfo)
            end
            return
        end
    end
    ns.CloseRank()
end

EventUtil.ContinueOnAddOnLoaded("Blizzard_Professions", function()
    local craftingPage = ProfessionsFrame and ProfessionsFrame.CraftingPage
    local recipeList = craftingPage and craftingPage.RecipeList
    local form = craftingPage and craftingPage.SchematicForm
    if not (recipeList and form and form.Init and form.ClearTransaction and craftingPage.ValidateControls
        and recipeList.ClearSelectedRecipe and recipeList.ProfessionChanged) then
        ns.GetMissingRanks = function() return {} end -- the window has changed: leave the ranks out
        return
    end

    local function OnClick(row, buttonName)
        if buttonName == "LeftButton" then
            PlaySound(SOUNDKIT.UI_90_BLACKSMITHING_TREEITEMCLICK)
            OpenRank(craftingPage, row:GetElementData():GetData().recipeInfo)
        end
    end

    -- Blizzard sets the click of a row each time it uses one, and calls this afterwards. So ours
    -- never stays on a row that shows a recipe.
    recipeList.ScrollBox:RegisterCallback(ScrollBoxListMixin.Event.OnInitializedFrame, function(_, row, node)
        local recipeInfo = node:GetData().recipeInfo
        if recipeInfo and recipeInfo.rank then
            row:SetScript("OnClick", OnClick)
            row:SetSelected(recipeInfo.recipeID == openSpellID)
        end
    end, L)

    hooksecurefunc(recipeList, "ProfessionChanged", ns.CloseRank)
    recipeList.ScrollBox:RegisterCallback(ScrollBoxListMixin.Event.OnDataProviderReassigned, function()
        isRebuilding = true
    end, L)

    -- Whatever Blizzard shows takes the place of the rank: for good if the player selected a recipe
    hooksecurefunc(form, "Init", function(_, recipeInfo)
        HideView()
        if recipeInfo and not isRebuilding and openSpellID then
            openSpellID = nil
            MarkRows(recipeList)
        end
    end)
    craftingPage:HookScript("OnHide", ns.CloseRank)
end)
