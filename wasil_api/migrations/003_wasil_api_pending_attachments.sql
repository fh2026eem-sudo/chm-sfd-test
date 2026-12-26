-- TEST ONLY: temporary attachment staging for the Wasil API.
-- Uploaded bytes remain in Postgres until attached to an intake and scanned.
BEGIN;

CREATE TABLE IF NOT EXISTS wasil.pending_attachments (
  attachment_id uuid PRIMARY KEY,
  original_filename text NOT NULL,
  media_type text NOT NULL,
  size_bytes bigint NOT NULL CHECK (size_bytes > 0 AND size_bytes <= 10485760),
  sha256 text NOT NULL,
  file_bytes bytea NOT NULL,
  intake_id uuid REFERENCES wasil.intake_operations(intake_id),
  created_at timestamptz NOT NULL DEFAULT now(),
  expires_at timestamptz NOT NULL DEFAULT (now() + interval '24 hours')
);

CREATE INDEX IF NOT EXISTS pending_attachments_expiry_idx
  ON wasil.pending_attachments(expires_at);

CREATE INDEX IF NOT EXISTS pending_attachments_intake_idx
  ON wasil.pending_attachments(intake_id);

COMMIT;
