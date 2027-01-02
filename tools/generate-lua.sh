#!/usr/bin/env bash
# Usage: generate-lua.sh [profession]
# Writes the addon's data files from the catalogue, review decisions and sources.
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

[ $# -le 1 ] || die "usage: generate-lua.sh [profession]"
for file in maps factions; do
    [ -f "$ROOT/data/$file.tsv" ] || die "data/$file.tsv is missing. Run build-recipes.sh first."
done
for file in entrances trainers lessons drop-levels ranks specializations specialization-sources other-prices reputations; do
    [ -f "$ROOT/data/$file.tsv" ] || die "data/$file.tsv is missing"
done
if [ $# -eq 1 ]; then professions="$1"; else professions="$(all_professions)"; fi
for slug in $professions; do
    line="$(profession_field "$slug" 3)"
    lua_name="$(profession_field "$slug" 4)"
    need_catalogue "$slug"
    gawk -v slug="$slug" -v skill_line="$line" -f "$LIB/status.awk" -f "$LIB/lua.awk" \
        role=catalogue "$(catalogue "$slug")" role=review "$ROOT/data/review.tsv" role=source "$(sources "$slug")" role=map "$ROOT/data/maps.tsv" \
        role=entrance "$ROOT/data/entrances.tsv" role=trainer "$ROOT/data/trainers.tsv" role=lesson "$ROOT/data/lessons.tsv" role=level "$ROOT/data/drop-levels.tsv" \
        role=rank "$ROOT/data/ranks.tsv" role=faction "$ROOT/data/factions.tsv" \
        role=special "$ROOT/data/specialization-sources.tsv" role=needs "$ROOT/data/specializations.tsv" \
        role=cost "$ROOT/data/other-prices.tsv" role=reputation "$ROOT/data/reputations.tsv" \
        > "$WORK/$lua_name.lua" || die "generating '$slug' failed. Nothing was changed."
    target="$ROOT/Formularium/Data/$lua_name.lua"
    count="$(grep -c '^    \[' "$WORK/$lua_name.lua" || true)"
    if [ -f "$target" ] && cmp -s "$WORK/$lua_name.lua" "$target"; then
        echo "$lua_name.lua: $count recipes, unchanged"
    else
        install_file "$WORK/$lua_name.lua" "$target"
        echo "$lua_name.lua: $count recipes, written"
    fi
done
