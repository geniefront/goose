-- +goose Up
CREATE TABLE stock_items (
    sku TEXT PRIMARY KEY,
    label TEXT NOT NULL,
    on_hand INTEGER NOT NULL CHECK (on_hand >= 0)
);

CREATE TABLE stock_holds (
    id INTEGER PRIMARY KEY,
    sku TEXT NOT NULL REFERENCES stock_items(sku),
    units INTEGER NOT NULL CHECK (units > 0),
    requested_at TEXT NOT NULL,
    expires_at TEXT NOT NULL
);

-- +goose Down
DROP TABLE stock_holds;
DROP TABLE stock_items;
