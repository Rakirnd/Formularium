local _, ns = ...

-- Adds an "Unlearned" header, with the recipes the character lacks, to the bottom of the
-- recipe list in the professions window. Blizzard's list draws, selects and opens these rows
-- like its own.
--
-- Blizzard rebuilds its list on every refresh, which is often, and without this section. So
-- the rows are built once and attached again each time, together with what a rebuild loses:
-- the highlight and the scroll position.

-- Blizzard sorts the top level by group. Its groups are 1 to 4, so this one comes last.
local GROUP = 100
-- The window remembers collapsed headers by category ID. Real IDs are numbers.
local HEADER_ID = "Formularium"
local RANKS_ID = "FormulariumRanks"
-- Seconds for which the data is kept after closing. Building it for every opening would leave
-- a lot of garbage behind when the window is opened often.
local KEEP_TIME = 60

local unlearned    -- recipeInfo of every unlearned recipe of the open profession, .ranks and .needed
local unlearnedKey -- the profession, skill levels and specializations it was made for
local section      -- the rows in use: { unlearned, searchText, header }. No header = no rows.
local collapsed = {} -- by category ID, for the session
local scrollOffset
local lastSearchText

-- Same order as Blizzard's list
local function CompareRecipes(a, b)
    if a.maxTrivialLevel ~= b.maxTrivialLevel then
        return a.maxTrivialLevel > b.maxTrivialLevel
    end
    if a.itemLevel ~= b.itemLevel then
        return a.itemLevel > b.itemLevel
    end
    return strcmputf8i(a.name, b.name) < 0
end

-- Specializations before the game's own categories. Theirs have the negative spell ID as category ID.
local function CompareCategories(a, b)
    if a.isSpecialization ~= b.isSpecialization then
        return a.isSpecialization == true
    end
    if a.uiOrder ~= b.uiOrder then
        return a.uiOrder < b.uiOrder
    end
    return strcmputf8i(a.name, b.name) < 0
end

-- The same table is returned until something in it can have changed
local function GetUnlearned(data, skillLineID, professionInfo)
    local key = (skillLineID * 1000 + professionInfo.skillLevel) * 1000 + professionInfo.maxSkillLevel
    key = key * 1000 + ns.UpdateSpecializations(data)
    if unlearnedKey ~= key then
        local needed = ns.GetNeededSpecializations(data)
        unlearned = { ranks = ns.GetMissingRanks(data, skillLineID, professionInfo), needed = needed }
        unlearnedKey = key
        local faction = UnitFactionGroup("player")
        for recipeID, recipe in pairs(data.recipes) do
            -- "false" means that it needs a specialization which is closed to the character
            local isOpen = ns.IsForFaction(recipe, faction) and not (needed and needed[recipeID] == false)
            local recipeInfo = isOpen and C_TradeSkillUI.GetRecipeInfo(recipeID)
            if recipeInfo and not recipeInfo.learned then
                table.insert(unlearned, recipeInfo)
                if recipeInfo.name == "" then
                    unlearnedKey = nil -- not loaded yet: look again at the next refresh
                end
            end
        end
        table.sort(unlearned, CompareRecipes)
    end
    return unlearned
end

local function RememberCollapsed()
    if section and section.header and not section.searchText then
        collapsed[HEADER_ID] = section.header:IsCollapsed()
        for _, node in ipairs(section.header:GetNodes()) do
            collapsed[node:GetData().categoryInfo.categoryID] = node:IsCollapsed()
        end
    end
end

-- Blizzard's rows each hold a copy of every tree function, about 2.5 KB per row. Ours look the
-- functions up in one shared row instead, and are the same in every other way.
local function CreateRow(rowMetatable, parent, data)
    local row = setmetatable({ nodes = {}, dataProvider = parent.dataProvider, parent = parent, data = data }, rowMetatable)
    table.insert(parent.nodes, row)
    return row
end

-- Returns the header with all rows beneath it, or nil if nothing matches
local function BuildHeader(recipes, searchText)
    local matches = searchText and ns.CreateSearchFilter(searchText)
    local categories, byID, count = {}, {}, 0
    for _, recipeInfo in ipairs(recipes) do
        if not matches or matches(recipeInfo) then
            local spell = recipes.needed and recipes.needed[recipeInfo.recipeID]
            local categoryID = spell and -spell or recipeInfo.categoryID
            local category = byID[categoryID]
            if category == nil then
                local categoryInfo
                if spell then
                    categoryInfo = {
                        categoryID = categoryID,
                        name = ns.GetSpecializationName(spell),
                        uiOrder = 0,
                        isSpecialization = true,
                    }
                else
                    categoryInfo = C_TradeSkillUI.GetCategoryInfo(categoryID)
                end
                category = categoryInfo and { info = categoryInfo, recipes = {} } or false
                byID[categoryID] = category
                if category then
                    categoryInfo.unlearned = true
                    table.insert(categories, category)
                end
            end
            if category then
                table.insert(category.recipes, recipeInfo)
                count = count + 1
            end
        end
    end
    local ranks = {}
    for _, rankInfo in ipairs(recipes.ranks) do
        if not matches or matches(rankInfo) then
            table.insert(ranks, rankInfo)
        end
    end
    count = count + #ranks
    if count == 0 then
        return nil
    end
    table.sort(categories, function(a, b)
        return CompareCategories(a.info, b.info)
    end)
    if #ranks > 0 then
        local ranksInfo = { categoryID = RANKS_ID, name = SKILLS, unlearned = true }
        table.insert(categories, 1, { info = ranksInfo, recipes = ranks })
    end

    -- Built in a tree of its own: every row added to a list on screen redraws all of it
    local root = CreateTreeDataProvider():GetRootNode()
    local rowMetatable = { __index = root }

    -- Search results start expanded, so that no match is hidden. Outside a search, headers
    -- stay as the player left them.
    local function InsertCategory(parent, categoryInfo)
        local node = CreateRow(rowMetatable, parent, { group = GROUP, categoryInfo = categoryInfo })
        node.collapsed = not searchText and collapsed[categoryInfo.categoryID]
        return node
    end
    local header = InsertCategory(root, {
        categoryID = HEADER_ID,
        name = ("%s (%d)"):format(PROFESSIONS_CATEGORY_UNLEARNED, count),
        uiOrder = 0,
        unlearned = true,
    })
    for _, category in ipairs(categories) do
        local node = InsertCategory(header, category.info)
        CreateRow(rowMetatable, node, { topPadding = true })
        for _, recipeInfo in ipairs(category.recipes) do
            CreateRow(rowMetatable, node, { recipeInfo = recipeInfo })
        end
        CreateRow(rowMetatable, node, { bottomPadding = true })
    end
    return header
end

local EMPTY = {}

-- Takes everything out of a row and those beneath it, except out of rows that a button still shows
local function EmptyRow(row, isShown)
    for _, child in ipairs(row:GetNodes()) do
        EmptyRow(child, isShown)
    end
    wipe(row:GetNodes())
    if not isShown[row] then
        row.data, row.parent, row.dataProvider = EMPTY, nil, nil
    end
end

-- Forgets the section. Its rows must be out of the list on screen. The game can hold on to them
-- until the list is drawn again: a button remembers the last row it showed, and after a search
-- all rows of the list before it stayed (measured in game, reason unknown). So the rows are
-- emptied: otherwise each would keep its recipe and Blizzard's old list in memory.
local function FreeSection(recipeList)
    local header = section and section.header
    if header then
        local isShown = {}
        recipeList.ScrollBox:ForEachFrame(function(_, row)
            isShown[row] = true
        end)
        if header.parent then
            tDeleteItem(header.parent:GetNodes(), header)
        end
        EmptyRow(header, isShown)
    end
    section = nil
end

local function GetHeader(recipeList, recipes, searchText)
    if not section or section.unlearned ~= recipes or section.searchText ~= searchText then
        RememberCollapsed()
        FreeSection(recipeList)
        section = { unlearned = recipes, searchText = searchText, header = BuildHeader(recipes, searchText) }
    end
    return section.header
end

local function FindHeader(dataProvider)
    for _, node in ipairs(dataProvider:GetChildrenNodes()) do
        local categoryInfo = node:GetData().categoryInfo
        if categoryInfo and categoryInfo.categoryID == HEADER_ID then
            return node
        end
    end
    return nil
end

local function SetDataProvider(node, dataProvider)
    node.dataProvider = dataProvider
    for _, child in ipairs(node:GetNodes()) do
        SetDataProvider(child, dataProvider)
    end
end

-- Attaches the rows with a single redraw. InsertNode would redraw twice.
local function AttachHeader(header, dataProvider)
    SetDataProvider(header, dataProvider)
    header.parent = dataProvider:GetRootNode()
    table.insert(header.parent:GetNodes(), header)
    dataProvider:Invalidate()
end

-- It is still open on the right, so this only brings back its highlight
local function HighlightOpenRecipe(recipeList, recipes)
    local openRecipeID = recipeList:GetPreviousRecipeID()
    for _, recipeInfo in ipairs(recipes) do
        if recipeInfo.recipeID == openRecipeID then
            recipeList:SelectRecipe(recipeInfo, false)
            return
        end
    end
end

-- An unlearned recipe can never pass these filters
local function IsFiltered()
    return C_TradeSkillUI.GetOnlyShowMakeableRecipes()
        or C_TradeSkillUI.GetOnlyShowSkillUpRecipes()
        or C_TradeSkillUI.AreAnyInventorySlotsFiltered()
end

-- Takes our rows out of Blizzard's list. A row must be deselected first: the list would
-- otherwise remember it, and with it every row of the section, so nothing could be freed.
local function RemoveRows(recipeList)
    local dataProvider = recipeList.ScrollBox:GetDataProvider()
    local header = dataProvider and FindHeader(dataProvider)
    if header then
        for _, category in ipairs(header:GetNodes()) do
            for _, node in ipairs(category:GetNodes()) do
                if recipeList.selectionBehavior:IsElementDataSelected(node) then
                    recipeList.selectionBehavior:DeselectElementData(node)
                end
            end
        end
        dataProvider:Remove(header)
    end
end

local RebuildSection

local function AddUnlearned(craftingPage, professionInfo)
    -- Used once: it belongs to this rebuild only
    local oldOffset = scrollOffset
    scrollOffset = nil

    -- Nothing to do while the window is closed: OnShow adds the rows
    if not craftingPage:IsVisible() or not Professions.InLocalCraftingMode() or IsFiltered()
        or ProfessionsUtil.IsCraftingMinimized() then
        ns.CloseRank()
        return
    end
    local data, skillLineID = ns.GetData(professionInfo)
    if not data then
        ns.CloseRank()
        return
    end
    -- Blizzard's Init can return early and keep the old rows, which already hold ours
    local recipeList = craftingPage.RecipeList
    local dataProvider = recipeList.ScrollBox:GetDataProvider()
    if not dataProvider or FindHeader(dataProvider) then
        return
    end

    local searchText = recipeList.SearchBox:HasText() and recipeList.SearchBox:GetText() or nil
    local recipes = GetUnlearned(data, skillLineID, professionInfo)
    local header = GetHeader(recipeList, recipes, searchText)
    if header then
        AttachHeader(header, dataProvider)
        HighlightOpenRecipe(recipeList, recipes)
        recipeList.NoResultsText:Hide()
    end
    -- While searching, Blizzard goes back to the top on every refresh. Do that only when the
    -- search text is new. A recipe opened by a link keeps the position Blizzard gives it.
    local isNewSearch = searchText and searchText ~= lastSearchText
    lastSearchText = searchText
    if oldOffset and not isNewSearch and not professionInfo.openRecipeID then
        recipeList.ScrollBox:ScrollToOffset(oldOffset, ScrollBoxConstants.NoScrollInterpolation)
    end

    ns.RestoreRank(craftingPage, recipes.ranks, professionInfo.openRecipeID ~= nil)

    if searchText then
        -- Search again once every material has a name
        ns.WhenNamesLoaded(function()
            RebuildSection(craftingPage)
        end)
    end
end

-- Builds the section again without waiting for Blizzard to refresh the list
function RebuildSection(craftingPage)
    RememberCollapsed()
    local recipeList = craftingPage.RecipeList
    local dataProvider = recipeList.ScrollBox:GetDataProvider()
    if craftingPage:IsVisible() and craftingPage.professionInfo and dataProvider then
        scrollOffset = recipeList.ScrollBox:GetDerivedScrollOffset()
        RemoveRows(recipeList)
        FreeSection(recipeList)
        recipeList.NoResultsText:SetShown(dataProvider:IsEmpty())
        AddUnlearned(craftingPage, craftingPage.professionInfo)
    else
        FreeSection(recipeList)
    end
end

EventUtil.ContinueOnAddOnLoaded("Blizzard_Professions", function()
    local craftingPage = ProfessionsFrame and ProfessionsFrame.CraftingPage
    local recipeList = craftingPage and craftingPage.RecipeList
    if not (recipeList and craftingPage.Init and recipeList.ProfessionChanged and recipeList.selectionBehavior) then
        return -- the window has changed: leave it as it is
    end

    -- During a rebuild, Blizzard calls these in this order: ProfessionChanged (only if the
    -- list should start at the top), OnDataProviderReassigned (new rows are set, but the
    -- old scroll position is still there), and the end of Init.
    local startAtTop = false
    hooksecurefunc(recipeList, "ProfessionChanged", function()
        startAtTop = true
    end)
    recipeList.ScrollBox:RegisterCallback(ScrollBoxListMixin.Event.OnDataProviderReassigned, function()
        scrollOffset = not startAtTop and recipeList.ScrollBox:GetDerivedScrollOffset() or nil
        startAtTop = false
    end, ns)
    hooksecurefunc(craftingPage, "Init", AddUnlearned)

    -- A learned recipe leaves the section
    local listener = CreateFrame("Frame")
    listener:SetScript("OnEvent", function()
        unlearnedKey = nil
        RebuildSection(craftingPage)
        unlearnedKey = nil -- the game may not count it as learned yet: look again at the next refresh
    end)

    local freeTimer
    local function Free()
        freeTimer = nil
        listener:UnregisterEvent("NEW_RECIPE_LEARNED")
        unlearned, unlearnedKey = nil, nil
        ns.FreeData()
        ns.FreeSearch()
    end

    craftingPage:HookScript("OnShow", function()
        if freeTimer then
            freeTimer:Cancel()
            freeTimer = nil
        end
        listener:RegisterEvent("NEW_RECIPE_LEARNED")
        -- Blizzard may have built the list before showing it, or kept the old one
        if craftingPage.professionInfo then
            AddUnlearned(craftingPage, craftingPage.professionInfo)
        end
    end)
    craftingPage:HookScript("OnHide", function()
        RememberCollapsed()
        RemoveRows(recipeList) -- Blizzard keeps its list while the window is closed
        FreeSection(recipeList)
        freeTimer = freeTimer or C_Timer.NewTimer(KEEP_TIME, Free)
    end)
end)
