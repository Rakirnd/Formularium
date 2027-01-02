#!/usr/bin/env bash
# Records where a recipe can be obtained.
# Usage: add-source.sh --profession first-aid --recipe 10840 --type vendor --faction Horde --origin "..." --build 1.60.1.71619
#        [--name NPC] [--id NPC_ID] [--zone ZONE] [--x 12.3 --y 45.6]
#        [--price COPPER] [--requires "Feast of Winter Veil"]
# Factions: Alliance, Horde, Both (who can use this source)
# Types: trainer, vendor, drop (a creature or a dungeon), zone (many creatures, all in one zone), world (many
# creatures in several zones), object (such as a
# chest), quest, automatic, other. import-sources.py has the same rules.
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

declare -A v=([profession]="" [recipe]="" [type]="" [name]="" [id]="" [zone]="" [x]="" [y]="" [faction]="" [price]="" [requires]="" [origin]="" [build]="")
while [ $# -gt 0 ]; do
    key="${1#--}"
    [[ "$1" == --* && -n "$key" && -n "${v[$key]+known}" ]] || die "unknown option '$1'"
    [ $# -ge 2 ] || die "option '$1' needs a value"
    [[ "$2" != *[$'\t\n\r']* ]] || die "'$1' may not contain tabs or line breaks"
    v[$key]="$2"
    shift 2
done

for key in profession recipe type faction origin build; do
    [ -n "${v[$key]}" ] || die "missing --$key"
done
slug="${v[profession]}"
profession_field "$slug" 1 > /dev/null
need_catalogue "$slug"
check_build "${v[build]}"

case "${v[type]}" in trainer|vendor|drop|zone|world|object|quest|automatic|other) ;; *) die "unsupported type '${v[type]}' (use trainer, vendor, drop, zone, world, object, quest, automatic or other)" ;; esac
[ "${v[type]}" != zone ] || [[ -n "${v[zone]}" && -z "${v[name]}${v[id]}${v[x]}" ]] || die "a zone drop needs --zone, and no name, id or coordinates"
case "${v[faction]}" in Alliance|Horde|Both) ;; *) die "faction must be Alliance, Horde or Both" ;; esac
[[ "${v[id]}" =~ ^[0-9]*$ ]] || die "id must be a number"
[[ ! "${v[requires]}" =~ \ -\ (Friendly|Honored|Revered|Exalted)$ ]] || die "a reputation belongs in data/reputations.tsv, not in a source"
[[ "${v[price]}" =~ ^[0-9]*$ ]] || die "price must be a whole number of copper"
[[ ( -z "${v[x]}" && -z "${v[y]}" ) || ( -n "${v[x]}" && -n "${v[y]}" ) ]] || die "give both x and y, or neither"
for key in x y; do
    n="${v[$key]}"
    [ -z "$n" ] || { [[ "$n" =~ ^[0-9]{1,3}(\.[0-9]+)?$ ]] && gawk -v n="$n" 'BEGIN { exit !(n <= 100) }'; } || die "$key must be between 0 and 100"
done

gawk -F'\t' -v id="${v[recipe]}" '$1 == id { found = 1 } END { exit !found }' "$(catalogue "$slug")" \
    || die "recipe ${v[recipe]} is not in the $slug catalogue"

file="$(sources "$slug")"
facts="$(printf '%s\t' "${v[recipe]}" "${v[type]}" "${v[name]}" "${v[id]}" "${v[zone]}" "${v[x]}" "${v[y]}" "${v[faction]}" "${v[price]}" "${v[requires]}")"
if [ -f "$file" ] && cut -f1-10 "$file" | grep -Fxq -- "${facts%$'\t'}"; then
    die "this source is already recorded"
fi

{
    printf '%s\n' "$SOURCE_HEADER"
    {
        [ ! -f "$file" ] || tail -n +2 "$file"
        printf '%s%s\t%s\t%s\n' "$facts" "${v[origin]}" "${v[build]}" "$(date +%F)"
    } | sort -t$'\t' -k1,1n -k2
} > "$WORK/sources"
install_file "$WORK/sources" "$file"
echo "Recorded ${v[type]} source for recipe ${v[recipe]}"
