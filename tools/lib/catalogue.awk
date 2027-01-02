# Joins the game tables into one profession's recipe catalogue.
# Use after csv.awk. Variables: skill_line, needs_output.

# Forever keeps a child line per profession (First Aid: 129 -> 2942). Teaching items
# point at the child, so both count. SkillLine must stay first in tables.tsv.
table == "SkillLine" {
    if (col("ID") == skill_line || col("ParentSkillLineID") == skill_line) lines[col("ID")] = 1
    next
}
table == "SpellReagents" {
    list = ""
    for (i = 0; i < 8; i++)
        if (col("Reagent_" i) > 0)
            list = list (list == "" ? "" : ",") col("Reagent_" i) ":" col("ReagentCount_" i)
    if (list != "") reagents[col("SpellID")] = list
    next
}
table == "SkillLineAbility" {
    if (col("SkillLine") in lines) {
        spell = col("Spell")
        low[spell] = col("TrivialSkillLineRankLow")
        high[spell] = col("TrivialSkillLineRankHigh")
        category[spell] = col("TradeSkillCategoryID")
    }
    next
}
table == "SpellName" { spell_name[col("ID")] = clean(col("Name_lang")); next }
table == "TradeSkillCategory" { category_name[col("ID")] = clean(col("Name_lang")); next }
# 24 = create item, 288 = craft item
table == "SpellEffect" {
    effect = col("Effect")
    if (effect == 24 || effect == 288) output[col("SpellID")] = col("EffectItemType")
    next
}
# Trigger type 6 = using the item teaches the spell
table == "ItemEffect" { if (col("TriggerType") == 6) taught[col("ID")] = col("SpellID"); next }
table == "ItemXItemEffect" {
    effect = col("ItemEffectID")
    if (effect in taught) teachers[taught[effect]][col("ItemID")] = 1
    next
}
table == "ItemSparse" {
    item_name[col("ID")] = clean(col("Display_lang"))
    # The game's own mark for old items. It is not always right: the user saw Schematic: Goblin Rocket
    # Boots (7192) on the auction house.
    if (and(col("Flags_0"), 16) && col("ID") != 7192) deprecated[col("ID")] = 1
    if (col("RequiredSkill") in lines) item_skill[col("ID")] = col("RequiredSkillRank")
    next
}

# "2589:2" -> "2 Linen Cloth"
function describe(list,    i, n, entry, part, result) {
    n = split(list, entry, ",")
    for (i = 1; i <= n; i++) {
        split(entry[i], part, ":")
        result = result (i > 1 ? ", " : "") part[2] " " (item_name[part[1]] != "" ? item_name[part[1]] : "item " part[1])
    }
    return result
}

function looks_unused(name) {
    return name == "" || name ~ /Deprecated|DEPRECATED|PROTOTYPE|\<OLD\>|\<[Tt]est\>|\<TEST\>/
}

END {
    if (failed) exit 1
    if (pending != "") fail("table " table " ends in the middle of a record")

    OFS = "\t"
    print "recipe_id", "name", "category_id", "category", "output_id", "output_name", "skill_low", "skill_high", "reagents", "teach_items", "teach_names", "flag", "reagent_names"
    PROCINFO["sorted_in"] = "@ind_num_asc"
    for (spell in low) {
        if (!(spell in reagents)) continue # profession ranks and passive skills
        flag = ""
        if (looks_unused(spell_name[spell])) flag = "recipe name looks unused"
        if (category_name[category[spell]] == "SEASON OF DISCOVERY") flag = flag (flag == "" ? "" : "; ") "in the Season of Discovery group"
        out = (spell in output) ? output[spell] : ""
        if (out + 0 == 0) out = ""
        if (out == "" && needs_output) flag = flag (flag == "" ? "" : "; ") "no crafted item"

        items = teach_names = ""
        total = usable = 0
        if (spell in teachers)
            for (item in teachers[spell]) {
                if (item in deprecated) continue
                items = items (total ? "," : "") item ":" item_skill[item]
                teach_names = teach_names (total ? "; " : "") item_name[item]
                total++
                if (!looks_unused(item_name[item])) usable++
            }
        if (total && !usable) flag = flag (flag == "" ? "" : "; ") "teaching item looks unused"

        print spell, spell_name[spell], category[spell], category_name[category[spell]], out, item_name[out], low[spell], high[spell], reagents[spell], items, teach_names, flag, describe(reagents[spell])
        count++
    }
    if (!count) fail("no recipes found for skill line " skill_line)
}
