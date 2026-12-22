-- Fuel N Free Time: additive merchant account → platform workspace alignment.
-- DO NOT apply SDK identity 0003_accounts_ssot.sql here:
-- FNF.accounts is the merchant/application workspace, while platform.accounts
-- is identity SSOT. Existing FNF IDs, membership roles and Stripe rows stay put.
--
-- One-time migration. Installed hosts should use schema versions rather than
-- re-running ALTER TABLE on an already migrated store.
ALTER TABLE accounts ADD COLUMN meta_json TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(meta_json));

-- Verified mapping in IAM D1: workspaces.id = 'ws_fuelnfreetime',
-- workspaces.github_repo = SamPrimeaux/fuelnfreetime.
-- Keep this cross-database reference as descriptive metadata: no fake FK
-- and no implied Stripe customer/tenant ownership.
UPDATE accounts
SET meta_json = json_set(
  meta_json,
  '$.app_owner', 1,
  '$.platform_workspace_id', 'ws_fuelnfreetime',
  '$.company_id', 'co_fuelnfreetime',
  '$.account_model', 'merchant_workspace'
), updated_at = unixepoch()
WHERE id = 'ede6590ac0d2fb7daf155b35653457b2'
  AND account_key = 'fuelnfreetime'
  AND status = 'active';

-- Validate one unambiguous owner and a valid cross-platform mapping.
SELECT CASE
 WHEN (SELECT COUNT(*) FROM accounts WHERE status='active' AND json_extract(meta_json,'$.app_owner') = 1)=1
  AND EXISTS (
    SELECT 1 FROM accounts
    WHERE id='ede6590ac0d2fb7daf155b35653457b2'
      AND json_extract(meta_json,'$.platform_workspace_id')='ws_fuelnfreetime'
      AND json_extract(meta_json,'$.company_id')='co_fuelnfreetime'
  ) THEN 'account_workspace_alignment_ok'
 ELSE 'account_workspace_alignment_failed'
END AS migration_verification;
