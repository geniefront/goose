-- +goose Up
CREATE INDEX stock_holds_active_sku
    ON stock_holds(sku, requested_at, id) WHERE state = 'active':

CREATE INDEX stock_holds_active_expiry
    ON stock_holds(expires_at, id) WHERE state = 'active';

-- +goose Down
DROP INDEX stock_holds_active_expiry;
DROP INDEX stock_holds_active_sku;