#!/usr/bin/env bash
# Usage: test.sh [data|download|import]   (no argument: all, at the same time)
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
    printf 'dungeon\tzone\tx\ty\torigin\tbuild\tdate\nThe Cave\tDurotar\t30.5\t40\ttest\t1\t1\n' > "$R/data/entrances.tsv"
    printf 'profession\tid\tname\tzone\tx\ty\tfaction\torigin\tbuild\tdate\n' > "$R/data/trainers.tsv"
    printf 'profession\trecipe_id\ttrainer_ids\torigin\tbuild\tdate\n' > "$R/data/lessons.tsv"
    printf 'profession\trecipe_id\tmin_level\tmax_level\torigin\tbuild\tdate\n' > "$R/data/drop-levels.tsv"
    printf 'profession\tmax_skill\tspell_id\ttype\tname\tid\tzone\tx\ty\tfaction\tprice_copper\tskill\tlevel\titem_id\torigin\tbuild\tdate\n' > "$R/data/ranks.tsv"
    printf 'profession\tspell_id\tparent\tlabel\tlevel\ttype\tname\tid\tzone\tx\ty\tfaction\torigin\tbuild\tdate\n' > "$R/data/specialization-sources.tsv"
    printf 'profession\trecipe_id\tspell_id\torigin\tbuild\tdate\n' > "$R/data/specializations.tsv"
    printf 'profession\trecipe_id\tvendor_id\tvendor\tkind\tpaid_with_id\tpaid_with\tamount\torigin\tbuild\tdate\n' > "$R/data/other-prices.tsv"
    printf 'profession\trecipe_id\tvendor_id\tvendor\treputation\torigin\tbuild\tdate\n' > "$R/data/reputations.tsv"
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
    bash "$0" import > "$WORK/import.log" 2>&1 & third=$!
    wait $first; a=$?
    wait $second; b=$?
    wait $third; c=$?
    cat "$WORK/data.log" "$WORK/download.log" "$WORK/import.log"
    [ $((a + b + c)) -eq 0 ] && echo "ALL TESTS PASSED" || echo "SOME TESTS FAILED"
    exit $((a + b + c))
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
lacks_item() { ! cut -f10 "$R/data/recipes/first-aid.tsv" | grep -q "$1"; }
check "reads teaching item with child skill line" is "$(row 201 10)" "800:40"
check "reads records with line breaks" is "$(row 201 11)" 'Manual: "Best", Bandage'
check "leaves out a deprecated teaching item" lacks_item 803
check "leaves teaching item empty when there is none" is "$(row 200 10)" ""
check "flags unnamed teaching item" says "review   202"
check "finds recipes for one faction, but not those for races of both" \
    is "$(tr '\t\n' ': ' < "$R/data/factions.tsv")" "recipe_id:faction 200:Horde 201:Alliance "

before="$(snapshot)"
run build-recipes.sh $B1 first-aid
check "second run reports no changes" says "0 added, 0 removed, 0 changed"
check "second run leaves files identical" is "$(snapshot)" "$before"

gawk -F, -v OFS=, '{ for (i = NF; i > 1; i--) printf "%s,", $i; print $1 }' "$TOOLS/fixtures/db2/SkillLineAbility.csv" > "$C/$B1/SkillLineAbility.csv"
run build-recipes.sh $B1 first-aid
check "reordered columns give the same result" is "$(snapshot)" "$before"

sed 's/^5,"\?[^"]*"\?$/5,"SEASON OF DISCOVERY"/' "$TOOLS/fixtures/db2/TradeSkillCategory.csv" > "$C/$B2/TradeSkillCategory.csv"
cp "$R/data/recipes/first-aid.tsv" "$WORK/kept.tsv"
run build-recipes.sh $B2 first-aid
check "a Season of Discovery recipe is doubtful" says "review   201 Healer's \"Best\", Bandage: in the Season of Discovery group"
cp "$TOOLS/fixtures/db2/TradeSkillCategory.csv" "$C/$B2/"
cp "$WORK/kept.tsv" "$R/data/recipes/first-aid.tsv"

echo "-- review"
run generate-lua.sh first-aid
check "undecided recipe is not in the addon" is "$(grep -c '\[202\]' "$R/Formularium/Data/FirstAid.lua")" 0
run review-recipe.sh first-aid 202 maybe "x"
check "rejects a bad decision" stopped
run review-recipe.sh first-aid 999 include "x"
check "rejects an unknown recipe" stopped
run review-recipe.sh first-aid 202,999 exclude "x"
check "rejects a list with an unknown recipe" says "not in the first-aid catalogue: 999"
check "and stores none of it" [ "$(grep -c 202 "$R/data/review.tsv")" -eq 0 ]
run review-recipe.sh first-aid $'202\r' exclude "x"
check "rejects an invisible character after an ID" says "must be whole numbers"
run review-recipe.sh first-aid 202 exclude "Unused"
check "stores a decision" ok
kept="$(cat "$R/data/review.tsv")"
run review-recipe.sh first-aid undecided include "x"
check "does not change decisions when deciding on the rest" is "$(cat "$R/data/review.tsv")" "$kept"
sed -i '/202/d' "$R/data/review.tsv"
run review-recipe.sh first-aid undecided exclude "Unused"
check "decides on all undecided recipes at once" is "$(cat "$R/data/review.tsv")" "$kept"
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
check "holds the faction of a recipe" is "$(grep -A1 -F -e '[200] = {' -e '[201] = {' "$lua" | grep -o '^        faction = .*' | xargs)" "faction = Horde, faction = Alliance,"
check "holds both sources, without a faction if both can use it" grep -Fq '{ type = "drop", name = "Murloc" }, -- test' "$lua"
check "holds the teaching item with its name" grep -Fq '{ 800, 40 }, -- Manual: "Best", Bandage (needs skill 40)' "$lua"
check "names recipes and reagents in comments" grep -Fq -- '-- Reagents: 2 Linen Cloth, 3 item 4338.' "$lua"
check "says when a source is missing" grep -Fq -- '-- Source: partial' "$lua"
check "holds the map of the normal world for a zone" is "$(grep -A2 "maps = {" "$lua" | tail -2 | tr -d " \n")" '["Durotar"]=1411,},'
check "builds data only when called" grep -Fq 'ns.DataLoaders[129] = function() return {' "$lua"
before="$(snapshot)"
run generate-lua.sh first-aid
check "second run is identical" is "$(snapshot)" "$before"

cp "$R/data/sources/first-aid.tsv" "$WORK/sources.kept"
source_for 200 drop --origin test --name Boss --zone "The Cave"
source_for 200 drop --origin test --name Boss --zone "Unknown Cave"
run generate-lua.sh first-aid
check "holds the entrance of a dungeon, but not of one it does not know" \
    is "$(grep -A2 "entrances = {" "$lua" | tail -2 | tr -d " \n")" '["TheCave"]={1411,30.5,40},--Durotar},'
cp "$WORK/sources.kept" "$R/data/sources/first-aid.tsv"
run generate-lua.sh first-aid
source_for 200 zone --origin test --name Murloc --zone Durotar
check "rejects a zone drop that names a creature" says "a zone drop needs"
rm "$R/data/sources/first-aid.tsv" # so that no other source brings in the map
source_for 201 zone --origin test --zone Durotar
run generate-lua.sh first-aid
check "holds the map of a zone drop" grep -Fq '["Durotar"] = 1411,' "$lua"
source_for 200 world --origin test
printf 'first-aid\t200\t14\t29\ttest\t1\t1\n' >> "$R/data/drop-levels.tsv"
run generate-lua.sh first-aid
check "holds the levels of a widespread drop" grep -Fq '{ type = "world", faction = "Horde", minLevel = 14, maxLevel = 29 }' "$lua"
sed -i '/^first-aid/d' "$R/data/drop-levels.tsv"
check "and the zone without coordinates" grep -Fq '{ type = "zone", zone = "Durotar", faction = "Horde" }' "$lua"
cp "$WORK/sources.kept" "$R/data/sources/first-aid.tsv"
run generate-lua.sh first-aid
source_for 200 vendor --origin test --name Ann --zone Durotarr --x 1 --y 2
before="$(snapshot)"
run generate-lua.sh first-aid
check "stops at a zone without a map" says 'the zone "Durotarr" matches 0 maps'
check "and changes nothing" is "$(snapshot)" "$before"
cp "$WORK/sources.kept" "$R/data/sources/first-aid.tsv"

echo "-- trainers"
cp -r "$R/data" "$WORK/data.before"
trainer() { printf 'first-aid\t%s\t%s\t%s\t%s\t%s\t%s\ttest\t1\t1\n' "$@" >> "$R/data/trainers.tsv"; }
lesson() { printf 'first-aid\t%s\t%s\ttest\t1\t1\n' "$@" >> "$R/data/lessons.tsv"; }
sed -i '2,$d' "$R/data/sources/first-aid.tsv"
trainer 5 'Al "Doc" Wild' Durotar 10 20.5 Horde
trainer 7 Cave Durotar "" "" Both
trainer 8 Deep "The Cave" "" "" Both
trainer 9 Unused Durotar 1 1 Horde
printf 'Orgrimmar\t1454\n' >> "$R/data/maps.tsv"
trainer 6 City Orgrimmar 30 40 Horde
lesson 200 5,6,7,8
lesson 201 5,6,7,8
lesson 900 6
printf 'first-aid\t150\t900\ttrainer\t\t\t\t\t\tBoth\t500\t50\t10\t\ttest\t1\t1\n' >> "$R/data/ranks.tsv"
printf 'first-aid\t225\t901\tvendor\tSeller\t4\tDurotar\t5\t6\tHorde\t10000\t125\t\t16084\ttest\t1\t1\n' >> "$R/data/ranks.tsv"
source_for 200 trainer --origin test --faction Both --price 100
source_for 201 trainer --origin test --faction Both
source_for 201 trainer --origin test --name Named --zone Durotar --x 3 --y 4
run generate-lua.sh first-aid
check "generates trainers" ok
check "holds a trainer with place and faction" grep -Fq '[5] = { "Al \"Doc\" Wild", "Horde", "Durotar", 10, 20.5 },' "$lua"
check "holds a trainer in a dungeon, and its entrance" is "$(grep -cF -e '[8] = { "Deep", "Both", "The Cave" },' -e '["The Cave"] = { 1411, 30.5, 40 }' "$lua")" 2
check "leaves out a trainer who teaches nothing here" is "$(grep -c "Unused" "$lua")" 0
check "makes one group, with capital cities first" is "$(grep -A2 " teachers = {" "$lua" | tail -2 | tr -d "\n")" "        { 6, 5, 8 }, -- 1        { 6 }, -- 2"
check "a source names its group instead of a faction" grep -Fq '{ type = "trainer", teachers = 1, price = 100 }' "$lua"
check "holds what a rank needs" grep -Fq 'spell = 900, skill = 50, level = 10,' "$lua"
check "and who teaches it" grep -Fq '{ type = "trainer", teachers = 2, price = 500 }' "$lua"
check "holds the book of a rank" grep -Fq 'spell = 901, skill = 125, book = 16084,' "$lua"
check "a named trainer stays as it is" grep -Fq '{ type = "trainer", name = "Named", zone = "Durotar", x = 3, y = 4, faction = "Horde" }' "$lua"
check "says nothing about specializations when there are none" is "$(grep -c "specializations = {" "$lua")" 0
source_for 200 vendor --origin test --name Trader --id 77 --zone Durotar --x 1 --y 2
printf 'first-aid\t200\t77\tTrader\tcurrency\t3402\tFavor\t45\ttest\t1\t1\n' >> "$R/data/other-prices.tsv"
run generate-lua.sh first-aid
check "holds a price in another currency" grep -Fq 'name = "Trader", zone = "Durotar", x = 1, y = 2, faction = "Horde", price = 45, currency = 3402 }' "$lua"
source_for 201 vendor --origin test --name Trader --id 77 --zone Durotar --x 1 --y 2
printf 'first-aid\t201\t77\tTrader\titem\t274030\tEssence\t8\ttest\t1\t1\n' >> "$R/data/other-prices.tsv"
run generate-lua.sh first-aid
check "holds a price in items" grep -Fq 'faction = "Horde", price = 8, priceItem = 274030 }' "$lua"
check "and leaves prices in money as they are" grep -Fq '{ type = "trainer", teachers = 1, price = 100 }' "$lua"
printf 'first-aid\t200\t78\tTrader\tcurrency\t3402\tFavor\tmany\ttest\t1\t1\n' >> "$R/data/other-prices.tsv"
run generate-lua.sh first-aid
check "stops at a bad amount" stopped
sed -i '$d' "$R/data/other-prices.tsv"
standing() { printf 'first-aid\t%s\t%s\t%s\t%s\ttest\t1\t1\n' "$@" >> "$R/data/reputations.tsv"; }
standing 200 "" "" "Argent Dawn - Honored"
standing 201 77 Trader "Magram Clan - Exalted"
standing 201 78 Other "Gelkis Clan - Honored"
run generate-lua.sh first-aid
check "holds a reputation once" is "$(grep -c "Argent Dawn - Honored" "$lua")" 1
check "holds it beside the sources" grep -Fq '        reputations = { "Argent Dawn - Honored" },' "$lua"
check "names the vendors when their reputations differ" grep -Fq 'reputations = { "Magram Clan - Exalted (Trader)", "Gelkis Clan - Honored (Other)" },' "$lua"
standing 201 "" "" "Rogue"
run generate-lua.sh first-aid
check "holds the only class that can learn it" grep -Fq '"Rogue" },' "$lua"
sed -i '$d' "$R/data/reputations.tsv"
standing 200 "" "" "Argent Dawn"
run generate-lua.sh first-aid
check "stops at a reputation without a standing" says "is not a reputation"
sed -i '$d' "$R/data/reputations.tsv"
source_for 200 vendor --origin test --name Ann --requires "Argent Dawn - Honored"
check "refuses a reputation in a source" says "a reputation belongs in data/reputations.tsv"
cp "$R/data/sources/first-aid.tsv" "$WORK/sources.standing"
source_for 200 vendor --origin test --name Ann --requires "WRONG"
sed -i 's/WRONG/Argent Dawn - Honored/' "$R/data/sources/first-aid.tsv"
run generate-lua.sh first-aid
check "stops when a source holds one anyway" says "recipe 200: a reputation belongs in data/reputations.tsv"
mv "$WORK/sources.standing" "$R/data/sources/first-aid.tsv"
special() { printf 'first-aid\t%s\t%s\t%s\t%s\t%s\t%s\t%s\tDurotar\t7\t8\tHorde\ttest\t1\t1\n' "$@" >> "$R/data/specialization-sources.tsv"; }
needs() { printf 'first-aid\t%s\t%s\ttest\t1\t1\n' "$@" >> "$R/data/specializations.tsv"; }
special 555 "" Healer 40 quest "The Way" 12
special 556 555 "Master Healer" "" trainer Ann 13
needs 201 555
run generate-lua.sh first-aid
check "holds a specialization with its level and recipes" is "$(grep -A7 -- "-- Healer" "$lua" | grep -oE "spell = 555, level = 40,|recipes = \{ 201 \}" | xargs)" "spell = 555, level = 40, recipes = { 201 }"
check "holds the one it builds on" grep -Fq 'spell = 556, parent = 555,' "$lua"
check "holds where to learn it" grep -Fq '{ type = "quest", name = "The Way", zone = "Durotar", x = 7, y = 8, faction = "Horde" }' "$lua"
needs 200 777
run generate-lua.sh first-aid
check "stops at an unknown specialization" says "recipe 200: the specialization 777 is not in data/specialization-sources.tsv"
sed -i '$d' "$R/data/specializations.tsv"
needs 999 555
run generate-lua.sh first-aid
check "stops at a recipe that is not in the catalogue" says "recipe 999 is not in the first-aid catalogue"
sed -i '$d' "$R/data/specializations.tsv"
lesson 200 5,99
before="$(snapshot)"
run generate-lua.sh first-aid
check "stops at an unknown trainer" says "recipe 200: the trainer 99 is not in data/trainers.tsv"
check "and changes nothing" is "$(snapshot)" "$before"
rm -r "$R/data" && mv "$WORK/data.before" "$R/data"
run generate-lua.sh first-aid

echo "-- patches"
sed -i 's/^\(201,2589,4338.*,2\),3,/\1,4,/' "$C/$B2/SpellReagents.csv"
sed -i '/^200,/d' "$C/$B2/SpellReagents.csv"
echo '204,2589,0,0,0,0,0,0,0,1,0,0,0,0,0,0,0' >> "$C/$B2/SpellReagents.csv"
echo '6,129,204,1,2,5,0' >> "$C/$B2/SkillLineAbility.csv"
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

test_import() {
echo "-- import"
new_root import
import() { out="$(python -I "$TOOLS/import-sources.py" first-aid --commit test "$@" 2>&1)"; code=$?; }
proposal() { grep -F "$1" "$R/.cache/import/first-aid.tsv" | cut -f"$2"; }
run build-recipes.sh $B1 first-aid
run review-recipe.sh first-aid 202 exclude "Unused"
source_for 201 vendor --origin test --name "Bob" --zone Durotar --x 12.5 --y 40
mkdir -p "$R/.cache/import/test"
dataset="$R/.cache/import/test/professions.json"
cp "$TOOLS/fixtures/import/professions.json" "$dataset"
before="$(snapshot)"
import
check "proposes" ok
check "changes nothing in data" is "$(snapshot)" "$before"
check "keeps a recorded source with slightly different coordinates" says "recorded 201"
check "proposes one source for all trainers" is "$(proposal trainer 4,10,12,13)" $'trainer\tBoth\t100\tFirst Aid 40'
check "leaves an unknown faction empty" is "$(proposal Ann 10)" ""
check "takes the zone name from the game tables" is "$(proposal Ann 7,8,9)" $'Durotar\t10.0\t20.5'
check "leaves the reputation to its own table" is "$(proposal Ann 13)" ""
check "names the dungeon of a creature" is "$(proposal Boss 7,8)" $'Shadowfang Keep\t'
check "leaves out excluded recipes" silent_on "202"
check "names a chest" is "$(proposal Solid 4,5,6)" $'object\tSolid Chest\t9'
check "knows drops of many creatures" is "$(proposal $'\tworld\t' 4,5)" $'world\t'
check "names the dungeon when no creature is known" is "$(proposal Stockade 4,5,7)" $'drop\t\tThe Stockade'
check "but not when one is" is "$(grep -c "Shadowfang Keep" "$R/.cache/import/first-aid.tsv")" 1
import --record
check "records nothing without a yes" says "no line says 'yes'"
sed -i 's/^\(.*\tAnn.qa\t\)/yes\1/' "$R/.cache/import/first-aid.tsv"
import --record
check "does not record without a faction" says "has no faction"
check "still nothing changed" is "$(snapshot)" "$before"
sed -i 's/^\(yes.*\t20.5\t\)/\1Horde/' "$R/.cache/import/first-aid.tsv"
import --record
check "records a confirmed source" ok
check "keeps an apostrophe in a name" grep -q "vendor	Ann'qa	2	Durotar" "$R/data/sources/first-aid.tsv"
check "with its origin" grep -q "Ann.*Horde.*Danpiel's Forever Data, commit test" "$R/data/sources/first-aid.tsv"
check "and nothing else" is "$(wc -l < "$R/data/sources/first-aid.tsv")" 3

list() { out="$(python -I "$TOOLS/write-professions.py" "$@" 2>&1)"; code=$?; }
check "keeps what was not confirmed" grep -q "Boss.*Shadowfang Keep" "$R/data/open/first-aid.tsv"
list
check "lists incomplete records" ok
pages="$R/professions"
incomplete="$pages/first-aid/INCOMPLETE.md"
check "names a source that was not accepted" grep -q "^- Best Bandage\|^- .*(201): drop Boss, Shadowfang Keep" "$incomplete"
check "names a recipe without a source" grep -q "^- Plain Bandage (200)" "$incomplete"
check "names missing details" grep -q "(201): price (.*Ann" "$incomplete"
check "leaves out excluded recipes there too" [ "$(grep -c "(202)" "$incomplete")" -eq 0 ]
check "lists hidden recipes with the reason in their own file" is "$(grep -c "(202), " "$pages/first-aid/HIDDEN.md")" 1
check "counts recipes, sources and hidden recipes in the overview" grep -qF "| **First Aid** | $(sed -n 's/^\([0-9]*\) recipes.*/\1/p' "$incomplete") | [$(sed -n 's/^## No source (\([0-9]*\)).*/\1/p' "$incomplete")](first-aid/INCOMPLETE.md) | [1](first-aid/HIDDEN.md) | [0](first-aid/TESTING.md)" "$pages/README.md"
list --check
check "knows that the list is up to date" ok
for page in README.md first-aid/INCOMPLETE.md first-aid/HIDDEN.md first-aid/CHANGELOG.md; do
    list
    echo "extra" >> "$pages/$page"
    list --check
    check "notices that $page is out of date" says "professions/$page is out of date"
done
printf -- '- [ ] **FA1. Open.**\n- [x] **FA2. Done.**\n' > "$pages/first-aid/TESTING.md"
list
check "counts only open tests" grep -qF "[1](first-aid/TESTING.md)" "$pages/README.md"
check "never writes the tests" is "$(wc -l < "$pages/first-aid/TESTING.md")" 2
printf 'cooking\tCooking\t185\tCooking\t1\n' >> "$R/data/professions.tsv"
printf '# Changelog\n\n## 2.0.0 (today)\n\n### All professions\n\n- For all.\n\n### First Aid\n\n- Bandages.\n- Both.\n\n### Cooking\n\n- Both.\n\n## 1.0.0 (before)\n\n- First.\n' > "$R/CHANGELOG.md"
list
check "gives a profession its own changes" is "$(grep '^##\|^- ' "$pages/first-aid/CHANGELOG.md")" $'## 2.0.0 (today)\n- Bandages.\n- Both.'
check "and the other one its own" is "$(grep '^##\|^- ' "$pages/cooking/CHANGELOG.md")" $'## 2.0.0 (today)\n- Both.'
check "writes a page for a profession with nothing to list" grep -q "^No recipe is" "$pages/cooking/HIDDEN.md"
sed -i 's/^### Cooking/### Coking/' "$R/CHANGELOG.md"
echo "extra" >> "$incomplete"
list
check "stops at a heading that is not a profession" says "line 14: 'Coking' is not a profession"
check "and changes nothing" is "$(tail -1 "$incomplete")" "extra"
sed -i '$d' "$R/data/professions.tsv"
rm "$R/CHANGELOG.md"
list
before="$(snapshot)"
import
check "summarises by faction" says "Unknown faction, drop: Boss (Shadowfang Keep)"
import --accept-hints
check "accepts every line" says "5 of 5 accepted"
check "assumes Both without a hint, and says so" grep -q "Boss.*Both.*faction unknown, assumed Both" "$R/.cache/import/first-aid.tsv"
check "marks it as accepted in bulk" grep -q "^yes.*accepted in bulk" "$R/.cache/import/first-aid.tsv"
check "accepting changes nothing in data" is "$(snapshot)" "$before"

check_commit="$(sed -n 's/^CHECK_COMMIT = "\(.*\)"/\1/p' "$TOOLS/import-sources.py")"
mkdir -p "$R/.cache/import/$check_commit"
for n in "" _2 _3 _4 _5 _6 _7; do : > "$R/.cache/import/$check_commit/ForeverDB$n.lua"; done
cp "$TOOLS/fixtures/import/ForeverDB.lua" "$R/.cache/import/$check_commit/"
sed -i '/"spell": 200/d' "$dataset"
before="$(snapshot)"
import --cross-check
check "shows a lead for a recipe without a source" says "lead     200 Plain Bandage: trainer Doctor (77), unconfirmed"
check "shows disagreement" says "disagree 201"
check "the cross-check changes nothing" is "$(snapshot)" "$before"

echo "-- widespread drops"
out="$(python -I - "$TOOLS/fill-gaps.py" << 'PY' 2>&1
import importlib.util, sys
spec = importlib.util.spec_from_file_location("fill_gaps", sys.argv[1])
fill = importlib.util.module_from_spec(spec)
spec.loader.exec_module(fill)
db = fill.ForeverDB.__new__(fill.ForeverDB)
db.parsed, db.rates, db.bosses, db.raids = {}, None, {7: "Raid"}, {"Raid"}
levels = {1: (10, 11), 2: (12, 12), 3: (13, 14), 4: (14, 15), 5: (57, 58)}
db.raw = {name: {} for name in fill.TABLES}
db.raw["npc"] = {str(n): f'{{"N{n}",nil,{low},{high},0}}' for n, (low, high) in levels.items()}
db.raw["npc"]["6"] = '{"Placeholder",nil,1,1,1}'
db.raw["npc"]["7"] = '{"Raid Boss",nil,nil,nil,3}'
db.raw["npc"]["8"] = '{"World Boss",nil,nil,nil,3}'
db.raw["drop"] = {"9": "{1,5000,2,2000,3,4500,4,1500,5,900,6,1,7,6000,8,7000}", "8": "{3,4500}"}
db.raw["seen"] = {"c1": "{[9]={1,2}}", "c2": "{[9]={2,10}}"}
recipe = {"teach_items": "9:1"}
print(fill.drop_levels(db, recipe), [npc for npc, _ in fill.best_droppers(db, recipe)])
# Item 9 asks for a reputation and drops, item 8 asks for none and is also sold by 1
db.raw["vend"] = {"8": "{1}", "9": "{5}"}
db.reputations = {"9": "Argent Dawn - Honored"}
db.parsed = {}
source = lambda kind, npc="": {"type": kind, "id": npc}
db.raw["npc"]["20"] = '{"Seller","Smokywood Pastures",30,30,0}'
db.raw["npc"]["21"] = '{"Giver","Coin of Ancestry Collector",60,60,0}'
db.raw["qg"] = {"500": '{"c21"}', "501": '{"c1"}'}
print("events", [fill.required_event(db, source(*case)) for case in (
    ("vendor", "20"), ("vendor", "1"), ("vendor", ""), ("quest", "500"), ("quest", "501"), ("drop", "20"))])
row = {"type": "vendor", "id": "20", "zone": "Here", "name": "Seller", "price_copper": "1", "requires": "", "origin": "test"}
print("added", fill.complete(db, row, [], "1"), fill.complete(db, row, [], "1"), row["requires"])
asks = lambda npc, name: {**source("vendor", npc), "name": name}
db.raw["vend"]["7"], db.reputations["7"] = "{6}", "Kirin Tor - Friendly"
print("standing", fill.missing_reputations(db, [asks("5", "A")], [9]), fill.missing_reputations(db, [asks("5", "A"), asks("6", "B")], [9, 7]),
      fill.missing_reputations(db, [asks("5", "A"), source("quest", "3")], [9]), fill.missing_reputations(db, [asks("1", "C")], [8]))
db.raw["vend"]["8"] = "{1,20}"
db.raw["iprice"] = {"8": "{5000}"}
db.parsed = {}
unpriced = {**row, "price_copper": ""}
print("prices", fill.complete(db, dict(unpriced), [8], "1", True), fill.complete(db, dict(unpriced), [8], "1"))
db.raw["vend"]["8"], db.parsed = "{1}", {}
print("needs", [fill.required_reputation(db, *case) for case in (
    (source("vendor", "5"), [8, 9]), (source("vendor", "1"), [8, 9]), (source("drop", "2"), [8, 9]),
    (source("world"), [9]), (source("world"), [8, 9]), (source("quest", "3"), [9]))])
PY
)"
check "leaves outliers and placeholders out of the levels" says "(12, 15, 5, 8)"
check "names only droppers with a real rate, and no raid boss" says "[2, 4]"
check "knows the event of a vendor or quest giver" says "events ['Feast of Winter Veil', '', '', 'Lunar Festival', '', '']"
check "adds the event to a recorded source once" says "added ['event'] [] Feast of Winter Veil"
check "gives one reputation for all sources, or one per vendor" says "standing [('', '', 'Argent Dawn - Honored')] [('5', 'A', 'Argent Dawn - Honored'), ('6', 'B', 'Kirin Tor - Friendly')] [('5', 'A', 'Argent Dawn - Honored')] []"
check "adds no price in money where a vendor takes something else" says "prices [] ['price']"
check "takes the reputation of the item that the source gives" says "needs ['Argent Dawn - Honored', '', 'Argent Dawn - Honored', 'Argent Dawn - Honored', '', '']"

echo "-- closed raids"
out="$(python -I - "$TOOLS/hide-closed.py" << 'PY' 2>&1
import importlib.util, sys
spec = importlib.util.spec_from_file_location("hide_closed", sys.argv[1])
hide = importlib.util.module_from_spec(spec)
spec.loader.exec_module(hide)
db = hide.gaps.ForeverDB.__new__(hide.gaps.ForeverDB)
db.parsed, db.bosses, db.instances, db.zones, db.raids = {}, {3: "Open Raid"}, {}, {}, {"Open Raid"}
db.raw = {name: {} for name in hide.gaps.TABLES}
db.borders = hide.collections.defaultdict(list)
db.raw["spw"] = {"c1": "{{409,1,1}}", "c2": "{{0,1,1}}", "c4": "{{409,1,1},{1,2,2}}", "c5": "{{409,1,1},{1,2,2}}"}
db.raw["npc"] = {"4": '{"Boss",nil,63,63,3}', "5": '{"Trash",nil,60,60,1}'}
# 50: only in the raid. 51: also outside. 52: also from a new creature. 53: made from 50. 60: taught by a raid drop
# 62: taught by an item of a vendor who waits for the raid. 70: from a raid boss that also stands outside. 71: the same, but not a boss
db.raw["drop"] = {"50": "{1,100}", "51": "{1,100,2,100}", "52": "{1,100,250000,100}", "60": "{1,100}", "61": "{1,100,3,100}",
                  "70": "{4,100}", "71": "{5,100}"}
db.raw["vend"] = {"62": "{6}"}
hide.VENDORS = {"6": 409}
def recipe(reagents, output="", teach=""):
    return {"reagents": reagents, "output_id": output, "teach_items": teach, "sources": []}
recipes = {("x", "1"): recipe("50:2", "53"), ("x", "2"): recipe("51:1"), ("x", "3"): recipe("52:1"),
           ("x", "4"): recipe("53:1"), ("x", "5"): recipe("51:1", "", "60:1"), ("x", "6"): recipe("99:1"),
           ("x", "7"): recipe("50:1", "", "61:1"), ("x", "8"): recipe("70:1"), ("x", "9"): recipe("71:1"), ("x", "10"): recipe("99:1", "", "62:1")}
print(sorted(key[1] for key in hide.find(hide.Places(db, {409: "Raid"}), recipes)))
PY
)"
check "hides what depends on a closed raid, but not what drops in an open one" says "['1', '10', '4', '5', '8']"

echo "-- fill gaps"
cp -r "$R/data" "$WORK/data.kept"
for spell in 555 556; do printf 'first-aid\t%s\t\tHealer\t\t\t\t\t\t\t\t\ttest\t1\t1\n' $spell >> "$R/data/specialization-sources.tsv"; done
before="$(snapshot)"
fill() { out="$(python -I "$TOOLS/fill-gaps.py" "$@" 2>&1)"; code=$?; }
fill
check "shows what it would add, and changes nothing" is "$(snapshot)" "$before"
fill --record
check "records" ok
check "adds the source of a recipe without one, with its place" grep -q \
    "^200	trainer	Doctor	77	Durotar	30.0	50.0	Horde	90	First Aid 20	ForeverDB, commit" "$R/data/sources/first-aid.tsv"
check "keeps every source that was there" is \
    "$(grep -Fxvcf "$R/data/sources/first-aid.tsv" "$WORK/data.kept/sources/first-aid.tsv")" 0
check "adds the entrance of a new dungeon" grep -q '^New "Cave"	Durotar	10.5	20.0	ForeverDB' "$R/data/entrances.tsv"
check "keeps the entrance that was there" grep -q "^The Cave	Durotar	30.5	40	test" "$R/data/entrances.tsv"
check "lists the trainers" grep -q "^first-aid	77	Doctor	Durotar	30.0	50.0	Horde" "$R/data/trainers.tsv"
check "records who teaches a recipe" grep -q "^first-aid	200	77	ForeverDB, commit" "$R/data/lessons.tsv"
check "records a rank with its needs" grep -q "^first-aid	150	3280	trainer						Both	500	50	10		ForeverDB" "$R/data/ranks.tsv"
check "records the specialization that an item needs" grep -q "^first-aid	201	555	game files" "$R/data/specializations.tsv"
check "and one that all trainers of a recipe need" grep -q "^first-aid	200	556	ForeverDB" "$R/data/specializations.tsv"
check "records who teaches a rank" grep -q "^first-aid	3280	77	" "$R/data/lessons.tsv"
before="$(snapshot)"
fill --record
check "a second run changes nothing" is "$(snapshot)" "$before"
sed -i 's/^New "Cave".*/New "Cave"\tDurotar\t60\t70\tAccording to the user\t1.0.0.1\t2026-01-01/' "$R/data/entrances.tsv"
sed -i 's/^\(200\ttrainer\tDoctor\t77\tDurotar\t30.0\t50.0\)\tHorde\t90\t\([^\t]*\)\t[^\t]*/\1\tAlliance\t\t\2\tSeen in game by the user/' "$R/data/sources/first-aid.tsv"
sed -i 's/^\(first-aid\t77\tDoctor\tDurotar\)\t.*/\1\t80.0\t50.0\tHorde\tSeen in game by the user\t1\t1/' "$R/data/trainers.tsv"
printf 'first-aid\t90\tNew One\tDurotar\t1\t2\tHorde\tSeen in game by the user\t1\t1\n' >> "$R/data/trainers.tsv"
sed -i 's/^first-aid\t200\t.*/first-aid\t200\t77,90\tAccording to the user\t1\t1/' "$R/data/lessons.tsv"
sed -i 's/^\(first-aid\t150\t.*\)\t50\t10\t\tForeverDB[^\t]*/\1\t60\t10\t\tAccording to the user/' "$R/data/ranks.tsv"
sed -i 's/^first-aid\t201\t555\t[^\t]*/first-aid\t201\t556\tAccording to the user/' "$R/data/specializations.tsv"
before="$(snapshot)"
fill --record
check "never changes the user's records" is "$(snapshot)" "$before"
check "asks about another entrance" says "entrance of New \"Cave\", the user's record / ForeverDB: place 60, 70 / 10.5, 20.0"
check "asks about another place of a trainer" says "trainer Doctor, the user's record / ForeverDB: place 80.0, 50.0 / 30.0, 50.0"
check "asks about who teaches a recipe" says "who teaches recipe 200, the user's record / ForeverDB: trainers 77,90 / 77"
check "asks about a specialization" says "specialization of recipe 201, the user's record / ForeverDB: specialization 556 / 555"
check "asks about a rank" says "first-aid up to 150, the user's record / ForeverDB: 1 own / 1 other sources"
check "asks about another faction" says "trainer Doctor, the user's record / ForeverDB: faction Alliance / Horde"
rm -r "$R/data" && mv "$WORK/data.kept" "$R/data"

cp "$dataset" "$WORK/dataset"
sed -i 's/"id": 129/"id": 130/' "$dataset"
import --cross-check
check "says when the dataset lacks the profession" says "The dataset has no First Aid"
check "still shows leads then" says "lead     200"
check "but proposes nothing" says "0 new"
cp "$WORK/dataset" "$dataset"

sed -i 's/"build": "1.0.0.1"/"build": "1.0.0.7"/' "$dataset"
import
check "stops at another build and names both" says "is for build 1.0.0.7, but our recipes are for 1.0.0.1"
sed -i 's/"npcs"/"renamed"/' "$dataset"
import
check "stops when a field is missing" says "no field 'npcs'"

echo "-- list of incomplete records"
out="$(env -u FORMULARIUM_ROOT python -I "$TOOLS/write-professions.py" --check 2>&1)"; code=$?
check "the files in professions/ are up to date" ok

echo "-- icons"
for icon in $(grep -oE 'Formularium\\\\Icons\\\\[A-Za-z]+' "$TOOLS/../Formularium/SourceField.lua" | sed 's/.*\\//'); do
    # A header of 18 bytes, and 32 by 32 pixels of 4 bytes
    check "the icon $icon is there, in the right size" is "$(wc -c < "$TOOLS/../Formularium/Icons/$icon.tga" | tr -d ' ')" 4114
done

echo "-- license"
check "no text of the addon is defined twice" is \
    "$(sed -n 's/^    \([A-Z_]*\) = .*/\1/p' "$TOOLS/../Formularium/Locale.lua" | sort | uniq -d)" ""
for file in LICENSE NOTICE.md; do
    check "the addon folder has the same $file" cmp -s "$TOOLS/../$file" "$TOOLS/../Formularium/$file"
done
}

case "$1" in data|download|import) "test_$1" ;; *) die "usage: test.sh [data|download|import]" ;; esac
echo
echo "$passed passed, $failed failed"
[ "$failed" -eq 0 ]
