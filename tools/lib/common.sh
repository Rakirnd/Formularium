# Shared setup for all scripts. Source it, do not run it.
set -euo pipefail
export LC_ALL=C.UTF-8

LIB="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TOOLS="$(dirname "$LIB")"
# Tests point these at a temporary folder.
ROOT="${FORMULARIUM_ROOT:-$(dirname "$TOOLS")}"
CACHE="${FORMULARIUM_CACHE:-$ROOT/.cache/db2}"

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

die() { echo "ERROR: $*" >&2; exit 1; }

check_build() {
    [[ "$1" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "'$1' is not a complete build version (expected e.g. 1.60.1.71619)"
}

# profession_field <slug> <column number>
profession_field() {
    gawk -F'\t' -v slug="$1" -v col="$2" 'NR > 1 && $1 == slug { print $col; found = 1 } END { exit !found }' \
        "$ROOT/data/professions.tsv" || die "unknown profession '$1' (see data/professions.tsv)"
}

all_professions() { gawk -F'\t' 'NR > 1 { print $1 }' "$ROOT/data/professions.tsv"; }

catalogue() { echo "$ROOT/data/recipes/$1.tsv"; }
sources() { echo "$ROOT/data/sources/$1.tsv"; }

need_catalogue() { [ -f "$(catalogue "$1")" ] || die "no catalogue for '$1'. Run build-recipes.sh first."; }

# Replace a file only once its new content is complete.
# The copy goes next to the target so that the final step is a plain rename.
install_file() {
    mkdir -p "$(dirname "$2")"
    cp "$1" "$2.new.$$"
    mv -f "$2.new.$$" "$2"
}

SOURCE_HEADER=$'recipe_id\ttype\tname\tid\tzone\tx\ty\tfaction\tprice_copper\trequires\torigin\tbuild\tdate'
REVIEW_HEADER=$'profession\trecipe_id\tdecision\treason\tdate'
