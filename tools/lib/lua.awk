# Writes one profession as Lua that both the game and people can read. Use after status.awk.
# Comments hold what the game can supply itself (names, reagents). They cost no memory in game.
BEGIN {
    STANDING = " - (Friendly|Honored|Revered|Exalted)$"
    CLASS = "^(Druid|Hunter|Mage|Paladin|Priest|Rogue|Shaman|Warlock|Warrior)$"
}
role == "map" { map_id[$1] = $2; map_count[$1]++; next }
role == "entrance" { entrance[$1] = $2 "\t" $3 "\t" $4; next }
# The trainers of this profession: name, zone, x, y, faction
role == "trainer" { if ($1 == slug) trainer[$2] = $3 "\t" $4 "\t" $5 "\t" $6 "\t" $7; next }
# The ranks of this profession, by maximum skill: one line per source
role == "rank" {
    if ($1 == slug) {
        if (NF != 17) { print "ERROR: " FILENAME " line " FNR " has " NF " fields, expected 17" > "/dev/stderr"; failed = 1; exit 1 }
        rank[$2][++rank_count[$2]] = $0
    }
    next
}
# The specializations of this profession, in the order of the file: one line per source
role == "special" {
    if ($1 == slug) {
        if (NF != 15) { print "ERROR: " FILENAME " line " FNR " has " NF " fields, expected 15" > "/dev/stderr"; failed = 1; exit 1 }
        if (!($2 in special)) special_order[++specials] = $2
        special[$2][++special_count[$2]] = $0
    }
    next
}
# The recipes that need one of them
role == "needs" { if ($1 == slug) needs[$2] = $3; next }
# Prices in a currency or in items instead of money, by recipe and vendor
role == "cost" {
    if ($1 == slug) {
        if (NF != 11 || $5 !~ /^(currency|item)$/ || $6 !~ /^[0-9]+$/ || $8 !~ /^[1-9][0-9]*$/) { print "ERROR: " FILENAME " line " FNR " is not a price in a currency or in items" > "/dev/stderr"; failed = 1; exit 1 }
        cost[$2, $3] = number("price", $8) number($5 == "item" ? "priceItem" : "currency", $6)
    }
    next
}
# The reputation that a recipe asks for, or only the one that a vendor asks for. Or the only class that can get it.
role == "reputation" {
    if ($1 == slug) {
        if (NF != 8 || ($5 !~ STANDING && $5 !~ CLASS) || ($3 == "") != ($4 == "")) { print "ERROR: " FILENAME " line " FNR " is not a reputation" > "/dev/stderr"; failed = 1; exit 1 }
        reputations[$2] = reputations[$2] ", " quote($5 ($4 != "" ? " (" $4 ")" : ""))
    }
    next
}
role == "faction" { only[$1] = $2; next }
# The levels of most of the creatures, for widespread drops
role == "level" { if ($1 == slug) { min_level[$2] = $3; max_level[$2] = $4 }; next }
role == "lesson" { if ($1 == slug) lesson[$2] = $3; next }

function quote(s) {
    gsub(/\\/, "\\\\", s)
    gsub(/"/, "\\\"", s)
    return "\"" s "\""
}
function text(key, value) { return value == "" ? "" : ", " key " = " quote(value) }
function number(key, value) { return value == "" ? "" : ", " key " = " value }

function fail(message) {
    print "ERROR: " message > "/dev/stderr"
    exit 1
}

# Notes a zone or dungeon for the map pins. Returns false if it cannot be shown on a map.
function add_place(label, place, x,    e) {
    if (x == "") {
        if (!(place in entrance)) return 0
        dungeons[place] = 1
        split(entrance[place], e, "\t")
        place = e[1]
    } else zones[place] = 1
    if (map_count[place] != 1)
        fail(label ": the zone \"" place "\" matches " map_count[place] + 0 " maps in data/maps.tsv, expected 1")
    return 1
}

# Notes the zone of a zone drop: its map is opened without a pin, so it has no coordinates
function add_zone(label, zone) {
    if (map_count[zone] != 1)
        fail(label ": the zone \"" zone "\" matches " map_count[zone] + 0 " maps in data/maps.tsv, expected 1")
    zones[zone] = 1
}

# The group of trainers who teach the recipe. Recipes with the same trainers share one. Trainers in
# capital cities come first: the addon uses this order when it does not know where the player is.
function add_group(id,    n, i, ids, t, cities, others) {
    n = split(lesson[id], ids, ",")
    for (i = 1; i <= n; i++) {
        if (!(ids[i] in trainer)) fail("recipe " id ": the trainer " ids[i] " is not in data/trainers.tsv")
        split(trainer[ids[i]], t, "\t")
        if (!add_place("trainer " ids[i], t[2], t[3])) continue
        used[ids[i]] = 1
        if (t[2] ~ /^(Orgrimmar|Thunder Bluff|Undercity|Stormwind City|Ironforge|Darnassus)$/) cities = cities ", " ids[i]
        else others = others ", " ids[i]
    }
    cities = substr(cities others, 3)
    if (cities == "") return
    if (!(cities in group_of)) {
        group_of[cities] = ++groups
        group[groups] = cities
    }
    teachers[id] = group_of[cities]
}

function write_items(id,    n, i, list, names, part) {
    if (items[id] == "") return
    n = split(items[id], list, ",")
    split(item_names[id], names, "; ")
    print "        items = {"
    for (i = 1; i <= n; i++) {
        split(list[i], part, ":")
        print "            { " part[1] (part[2] != "" ? ", " part[2] : "") " }, -- " names[i] (part[2] != "" ? " (needs skill " part[2] ")" : "")
    }
    print "        },"
}

function write_ranks(    max, i, f, group_id, faction) {
    print "    -- Ranks by the maximum skill they give, with the skill and level they need, and the book that teaches it"
    print "    ranks = {"
    PROCINFO["sorted_in"] = "@ind_num_asc"
    for (max in rank) {
        split(rank[max][1], f, "\t")
        print "        [" max "] = {"
        print "            spell = " f[3] number("skill", f[12]) number("level", f[13]) number("book", f[14]) ","
        print "            sources = {"
        for (i = 1; i <= rank_count[max]; i++) {
            split(rank[max][i], f, "\t")
            group_id = f[4] == "trainer" && f[5] == "" ? teachers[f[3]] : ""
            faction = group_id != "" && f[10] == "Both" ? "" : f[10]
            print "                { type = " quote(f[4]) text("name", f[5]) number("id", f[6]) text("zone", f[7]) \
                number("x", f[8]) number("y", f[9]) text("faction", faction) number("teachers", group_id) number("price", f[11]) " }, -- " f[15] ", " f[17]
        }
        print "            },"
        print "        },"
    }
    print "    },"
    print ""
}

function write_specializations(    n, spell, i, f, id, list, count) {
    print "    -- Specializations, by the spell that a character with it knows. parent = the one it builds on."
    print "    -- sources = where to learn it, recipes = those that need it."
    print "    specializations = {"
    for (n = 1; n <= specials; n++) {
        spell = special_order[n]
        split(special[spell][1], f, "\t")
        print "        { -- " f[4]
        print "            spell = " spell number("parent", f[3]) number("level", f[5]) ","
        if (f[6] != "") {
            print "            sources = {"
            for (i = 1; i <= special_count[spell]; i++) {
                split(special[spell][i], f, "\t")
                print "                { type = " quote(f[6]) text("name", f[7]) number("id", f[8]) text("zone", f[9]) \
                    number("x", f[10]) number("y", f[11]) text("faction", f[12]) " }, -- " f[13] ", " f[15]
            }
            print "            },"
        }
        list = ""
        PROCINFO["sorted_in"] = "@ind_num_asc"
        for (id in needs) if (needs[id] == spell && status[id] == "include") list = list ", " id
        print "            recipes = { " substr(list, 3) " },"
        print "        },"
    }
    print "    },"
    print ""
}

# In copper, or in what else the vendor wants
function price(id, f) {
    if (f[2] == "vendor" && (id, f[4]) in cost)
        return cost[id, f[4]]
    return number("price", f[9])
}

function write_sources(id,    i, f, group_id, faction) {
    if (!(id in source)) {
        print "        -- Source: " (items[id] != "" ? "partial (we know the item that teaches it, not where to get it)" : "unknown")
        return
    }
    print "        sources = {"
    for (i = 1; i <= source_count[id]; i++) {
        split(source[id][i], f, "\t")
        if (f[10] ~ STANDING || f[10] ~ CLASS) fail("recipe " id ": a reputation belongs in data/reputations.tsv, not in a source")
        # Trainers have their own faction, so that the source needs none
        group_id = f[2] == "trainer" && f[3] == "" ? teachers[id] : ""
        faction = group_id != "" && f[8] == "Both" ? "" : f[8]
        print "            { type = " quote(f[2]) text("name", f[3]) number("id", f[4]) text("zone", f[5]) \
            number("x", f[6]) number("y", f[7]) text("faction", faction) number("teachers", group_id) price(id, f) text("requires", f[10]) \
            (f[2] == "world" ? number("minLevel", min_level[id]) number("maxLevel", max_level[id]) : "") " }, -- " f[11] ", " f[13]
    }
    print "        },"
}

END {
    if (failed) exit 1
    # Places for the map pin: zones in which a source or trainer has coordinates, and dungeon entrances
    PROCINFO["sorted_in"] = "@ind_num_asc"
    for (id in source) {
        if (status[id] != "include") continue
        for (i = 1; i <= source_count[id]; i++) {
            split(source[id][i], f, "\t")
            if (f[2] == "zone") add_zone("recipe " id, f[5])
            else add_place("recipe " id, f[5], f[6])
            if (f[2] == "trainer" && f[3] == "" && id in lesson) add_group(id)
        }
    }
    for (max in rank) {
        for (i = 1; i <= rank_count[max]; i++) {
            split(rank[max][i], f, "\t")
            add_place("rank " max, f[7], f[8])
            if (f[4] == "trainer" && f[5] == "" && f[3] in lesson) add_group(f[3])
        }
    }
    for (id in needs) {
        if (!(id in name)) fail("data/specializations.tsv: recipe " id " is not in the " slug " catalogue")
        if (!(needs[id] in special)) fail("recipe " id ": the specialization " needs[id] " is not in data/specialization-sources.tsv")
    }
    for (n = 1; n <= specials; n++) {
        for (i = 1; i <= special_count[special_order[n]]; i++) {
            split(special[special_order[n]][i], f, "\t")
            add_place("specialization " special_order[n], f[9], f[10])
        }
    }
    print "-- Generated by tools/generate-lua.sh. Do not edit: changes would be overwritten."
    print "-- To correct a source, edit data/sources/" slug ".tsv and run the script again."
    print "--"
    print "-- [recipe ID] = {"
    print "--     faction = the only faction that can learn it. Left out if both can."
    print "--     items   = items that teach the recipe: { item ID, skill needed }"
    print "--     reputations = needed to get it. With a vendor in brackets if only that one asks for it."
    print "--     sources = where to get it. Prices are in copper."
    print "--               teachers = the group of trainers who teach it"
    print "--               minLevel, maxLevel = of the middle half of the creatures that drop it"
    print "-- }"
    print "local _, ns = ..."
    print "ns.DataLoaders = ns.DataLoaders or {}"
    print ""
    print "ns.DataLoaders[" skill_line "] = function() return { build = " quote(build) ","
    print ""
    PROCINFO["sorted_in"] = "@ind_str_asc"
    print "    -- Map ID of each zone where a source or trainer has coordinates, or with a zone drop"
    print "    maps = {"
    for (zone in zones) print "        [" quote(zone) "] = " map_id[zone] ","
    print "    },"
    print ""
    print "    -- Entrance of each dungeon with a source or trainer: { map ID, x, y }"
    print "    entrances = {"
    for (dungeon in dungeons) {
        split(entrance[dungeon], e, "\t")
        print "        [" quote(dungeon) "] = { " map_id[e[1]] ", " e[2] ", " e[3] " }, -- " e[1]
    }
    print "    },"
    print ""
    if (groups) {
        print "    -- Trainers by NPC ID: { name, faction, zone, x, y }. Those in a dungeon have no x and y."
        print "    trainers = {"
        PROCINFO["sorted_in"] = "@ind_num_asc"
        for (npc in used) {
            split(trainer[npc], t, "\t")
            print "        [" npc "] = { " quote(t[1]) ", " quote(t[5]) ", " quote(t[2]) (t[3] != "" ? ", " t[3] ", " t[4] : "") " },"
        }
        print "    },"
        print ""
        print "    -- Groups of trainers who teach the same recipes"
        print "    teachers = {"
        for (i = 1; i <= groups; i++) print "        { " group[i] " }, -- " i
        print "    },"
        print ""
    }
    if (length(rank)) write_ranks()
    if (specials) write_specializations()
    print "    recipes = {"

    # By category, then by skill
    for (id in name)
        if (status[id] == "include") order[category[id] "\t" sprintf("%05d\t%010d", low[id], id)] = id
    PROCINFO["sorted_in"] = "@ind_str_asc"
    for (key in order) {
        id = order[key]
        if (category[id] != current) {
            current = category[id]
            print ""
            print "    ---------- " current " ----------"
        }
        print ""
        print "    -- " name[id]
        print "    -- Reagents: " reagents[id] ". Skill thresholds: " low[id] " to " high[id] "."
        print "    [" id "] = {"
        if (id in only) print "        faction = " quote(only[id]) ","
        write_items(id)
        if (id in reputations) print "        reputations = { " substr(reputations[id], 3) " },"
        write_sources(id)
        print "    },"
    }
    print "} } end"
}
