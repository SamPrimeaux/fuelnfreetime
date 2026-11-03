# Heuristic Commerce: reusable default vs. customer #1

## Ownership rule

Fuel N Free Time is the first paying **client installation**. It must never be
distributed or advertised as a starter storefront, stock brand, or example
merchant identity. Heuristic is the generic ecommerce **theme package**.
The FNF-specific copy, branding, photography, supplier links, campaigns,
products and provider credentials remain owned by that client.

Reuse of design tokens and visual styles (including the orange/accent style)
is allowed; reusing the client's words, logo, metadata, stories or photography
as baked-in public defaults is not.

## Verified code as of 2026-11-03

- `packages/heuristic-theme/theme.json` currently has
  `entry: presets/fuel-free-time/preset.json`.
- `packages/heuristic-theme/presets/fuel-free-time/` contains the private
  client-specific page manifests, shell, assets and tokens.
- `packages/heuristic-theme/storefront/js/fnf-attribution.js`,
  `fnf-head.js`, and `fnf-newsletter.js` need adapter scoping instead
  of customer-named runtime entrypoints.
- `apps/ecommerce-cms-agentsam/backend/cms/theme-authority.mjs` uses
  `cms_artifacts` as the installed theme inventory and an account-wide
  `cms_globals` entry to select the theme. A fallback `heuristic` object
  is not proof of a completed install.
- `apps/ecommerce-cms-agentsam/bin/ecommerce.mjs scaffold` generates a
  `My Store` company bootstrap, but does not yet prove a complete
  published/editable customer starter experience.

## Ordered, non-destructive implementation

1. **Neutral, independently branded package:** give Heuristic an explicit
   neutral preset and public/default package entry. Retain the existing
   FNF preset and asset paths as a *private client-installed* variant so
   live FNF content keeps rendering unchanged. The FNF app must opt into
   the client preset explicitly. Do not mechanically rename existing URLs.
2. **Strip brand language from shared runtime:** inventory hardcoded FNF
   copy/metadata/paths across HTML, JavaScript, schemas, presets and editor
   fallbacks. Lift merchant-controlled metadata, copy, logo and links into
   site/content settings; keep style tokens available independently.
   The FNF-specific marketing integrations stay app-level adapters.
3. **Real per-site installation:** once the shared platform's site-scoped
   theme installation authority is settled, provision a theme version,
   site, homepage, catalog pages, menus, sections, assets, and editable
   state in one idempotent workflow. Do not misuse `cms_themes` (appearance/
   color themes) as an ecommerce theme package registry.
4. **Customer-first admin:** `/admin/store` should open directly to the
   provisioned active theme with accurate storefront previews and actions.
   Show neutral sample sections for a blank catalog, never fake customer
   products or client-owned photography. Draft/import/publish/rollback
   must operate on the actual installed theme.
5. **Acceptance:** test a clean new account with a new site, brand edits,
   mobile/desktop previews, section and navigation edits, publish/rollback,
   zero FNF strings/assets in the output; separately regression-test the
   existing FNF storefront, product catalog, provider integrations and
   CMS saves. Test the live deploy separately from a passing build.

## FNF cms_sites migration

`db/migrate-cms-sites-20261103.sql` is additive, starts without site rows
or page rewrites, and preserves all user-requested columns. In the FNF
database, `cms_themes` and `worker_registry` do not exist: their optional
columns are temporarily unconstrained TEXT rather than invalid REFERENCES.
The `accounts`, `agentsam_products` and self-referencing FKs remain.
Attach or migrate constraints only after deciding the real target entities.
No page slug/site_id backfill is implied by creating this table.
