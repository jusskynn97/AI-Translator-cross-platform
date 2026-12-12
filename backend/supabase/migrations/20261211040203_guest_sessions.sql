BEGIN;

CREATE SCHEMA IF NOT EXISTS translator_private;
REVOKE ALL ON SCHEMA translator_private FROM PUBLIC, anon, authenticated, service_role;

CREATE TABLE IF NOT EXISTS translator_private.guest_sessions (
    access_hash text PRIMARY KEY,
    refresh_hash text NOT NULL UNIQUE,
    access_expires_at timestamptz NOT NULL,
    refresh_expires_at timestamptz NOT NULL,
    device_id text NOT NULL CHECK (char_length(device_id) BETWEEN 1 AND 256),
    platform text NOT NULL CHECK (platform IN ('ANDROID', 'IOS', 'linux', 'windows', 'macos'))
);

ALTER TABLE translator_private.guest_sessions ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE translator_private.guest_sessions FROM PUBLIC, anon, authenticated, service_role;

COMMIT;
