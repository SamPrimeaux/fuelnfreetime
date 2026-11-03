-- FNF customer #1: site identity, additive only.
-- Source contract: user-provided cms_sites DDL, 2026-11-03.
--
-- The FNF D1 presently contains accounts and agentsam_products, but neither
-- cms_themes nor worker_registry. SQLite permits dangling foreign-key DDL,
-- yet FK-enforced INSERTs then fail even if those nullable fields are NULL.
-- Keep theme_id and worker_id nullable TEXT here until their intended local
-- authorities exist. Do NOT invent registry tables or map commerce theme
-- packages to cms_themes (the platform's appearance/color theme family).
--
-- No existing pages, theme choices, settings or customer records are changed.

CREATE TABLE IF NOT EXISTS cms_sites (
  id TEXT PRIMARY KEY DEFAULT ('site_' || lower(hex(randomblob(8)))),
  account_id TEXT NOT NULL REFERENCES accounts(id),
  managed_by TEXT REFERENCES accounts(id),
  name TEXT NOT NULL,
  slug TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'draft' CHECK (status IN ('draft','active','archived')),
  source_site_id TEXT REFERENCES cms_sites(id),
  theme_id TEXT,
  worker_id TEXT,
  product_id TEXT REFERENCES agentsam_products(id),
  primary_domain TEXT,
  domain_aliases_json TEXT NOT NULL DEFAULT '[]' CHECK (json_valid(domain_aliases_json)),
  settings_json TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(settings_json)),
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  is_default INTEGER NOT NULL DEFAULT 0 CHECK (is_default IN (0,1)),
  UNIQUE (account_id, slug)
);

CREATE INDEX IF NOT EXISTS idx_cms_sites_account_status
  ON cms_sites (account_id, status, slug);

CREATE UNIQUE INDEX IF NOT EXISTS idx_cms_sites_one_default_per_account
  ON cms_sites (account_id) WHERE is_default = 1;
