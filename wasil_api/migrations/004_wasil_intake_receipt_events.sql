-- Add a dedicated immutable receipt event without changing staff review-event semantics.
-- Apply only to the isolated Neon TEST branch.
CREATE TABLE IF NOT EXISTS wasil.intake_receipt_events (
  event_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  intake_id uuid NOT NULL UNIQUE REFERENCES wasil.intake_operations(intake_id),
  source_channel text NOT NULL CHECK (source_channel IN ('wasil_mobile','google_form','website','field_team')),
  actor_kind text NOT NULL DEFAULT 'citizen_intake' CHECK (actor_kind IN ('citizen_intake','system_import')),
  anonymous boolean NOT NULL DEFAULT false,
  received_at timestamptz NOT NULL DEFAULT now()
);
