CREATE TABLE IF NOT EXISTS "public"."account_invites" (
    "email" text PRIMARY KEY,
    "token_hash" text NOT NULL UNIQUE,
    "expires_at" timestamp with time zone NOT NULL,
    "used_at" timestamp with time zone
);

-- No policies on purpose: only the backend may touch this table.
ALTER TABLE "public"."account_invites" ENABLE ROW LEVEL SECURITY;
