#!/usr/bin/env bash
# Usage: check-coverage.sh [profession]
# Counted per faction, because a source may serve only one of them.
# Known = that faction has a source. Partial = only the teaching item is known. Unknown = neither.
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

[ $# -le 1 ] || die "usage: check-coverage.sh [profession]"
if [ $# -eq 1 ]; then professions="$1"; else professions="$(all_professions)"; fi
for slug in $professions; do
    title="$(profession_field "$slug" 2)"
    need_catalogue "$slug"
    gawk -v slug="$slug" -v title="$title" -f "$LIB/status.awk" -e '
        function add(kind, id, note) { list = list sprintf("\n  %-14s %s %s%s", kind, id, name[id], note) }
        END {
            if (failed) exit 1
            for (id in name) {
                if (status[id] == "exclude") { excluded++; continue }
                if (status[id] == "pending") { pending++; add("undecided", id, ": " flag[id]); continue }
                total++
                alliance = horde = 0
                for (i = 1; i <= source_count[id]; i++) {
                    split(source[id][i], f, "\t")
                    if (f[8] != "Horde") alliance = 1
                    if (f[8] != "Alliance") horde = 1
                }
                known["Alliance"] += alliance
                known["Horde"] += horde
                rest = (items[id] != "") ? "partial" : "unknown"
                note = (items[id] != "") ? " (taught by " item_names[id] ")" : ""
                if (!alliance) missing["Alliance"][rest]++
                if (!horde) missing["Horde"][rest]++
                if (!alliance && !horde) add(rest, id, note)
                else if (!horde) add("Alliance only", id, note)
                else if (!alliance) add("Horde only", id, note)
            }
            printf "== %s, build %s\n%d recipes (%d undecided, %d excluded)\n", title, build, total, pending, excluded
            printf "  Alliance: %d known, %d partial, %d unknown\n", known["Alliance"], missing["Alliance"]["partial"], missing["Alliance"]["unknown"]
            printf "  Horde: %d known, %d partial, %d unknown", known["Horde"], missing["Horde"]["partial"], missing["Horde"]["unknown"]
            print list
        }' role=catalogue "$(catalogue "$slug")" role=review "$ROOT/data/review.tsv" role=source "$(sources "$slug")"
done
