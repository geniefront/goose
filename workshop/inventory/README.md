# Inventory Hold Queue

New holds reduce the quantity available for release planning. Already released holds
remain visible to support staff and are excluded from the active queue.

Migration 1 creates stock items and hold records. Migration 2 adds a checked state
with a default of active, including existing rows.

Run `bash workshop/inventory/smoke.sh` from the repository root to check the
migration sequence in a temporary local SQLite database. Rolling back migration 2
removes state values while keeping stock and hold rows.
