-- +goose Up
CREATE INDEX stock_holds_active_expiry
    on stock_holds(expires_at, id) WHERE state = 'active';

-- +goose Down
DROP INDEX stock_holds_active_expiry;