-- B-1626 / D-40: when a refresh token was replaced by rotation (not by sign-out), so a repeat within the grace
-- window can be told apart from a stolen-token reuse.
ALTER TABLE identity_refresh_token ADD COLUMN rotated_at TIMESTAMPTZ;
