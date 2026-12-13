BEGIN;

CREATE TABLE IF NOT EXISTS translator_private.translation_reports (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    request_id uuid NOT NULL,
    original_text text NOT NULL CHECK (char_length(original_text) BETWEEN 1 AND 5000),
    translated_text text NOT NULL CHECK (char_length(translated_text) BETWEEN 1 AND 20000),
    source_language text NOT NULL CHECK (char_length(source_language) BETWEEN 2 AND 20),
    target_language text NOT NULL CHECK (char_length(target_language) BETWEEN 2 AND 20),
    issue text NOT NULL CHECK (issue IN (
      'incorrectTranslation', 'incompleteTranslation', 'wrongLanguageDetected',
      'grammarOrWordingIssue', 'audioAndTextDoNotMatch', 'offensiveOrUnsafeContent', 'other'
    )),
    details text NOT NULL DEFAULT '' CHECK (char_length(details) <= 2000),
    created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS translation_reports_request_idx
    ON translator_private.translation_reports (request_id);
ALTER TABLE translator_private.translation_reports ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE translator_private.translation_reports FROM PUBLIC, anon, authenticated, service_role;

COMMIT;
