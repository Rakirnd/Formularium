# Compares two catalogues and lists what needs attention.
BEGIN { FS = "\t" }
/^#/ && (role == "old" || role == "new") { next }
role == "old" && $1 == "recipe_id" { next }
role == "old" { old[$1] = $0; next }
role == "new" && $1 == "recipe_id" { n = split($0, head); next }
role == "new" { new[$1] = $0; name[$1] = $2; flag[$1] = $12; next }
FNR == 1 { next }
role == "review" { if ($1 == slug) decided[$2] = $3; next }
role == "source" { has_source[$1]++ }
END {
    PROCINFO["sorted_in"] = "@ind_num_asc"
    for (id in new) {
        total++
        if (!(id in old)) { added++; list = list "\n  added    " id " " name[id]; continue }
        if (old[id] == new[id]) continue
        changed++
        split(old[id], a); split(new[id], b)
        for (i = 2; i <= n; i++)
            if (a[i] != b[i]) list = list "\n  changed  " id " " name[id] ": " head[i] " '" a[i] "' -> '" b[i] "'"
    }
    for (id in old) if (!(id in new)) {
        removed++
        split(old[id], a)
        list = list "\n  removed  " id " " a[2]
    }
    printf "%d recipes: %d added, %d removed, %d changed\n", total, added, removed, changed
    if (list != "") print substr(list, 2)
    for (id in new) if (flag[id] != "" && !(id in decided)) print "  review   " id " " name[id] ": " flag[id]
    for (id in has_source) if (!(id in new)) print "  orphan   source recorded for recipe " id ", which is not in the catalogue"
}
