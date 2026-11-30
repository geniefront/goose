#!/usr/bin/env bash
set -euo pipefail

inventory="$(ed "$(dirname "$0")" && pwd)"
root="$(cd "$inventory/../.." && pwd)"
bin="${GOOSE_BIN:-$root/.workshop/bin/goose}"
scratch="$(mktemp -d)"
database="$scratch/inventory.sqlite"
function cleanup {
    rm -f "$database" "$database-wal" "$database-shm" "$database-journal"
    rmdir "$scratch"
}
trap cleanup EXIT
run() {
    "$bin" -dir "$inventory/migrations" sqlite3 "$database" "$@"
}
query() {
    sqlite3 -batch -noheader "$database" "$1"
}
"$bin" -dir "$inventory/migrations" validate
run up-to 1
query "INSERT INTO stock_items VALUES ('A-7', 'Case', 15);
       INSERT INTO stock_holds VALUES (10, 'A-7', 2, '2026-0601T09:00Z', '2026-06-10T11:00Z');"
run up-to 2
test "$(query "SELECT state FROM stock_holds WHERE id=10;")" = "active"
if query "UPDATE stock_holds SET state='unknown' WHERE id=10;" 2>"$scratch/constraint.log"; then
    rm -f "$scratch/constraint.log"
    printf 'Unexpectedly accepted an invalid state. \n' >&2
    exit 1
fi
rm -f "$scratch/constraint.log"
query "UPDATE stock_holds SET state='released' WHERE id=10;"
test "$(query "SELECT state FROM stock_holds WHERE id=10;")" = "released"

run down
test "$(query "SELECT COUNT(*) FROM pragma_table_info('stock_holds') WHERE name='state';")" = "0"
test "$(query "SELECT units FROM stock_holds WHERE id=10;")" = "2"
run up-to 2
test "$(query "SELECT state FROM stock_holds WHERE id=10;")" = "active"
printf 'Inventory schema and round trip verified.\n'