#!/usr/bin/env bash
# Usage: review-recipe.sh <profession> <recipe id[,recipe id...]|undecided> <include|exclude> <reason>
# Records the user's decision on whether a recipe belongs in the addon.
# "undecided" means every doubtful recipe of the profession that has no decision yet.
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

[ $# -eq 4 ] || die "usage: review-recipe.sh <profession> <recipe id|undecided> <include|exclude> <reason>"
slug="$1"; id="$2"; decision="$3"; reason="$4"
profession_field "$slug" 1 > /dev/null
need_catalogue "$slug"
[[ "$id" == undecided || "$id" =~ ^[0-9]+(,[0-9]+)*$ ]] || die "recipe IDs must be whole numbers, separated by commas"
[[ "$decision" == include || "$decision" == exclude ]] || die "decision must be include or exclude"
[ -n "$reason" ] || die "a reason is required"
[[ "$reason" != *[$'\t\n\r']* ]] || die "the reason may not contain tabs or line breaks"
file="$ROOT/data/review.tsv"
[ -f "$file" ] || { printf '%s\n' "$REVIEW_HEADER" > "$WORK/empty"; install_file "$WORK/empty" "$file"; }

if [ "$id" == undecided ]; then
    gawk -F'\t' -v s="$slug" 'NR == FNR { if ($1 == s) decided[$2] = 1; next } $1 ~ /^[0-9]+$/ && $12 != "" && !($1 in decided) { print $1 }' \
        "$file" "$(catalogue "$slug")" > "$WORK/ids"
else
    tr ',' '\n' <<< "$id" | sort -un > "$WORK/ids"
    missing="$(gawk -F'\t' 'NR == FNR { known[$1] = 1; next } !($1 in known) { print $1 }' "$(catalogue "$slug")" "$WORK/ids" | xargs)"
    [ -z "$missing" ] || die "not in the $slug catalogue: $missing"
fi

{
    printf '%s\n' "$REVIEW_HEADER"
    {
        gawk -F'\t' -v s="$slug" 'FILENAME == ARGV[1] { replaced[$1] = 1; next } FNR > 1 && !($1 == s && ($2 in replaced))' "$WORK/ids" "$file"
        while read -r one; do
            printf '%s\t%s\t%s\t%s\t%s\n' "$slug" "$one" "$decision" "$reason" "$(date +%F)"
        done < "$WORK/ids"
    } | sort -t$'\t' -k1,1 -k2,2n
} > "$WORK/review"
install_file "$WORK/review" "$file"
echo "$decision $(wc -l < "$WORK/ids") in $slug: $reason"
