# EasyReach — Project Context

**Last evidence baseline:** 2026-12-22  
**Repository:** `Alishair5-crypto/EasyReach`  
**Branch observed:** `main` (schema recovery PR branch: `chore/schema-evidence-baseline-20261222`)  
**Production URL:** https://easyreach-rho.vercel.app

Read this file before every task. Update it after every task using verified repository, test, migration and production evidence. The dated audit is `docs/AUDIT-2026-12-22.md`; the product execution plan is `docs/MASTER-PLAN.md`.

## Project and business model

EasyReach is a **multi-tenant AI Agent Platform**. WhatsApp is the first channel. The intended architecture uses a shared server/provider model; customers connecting through the shared Evolution flow should only need to scan a QR code, not provide an Evolution API key. Provider credentials remain platform-managed and server-side. Each business must be isolated by tenant.

Target onboarding: Account → Business → Product → Agent → Knowledge/Templates → QR → Test → Live.

The shared-server/QR-only model is the product requirement. Production QR pairing, lifecycle and outbound delivery were not fully verified in the audit.

## Stack (verified from repository)

| Component | Version / pattern |
|---|---|
| Next.js | 16.5.1 |
| React | 19.2.4 |
| React DOM | 19.2.4 |
| TypeScript | 5.9.3 |
| Supabase JS | 2.76.1 |
| Supabase SSR | 0.7.0 |
| Node CI | 22 |
| Package manager | npm |
| Browser Supabase | `lib/supabase/browser.ts`, `createBrowserClient` |
| Server Supabase | `lib/supabase/server.ts`, `createServerClient` with Next.js cookies |
| Auth | `lib/auth.ts`, `supabase.auth.getUser()` |
| Privileged integration client | `lib/integrations/server.ts`, server-side only |

## Production and CI baseline

- Canonical production URL: https://easyreach-rho.vercel.app
- Audit observed a Vercel production deployment in READY state for commit prefix `27ed7d9`.
- Audit observed GitHub Actions run `50905921745` completed successfully.
- CI workflow: `.github/workflows/ci.yml`; commands include `npm ci`, `npm test`, `npm run typecheck`, `npm audit --audit-level=high`, and `npm run build`.
- Latest commit observed in audit: `27ed7d90b3e65429ef94c01cfd9b69064200ff7e`.
- These are dated audit observations, not a live assertion about current deployment health.


## Schema recovery evidence — 2026-12-22

- Live Supabase project `kgkqnvfsgalyhdxqcffl` was inspected through read-only catalog queries; PostgreSQL 17.12, ap-southeast-1, ACTIVE_HEALTHY.
- Verified 27 public tables; RLS enabled on 27/27; FORCE RLS enabled on 0/27.
- 23 public tables have no CREATE TABLE definition in the 13 tracked migration files. Four table definitions are present in tracked migrations: `entitlements`, `customer_identities`, `order_action_receipts`, `ai_action_confirmations`.
- Catalog evidence (columns/defaults, constraints, indexes, policies, triggers, 20 public/private functions, sequences and privileges) is saved in `docs/SCHEMA-EVIDENCE.json` on PR branch `chore/schema-evidence-baseline-20261222`; no row data or secret values included.
- PR #5: https://github.com/Alishair5-crypto/EasyReach/pull/5 — open, not merged. Adds `20241011000000_production_schema_baseline.sql` and `20261222000000_production_function_trigger_reconciliation.sql`. PostgreSQL 17 baseline/reconciliation replay and repeat-execution test passed; project CI passed npm test, typecheck, npm audit and build.
- Production remained read-only; no migration applied and no production policy/grant changed.
- Security finding: `authenticated` lacks USAGE on schema `private`, although 23 table policies invoke `private.*` helpers. A read-only `SET ROLE authenticated` probe failed with SQLSTATE 42501, permission denied for schema private.
- Security findings: `agent_test_runs_member_read` and `entitlements_member_read` target PUBLIC; six SECURITY DEFINER functions use non-empty search_path; invoker RPCs `create_order_atomic` and `schedule_followup_atomic` grant EXECUTE to PUBLIC/anon.
- Full 44-migration replay is NOT verified: production reports 44 applied migrations but only 13 SQL files are tracked; at least one tracked policy migration targets a policy name absent from live schema. `supabase/config.toml` is not present in the repository and was not reconstructed.

## Module status baseline

Status meanings: DONE = implementation and verification evidence; PARTIAL = implementation exists but incomplete or not fully verified; NOT STARTED = no implementation evidence found; UNVERIFIED = insufficient evidence to determine state. No module was certified DONE in the dated audit.

| Module | Status | File / table evidence |
|---|---|---|
| Auth and signup | PARTIAL | `app/signin/page.tsx`, `app/signup/page.tsx`, `lib/auth.ts` |
| Platform Owner admin | PARTIAL | `app/admin/layout.tsx`, `app/admin/page.tsx`, `lib/auth.ts`, `lib/platform-owner.mjs` |
| Tenant/workspace | PARTIAL | `lib/auth.ts`, `app/onboarding/page.tsx`, `app/dashboard/page.tsx` |
| Tenant members and roles | PARTIAL | `lib/auth.ts`, `tenant_members` |
| Plans/subscriptions/entitlements | PARTIAL | `app/dashboard/page.tsx`, `app/api/orders/route.ts`, `lib/entitlements.ts`, `subscriptions`, `plans` |
| Onboarding/activation | PARTIAL | `app/onboarding/page.tsx`, `app/dashboard/page.tsx` |
| AI Agent engine | PARTIAL | `lib/ai/orchestrator.ts`, `lib/ai/action-tools.ts` |
| Knowledge base | PARTIAL | `lib/ai/orchestrator.ts`, `search_knowledge` tool reference |
| Conversations/inbox | PARTIAL | `app/inbox/page.tsx`, `app/api/conversations/route.ts`, `app/api/conversations/[id]/route.ts`, `app/api/conversations/[id]/messages/route.ts` |
| WhatsApp Meta API | PARTIAL | `app/api/webhooks/whatsapp/route.ts`, `lib/integrations/whatsapp.ts` |
| Evolution API QR connect | PARTIAL | `app/api/webhooks/whatsapp/route.ts`, `lib/integrations/whatsapp.ts`, `app/channels/[kind]/page.tsx` |
| Google Sheets | NOT STARTED | `app/dashboard/page.tsx` channel option only; OAuth/sync not verified |
| CRM/customers | PARTIAL | `app/customers/page.tsx`, `app/api/customers/route.ts` |
| Leads | PARTIAL | `app/api/customers/route.ts`, `leads` |
| Orders | PARTIAL | `app/orders/page.tsx`, `app/api/orders/route.ts`, `orders`, `order_items` |
| Products | PARTIAL | `app/dashboard/page.tsx`, `lib/ai/orchestrator.ts`, `products` |
| Broadcasts | NOT STARTED | No verified implementation in audit |
| Follow-ups | PARTIAL | `app/api/customers/route.ts`, `followups` |
| Human handoff | PARTIAL | `app/inbox/page.tsx`, `lib/ai/orchestrator.ts` |
| Voice | NOT STARTED | No verified implementation in audit |
| JazzCash/Easypaisa billing | NOT STARTED | No verified implementation in audit |
| Analytics/reports | NOT STARTED | No verified implementation in audit |
| Dispatch/PDF | NOT STARTED | No verified implementation in audit |
| Business templates | NOT STARTED | Onboarding copy references templates; management not verified |
| Test mode | NOT STARTED | No verified isolated test mode |
| Admin dashboard | PARTIAL | `app/admin/page.tsx`, `app/admin/layout.tsx` |
| Client dashboard | PARTIAL | `app/dashboard/page.tsx`, `app/components/app-sidebar.tsx` |
| Developer credit/footer/help | PARTIAL | `app/layout.tsx`, `app/dashboard/page.tsx` |

## Blockers and unverified items

1. **Live Supabase schema verified on 2026-12-22:** 27 public tables, RLS enabled on all 27. Exact evidence and reproducibility PR are documented above; full 44-migration replay remains unverified.
2. **Foundational migration gap:** 23 of 27 live public tables lack CREATE TABLE definitions in tracked migrations. A catalog-derived baseline is open in PR #5; do not apply it to production without explicit approval and migration-history reconciliation.
3. **Production `SUPER_ADMIN_EMAIL` configuration UNVERIFIED.** Documentation placeholder only: `[OWNER_EMAIL]`. Do not put the real email or any secret in this file.
4. RLS policies, grants, SECURITY DEFINER search_path and execute permissions were catalog-inspected. Authenticated access to private schema helpers is confirmed blocked by missing schema USAGE. FORCE RLS is disabled on all 27 tables; cross-tenant negative tests remain unverified.
5. Production Evolution QR lifecycle and complete Meta/Evolution delivery tests are UNVERIFIED.
6. Production-wide error absence is not established; Vercel runtime log retrieval exceeded the observed Hobby retention window.

## Phased roadmap

### Phase 1 — Auth, tenant, plans, admin and schema baseline

- Authentication and recovery.
- Platform Owner server-side authorization.
- Tenant/workspace and membership/roles.
- Plans, subscriptions and entitlements.
- Onboarding and Admin foundation.
- Recover exact live schema and reconcile tracked migrations.
- RLS, tenant isolation and auditability.
- Tests for auth, roles, entitlements and cross-tenant denial.

**Baseline progress: 45% (qualitative estimate; unchanged).** Schema recovery advanced materially: production catalog evidence is saved, the 23-table baseline and function/trigger reconciliation are in PR #5, and clean PostgreSQL 17 replay plus project CI pass. Phase 1 remains incomplete pending review/merge, full tracked-migration reconciliation, and a separately approved production security remediation. This is not test coverage.

### Phase 2 — WhatsApp provider adapter, conversations, knowledge and grounded agent

- Provider adapter abstraction for Meta and shared Evolution.
- QR-only customer connection experience for Evolution.
- QR session lifecycle and reconnect.
- Webhook signatures, idempotency and retries.
- Tenant-scoped conversations and inbox.
- Knowledge ingestion and tenant-scoped retrieval.
- Grounded agent responses and safe low-confidence human handoff.
- Consent, opt-out, messaging-window and rate-limit controls.

### Phase 3 — Tools, orders, Google Sheets, CRM, follow-ups and handoff

- Authorized AI tools with validation, tenant and entitlement checks.
- Products, stock-aware answers and pricing from tenant records.
- Atomic/idempotent orders and order lifecycle.
- Google Sheets OAuth and synchronization.
- CRM and leads pipeline.
- Follow-up scheduling, retries and delivery tracking.
- Human assignment and resolution workflow.

### Phase 4 — Voice, broadcasts, billing, analytics, dispatch and templates

- Voice workflows.
- Broadcast campaigns and audience controls.
- JazzCash and Easypaisa payment lifecycle and reconciliation.
- Analytics and reports.
- Dispatch and PDF generation.
- Business templates and vertical presets.
- Isolated test mode.

## Progress

- **Phase 1: 45%** — qualitative estimate with basis in Phase 1 table above.
- **Full master vision: 20%** — qualitative overall estimate because core platform foundations exist partially while major business modules, schema recovery, security verification, billing, voice, broadcasts and analytics remain incomplete.
- Do not inflate these figures. Recalculate only after inspecting current code, tests, migrations and production evidence.

## Evidence discipline

- Treat `docs/AUDIT-2026-12-22.md` as the dated audit record.
- Treat the current repository and new test/schema/deployment evidence as authoritative for future changes.
- Keep DONE/PARTIAL/NOT STARTED/UNVERIFIED distinctions explicit.
- Never invent file paths, database columns, migration contents, API responses, provider capabilities or production state.
- Never include emails, passwords, API keys, tokens or connection strings. Use `[OWNER_EMAIL]` as the owner placeholder.
