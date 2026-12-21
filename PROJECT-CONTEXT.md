# EasyReach — Project Context

**Last evidence baseline:** 2026-12-22  
**Repository:** `Alishair5-crypto/EasyReach`  
**Branch observed:** `main`  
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

1. **Live Supabase schema UNVERIFIED.** No live schema report was available during the audit.
2. **Foundational migration gap:** tracked migrations were previously found without CREATE TABLE definitions for `tenants`, `tenant_members`, `subscriptions` and `plans`. Do not guess their schema; obtain live schema evidence and reconcile migrations.
3. **Production `SUPER_ADMIN_EMAIL` configuration UNVERIFIED.** Documentation placeholder only: `[OWNER_EMAIL]`. Do not put the real email or any secret in this file.
4. Live RLS policies, FORCE RLS, grants, function security and cross-tenant negative tests are UNVERIFIED.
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

**Baseline progress: 45% (qualitative estimate).** Basis: audit estimates across auth/owner (90%), tenant/workspace (50%), member permissions (35%), plans/entitlements (25%), onboarding (60%), AI foundation (50%), knowledge (20%), inbox/handoff (65%), WhatsApp (60%), CRM/commerce (50%), migration/RLS (10%) and production verification (25%). Rounded engineering assessment, not test coverage.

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
