#!/usr/bin/env bash
# Usage: fetch-db2.sh <build>
# Downloads the game tables for one exact build from wago.tools.
# Tables already downloaded for that build are reused.
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

[ $# -eq 1 ] || die "usage: fetch-db2.sh <build>"
build="$1"
check_build "$build"
target="$CACHE/$build"
downloaded=0
tables=()

while IFS=$'\t' read -r table _; do
    tables+=("$table")
    [ -f "$target/$table.csv" ] && continue
    echo "Downloading $table"
    curl -sSL --fail --retry 2 --max-time 180 -A "formularium-tools/0.1" \
        "https://wago.tools/db2/$table/csv?build=$build" -o "$WORK/$table.csv" \
        || die "could not download $table for build $build. Is that build available?"
    # An error page must never pass as a table
    gawk -v tables="$TOOLS/tables.tsv" -f "$LIB/csv.awk" \
        -e 'END { if (failed) exit 1; if (pending != "") fail("table " table " is incomplete"); if (FNR < 2) fail("table " table " is empty") }' \
        "$WORK/$table.csv" || die "unexpected data for $table in build $build"
    downloaded=$((downloaded + 1))
done < "$TOOLS/tables.tsv"

# Only keep a download when every table arrived
if [ "$downloaded" -gt 0 ]; then
    mkdir -p "$target"
    mv "$WORK"/*.csv "$target/"
fi
echo "Build $build: $downloaded downloaded, $((${#tables[@]} - downloaded)) reused"
