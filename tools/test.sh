#!/usr/bin/env bash
# Usage: test.sh [data|download]   (no argument: both, at the same time)
# Runs all script tests on small fixture tables. Uses no network and never touches real data.
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"
set +e

B1=1.0.0.1
B2=1.0.0.2
passed=0
failed=0

check() { # check <description> <command...>
    local text="$1"; shift
    if "$@"; then passed=$((passed + 1)); echo "ok    $text"; else failed=$((failed + 1)); echo "FAIL  $text"; fi
}
new_root() {
    export FORMULARIUM_ROOT="$WORK/$1" FORMULARIUM_CACHE="$WORK/$1/cache"
    R="$FORMULARIUM_ROOT"
    C="$FORMULARIUM_CACHE"
    mkdir -p "$R/data" "$C"
    cp -r "$TOOLS/fixtures/db2" "$C/$B1"
    cp -r "$TOOLS/fixtures/db2" "$C/$B2"
    printf 'slug\tname\tskill_line\tlua_name\tneeds_output\nfirst-aid\tFirst Aid\t129\tFirstAid\t1\n' > "$R/data/professions.tsv"
}
run() { out="$(bash "$TOOLS/$1" "${@:2}" 2>&1)"; code=$?; }
ok() { [ "$code" -eq 0 ]; }
stopped() { [ "$code" -ne 0 ]; }
says() { [[ "$out" == *"$1"* ]]; }
silent_on() { [[ "$out" != *"$1"* ]]; }
row() { grep -F "$1"$'\t' "$R/data/recipes/first-aid.tsv" | cut -f"$2"; }
is() { [ "$1" == "$2" ] || { echo "      expected '$2', got '$1'"; return 1; }; }
snapshot() { (cd "$R" && find data Formularium -type f 2> /dev/null | sort | xargs md5sum); }
source_for() { run add-source.sh --profession first-aid --recipe "$1" --type "$2" --build $B1 --faction Horde "${@:3}"; }

if [ $# -eq 0 ]; then
    bash "$0" data > "$WORK/data.log" 2>&1 & first=$!
    bash "$0" download > "$WORK/download.log" 2>&1 & second=$!
    wait $first; a=$?
    wait $second; b=$?
    cat "$WORK/data.log" "$WORK/download.log"
    [ $a -eq 0 ] && [ $b -eq 0 ] && echo "ALL TESTS PASSED" || echo "SOME TESTS FAILED"
    exit $((a + b))
fi

test_data() {
echo "-- catalogue"
new_root main
run build-recipes.sh $B1 first-aid
check "builds" ok
check "reports added recipes" says "3 added"
check "leaves out rank spells and other professions" is "$(grep -c '^[0-9]' "$R/data/recipes/first-aid.tsv")" 3
check "records the build" is "$(head -1 "$R/data/recipes/first-aid.tsv")" "# build $B1"
check "reads quotes and commas" is "$(row 201 2)" "Healer's \"Best\", Bandage"
check "reads reagents" is "$(row 201 9)" "2589:2,4338:3"
check "reads teaching item with child skill line" is "$(row 201 10)" "800:40"
check "reads records with line breaks" is "$(row 201 11)" 'Manual: "Best", Bandage'
check "leaves teaching item empty when there is none" is "$(row 200 10)" ""
check "flags unnamed teaching item" says "review   202"

before="$(snapshot)"
run build-recipes.sh $B1 first-aid
check "second run reports no changes" says "0 added, 0 removed, 0 changed"
check "second run leaves files identical" is "$(snapshot)" "$before"

gawk -F, -v OFS=, '{ for (i = NF; i > 1; i--) printf "%s,", $i; print $1 }' "$TOOLS/fixtures/db2/SkillLineAbility.csv" > "$C/$B1/SkillLineAbility.csv"
run build-recipes.sh $B1 first-aid
check "reordered columns give the same result" is "$(snapshot)" "$before"

echo "-- review"
run generate-lua.sh first-aid
check "undecided recipe is not in the addon" is "$(grep -c '\[202\]' "$R/Formularium/Data/FirstAid.lua")" 0
run review-recipe.sh first-aid 202 maybe "x"
check "rejects a bad decision" stopped
run review-recipe.sh first-aid 999 include "x"
check "rejects an unknown recipe" stopped
run review-recipe.sh first-aid 202 exclude "Unused"
check "stores a decision" ok
run build-recipes.sh $B1 first-aid
check "does not ask again" silent_on "review   202"
run check-coverage.sh first-aid
check "counts it as excluded" says "(0 undecided, 1 excluded)"

echo "-- sources"
check "starts with none known" says "Horde: 0 known, 1 partial, 1 unknown"
before="$(snapshot)"
source_for 200 vendor
check "rejects a missing origin" stopped; check "names what is missing" says "missing --origin"
source_for 999 vendor --origin test
check "rejects an unknown recipe" stopped
run add-source.sh --profession first-aid --recipe 200 --type vendor --origin test --build $B1
check "rejects a missing faction" says "missing --faction"
source_for 200 vendor --origin test --faction Neutral
check "rejects a bad faction" says "faction must be"
source_for 200 shop --origin test
check "rejects a bad type" stopped
source_for 200 vendor --origin test --x 120 --y 10
check "rejects coordinates over 100" stopped
source_for 200 vendor --origin test --x 10
check "rejects half a coordinate" stopped
source_for 200 vendor --origin test --price 1.5g
check "rejects a bad price" stopped
check "rejected entries save nothing" is "$(snapshot)" "$before"
source_for 200 vendor --origin test --name 'Bob "Quote" Smith' --zone Durotar --x 12.5 --y 40
check "accepts a source without a price" ok
source_for 200 vendor --origin elsewhere --name 'Bob "Quote" Smith' --zone Durotar --x 12.5 --y 40
check "rejects a duplicate" says "already recorded"
run check-coverage.sh first-aid
check "a Horde source counts for Horde" says "Horde: 1 known, 1 partial, 0 unknown"
check "but not for Alliance" says "Alliance: 0 known, 1 partial, 1 unknown"
check "and is listed as Horde only" says "Horde only     200"
source_for 200 drop --origin test --name Murloc --faction Both
check "accepts a second source" ok
run check-coverage.sh first-aid
check "a source for both factions counts for both" says "Alliance: 1 known, 1 partial, 0 unknown"

echo "-- lua"
run generate-lua.sh first-aid
lua="$R/Formularium/Data/FirstAid.lua"
check "generates" ok
check "escapes quotes" grep -Fq 'name = "Bob \"Quote\" Smith", zone = "Durotar", x = 12.5, y = 40, faction = "Horde" }' "$lua"
check "holds both sources" grep -Fq '{ type = "drop", name = "Murloc", faction = "Both" }, -- test' "$lua"
check "holds the teaching item with its name" grep -Fq '{ 800, 40 }, -- Manual: "Best", Bandage (needs skill 40)' "$lua"
check "names recipes and reagents in comments" grep -Fq -- '-- Reagents: 2 Linen Cloth, 3 item 4338.' "$lua"
check "says when a source is missing" grep -Fq -- '-- Source: partial' "$lua"
check "builds data only when called" grep -Fq 'ns.DataLoaders[129] = function() return {' "$lua"
before="$(snapshot)"
run generate-lua.sh first-aid
check "second run is identical" is "$(snapshot)" "$before"

echo "-- patches"
sed -i 's/^\(201,2589,4338.*,2\),3,/\1,4,/' "$C/$B2/SpellReagents.csv"
sed -i '/^200,/d' "$C/$B2/SpellReagents.csv"
echo '204,2589,0,0,0,0,0,0,0,1,0,0,0,0,0,0,0' >> "$C/$B2/SpellReagents.csv"
echo '6,129,204,1,2,5' >> "$C/$B2/SkillLineAbility.csv"
echo '204,"New Bandage"' >> "$C/$B2/SpellName.csv"
echo '204,24,904' >> "$C/$B2/SpellEffect.csv"
kept="$(md5sum < "$R/data/sources/first-aid.tsv")"
run build-recipes.sh $B2 first-aid
check "reports added" says "added    204 New Bandage"
check "reports removed" says "removed  200 Plain Bandage"
check "reports changed" says "reagents '2589:2,4338:3' -> '2589:2,4338:4'"
check "reports the source left behind" says "orphan   source recorded for recipe 200"
check "keeps that source" is "$(md5sum < "$R/data/sources/first-aid.tsv")" "$kept"

echo "-- failures"
before="$(snapshot)"
sed -i '1s/TriggerType/Renamed/' "$C/$B1/ItemEffect.csv"
run build-recipes.sh $B1 first-aid
check "missing column stops the build" stopped
check "names table and column" says "table ItemEffect has no column TriggerType"
run build-recipes.sh 9.9.9.9 first-aid
check "missing build stops" says "9.9.9.9"
check "failures change nothing" is "$(snapshot)" "$before"

}

test_download() {
echo "-- download (with a stand-in for curl)"
new_root fetch
rm -rf "${C:?}"/*
mkdir -p "$WORK/bin"
cat > "$WORK/bin/curl" <<'STUB'
#!/usr/bin/env bash
echo call >> "$CURL_LOG"
[[ "$*" == *"build=1.0.0.1"* || "$*" == *"build=1.0.0.3"* ]] || exit 22
all="$*"; table="${all##*/db2/}"; table="${table%%/*}"
if [[ "$*" == *"build=1.0.0.3"* && "$table" == SpellEffect ]]; then echo "<html>error page</html>" > "${*: -1}"; exit 0; fi
cp "$FIXTURES/$table.csv" "${*: -1}"
STUB
chmod +x "$WORK/bin/curl"
export CURL_LOG="$WORK/curl.log" FIXTURES="$TOOLS/fixtures/db2" PATH="$WORK/bin:$PATH"
: > "$CURL_LOG"
run fetch-db2.sh $B1
check "downloads every table" is "$(ls "$C/$B1" | wc -l)" "$(wc -l < "$TOOLS/tables.tsv")"
: > "$CURL_LOG"
run fetch-db2.sh $B1
check "second run downloads nothing" is "$(wc -l < "$CURL_LOG")" 0
run fetch-db2.sh 1.0.0.9
check "unavailable build stops and is named" says "1.0.0.9"
check "unavailable build leaves nothing" [ ! -e "$C/1.0.0.9" ]
run fetch-db2.sh 1.0.0.3
check "an error page is rejected" says "unexpected data for SpellEffect"
check "an error page leaves nothing" [ ! -e "$C/1.0.0.3" ]

}

case "$1" in data|download) "test_$1" ;; *) die "usage: test.sh [data|download]" ;; esac
echo
echo "$passed passed, $failed failed"
[ "$failed" -eq 0 ]
