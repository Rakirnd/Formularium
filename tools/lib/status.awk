# Shared view of a profession: reads catalogue, review decisions and sources.
# Command line order: role=catalogue <f> role=review <f> role=source <f>
# Provides: name, category, low, high, reagents, items, item_names, status (include, exclude, pending), source rows.
BEGIN { FS = "\t"; PROCINFO["sorted_in"] = "@ind_num_asc" }
role == "catalogue" && /^# build / { build = substr($0, 9); next }
role == "catalogue" && $1 == "recipe_id" { next }
role == "catalogue" {
    category[$1] = $4; low[$1] = $7; high[$1] = $8; reagents[$1] = $13
    name[$1] = $2; items[$1] = $10; item_names[$1] = $11; flag[$1] = $12
    status[$1] = ($12 != "") ? "pending" : "include"
    next
}
FNR == 1 { next }
role == "review" { if ($1 == slug && ($2 in name)) status[$2] = $3; next }
role == "source" {
    if (NF != 13) { print "ERROR: " FILENAME " line " FNR " has " NF " fields, expected 13" > "/dev/stderr"; failed = 1; exit 1 }
    source[$1][++source_count[$1]] = $0
}
