BEGIN;

CREATE TABLE IF NOT EXISTS translator_private.feedback (
    id uuid PRIMARY KEY,
    content text NOT NULL CHECK (char_length(content) BETWEEN 1 AND 10000),
    email text CHECK (char_length(email) <= 254),
    created_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE translator_private.feedback ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE translator_private.feedback FROM PUBLIC, anon, authenticated, service_role;

COMMIT;
