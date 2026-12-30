# Reads DB2 CSV exports by column name. Quoted fields may hold commas,
# doubled quotes and line breaks. Set `tables` to the path of tables.tsv.
BEGIN {
    FPAT = "([^,]*)|(\"([^\"]|\"\")*\")"
    while ((getline line < tables) > 0) {
        split(line, part, "\t")
        required[part[1]] = part[2]
    }
    close(tables)
}

function fail(message) {
    print "ERROR: " message > "/dev/stderr"
    failed = 1
    exit 1
}

function unquote(s) {
    if (s ~ /^"/) {
        s = substr(s, 2, length(s) - 2)
        gsub(/""/, "\"", s)
    }
    return s
}

function col(name) { return unquote($(at[name])) }

# Text for a tab-separated file
function clean(s) { gsub(/[\t\r\n]+/, " ", s); return s }

FNR == 1 {
    if (pending != "") fail("table " table " ends in the middle of a record")
    table = FILENAME
    sub(/^.*\//, "", table)
    sub(/\.csv$/, "", table)
}

{
    sub(/\r$/, "")
    # Most lines are complete records without quotes
    if (pending != "" || index($0, "\"")) {
        record = (pending != "") ? pending "\n" $0 : $0
        if (gsub(/"/, "\"", record) % 2) { pending = record; next }
        if (pending != "") { pending = ""; $0 = record }
    }
}

FNR == 1 {
    delete at
    for (i = 1; i <= NF; i++) at[unquote($i)] = i
    n = split(required[table], names, ",")
    if (!n) fail("table " table " is not listed in tables.tsv")
    for (i = 1; i <= n; i++)
        if (!(names[i] in at)) fail("table " table " has no column " names[i])
    next
}
