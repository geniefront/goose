-- +goose Up
ALTER TABLE stock_holds ADD COLUMN state TEXT NOT NULL DEFAULT 'active'
    CHECK (state IN ('active', 'released'));

-- +goose Down
ALTER TABLE stock_holds DROP COLUMN state;
