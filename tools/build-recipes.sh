#!/usr/bin/env bash
# Usage: build-recipes.sh <build> [profession]
# Rebuilds the recipe catalogue from downloaded tables and reports what changed.
# Recorded sources and review decisions are never modified.
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

[ $# -ge 1 ] && [ $# -le 2 ] || die "usage: build-recipes.sh <build> [profession]"
build="$1"
check_build "$build"
if [ $# -eq 2 ]; then professions="$2"; else professions="$(all_professions)"; fi

dir="$CACHE/$build"
files=()
while IFS=$'\t' read -r table _; do
    [ -f "$dir/$table.csv" ] || die "table $table for build $build is not downloaded. Run fetch-db2.sh $build first."
    files+=("$dir/$table.csv")
done < "$TOOLS/tables.tsv"

# Build everything first, so that a failure changes nothing
for slug in $professions; do
    line="$(profession_field "$slug" 3)"
    needs_output="$(profession_field "$slug" 5)"
    {
        printf '# build %s\n' "$build"
        gawk -v tables="$TOOLS/tables.tsv" -v skill_line="$line" -v needs_output="$needs_output" \
            -f "$LIB/csv.awk" -f "$LIB/catalogue.awk" "${files[@]}"
    } > "$WORK/$slug.tsv" || die "building '$slug' failed. Nothing was changed."
done

# Map IDs by zone name. Maps of other systems (1 and up) repeat the names of the normal world.
{
    printf 'zone\tmap_id\n'
    gawk -v tables="$TOOLS/tables.tsv" -f "$LIB/csv.awk" -e '
        col("System") == 0 && col("Name_lang") != "" { print clean(col("Name_lang")) "\t" col("ID") }
        END { if (failed) exit 1 }' "$dir/UiMap.csv" | sort -t$'\t' -k1,1 -k2,2n
} > "$WORK/maps" || die "reading the maps failed. Nothing was changed."
install_file "$WORK/maps" "$ROOT/data/maps.tsv"

[ -f "$ROOT/data/review.tsv" ] || { printf '%s\n' "$REVIEW_HEADER" > "$WORK/review"; install_file "$WORK/review" "$ROOT/data/review.tsv"; }

for slug in $professions; do
    old="$(catalogue "$slug")"
    src="$(sources "$slug")"
    [ -f "$old" ] || : > "$WORK/none"
    [ -f "$src" ] || { printf '%s\n' "$SOURCE_HEADER" > "$WORK/src"; install_file "$WORK/src" "$src"; }
    echo "== $(profession_field "$slug" 2), build $build"
    [ -f "$old" ] && previous="$old" || previous="$WORK/none"
    gawk -v slug="$slug" -f "$LIB/report.awk" \
        role=old "$previous" role=new "$WORK/$slug.tsv" role=review "$ROOT/data/review.tsv" role=source "$src"
    install_file "$WORK/$slug.tsv" "$old"
done
