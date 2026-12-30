#!/usr/bin/env bash
# Usage: review-recipe.sh <profession> <recipe id> <include|exclude> <reason>
# Records the user's decision on whether a recipe belongs in the addon.
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

[ $# -eq 4 ] || die "usage: review-recipe.sh <profession> <recipe id> <include|exclude> <reason>"
slug="$1"; id="$2"; decision="$3"; reason="$4"
profession_field "$slug" 1 > /dev/null
need_catalogue "$slug"
[[ "$decision" == include || "$decision" == exclude ]] || die "decision must be include or exclude"
[ -n "$reason" ] || die "a reason is required"
[[ "$reason" != *[$'\t\n\r']* ]] || die "the reason may not contain tabs or line breaks"
gawk -F'\t' -v id="$id" '$1 == id { found = 1 } END { exit !found }' "$(catalogue "$slug")" || die "recipe $id is not in the $slug catalogue"

file="$ROOT/data/review.tsv"
{
    printf '%s\n' "$REVIEW_HEADER"
    {
        [ ! -f "$file" ] || gawk -F'\t' -v s="$slug" -v id="$id" 'NR > 1 && !($1 == s && $2 == id)' "$file"
        printf '%s\t%s\t%s\t%s\t%s\n' "$slug" "$id" "$decision" "$reason" "$(date +%F)"
    } | sort -t$'\t' -k1,1 -k2,2n
} > "$WORK/review"
install_file "$WORK/review" "$file"
echo "$decision $id: $reason"
