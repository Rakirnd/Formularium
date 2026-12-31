local _, ns = ...

-- Specializations of a profession, such as Goblin Engineer. A character has one if it knows its
-- spell. Once it has one, the others are closed to it, and so are their recipes.

local known = {}    -- spell IDs, also of those that a known one builds on. Reused.
local extended = {} -- spell IDs that a known one builds on: that choice has been made

-- Looks up what the character knows now. Returns a number that changes with it.
function ns.UpdateSpecializations(data)
    wipe(known)
    wipe(extended)
    local key = 0
    if data.specializations then
        for i, specialization in ipairs(data.specializations) do
            if C_SpellBook.IsSpellKnown(specialization.spell) then
                key = key + 2 ^ (i - 1)
                known[specialization.spell] = true
                if specialization.parent then
                    known[specialization.parent] = true
                    extended[specialization.parent] = true
                end
            end
        end
    end
    return key
end

-- Without any specialization, all are open
local function IsOpen(specialization)
    local parent = specialization.parent
    return next(known) == nil or known[specialization.spell] or known[parent or 0] and not extended[parent]
end

-- The specialization that each recipe needs, as its spell ID, or false if it is closed to the
-- character. Nil if the profession has none.
function ns.GetNeededSpecializations(data)
    if not data.specializations then
        return nil
    end
    local needed = {}
    for _, specialization in ipairs(data.specializations) do
        local spell = IsOpen(specialization) and specialization.spell or false
        for _, recipeID in ipairs(specialization.recipes) do
            needed[recipeID] = spell
        end
    end
    return needed
end

function ns.GetSpecializationName(spell)
    return C_Spell.GetSpellName(spell) or UNKNOWN
end

-- Adds a row for each specialization that the character can still learn. They look like ranks.
function ns.AddMissingSpecializations(ranks, data)
    for _, specialization in ipairs(data.specializations or {}) do
        if IsOpen(specialization) and not known[specialization.spell] then
            table.insert(ranks, {
                recipeID = specialization.spell,
                name = ns.GetSpecializationName(specialization.spell),
                learned = false,
                rank = specialization,
            })
        end
    end
end
