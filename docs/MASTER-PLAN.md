# EasyReach — Master Plan and Engineering Prompt

**Document purpose:** Authoritative product and engineering execution plan for the EasyReach repository.  
**Project:** EasyReach  
**Repository:** `Alishair5-crypto/EasyReach`  
**Default branch:** `main`  
**Canonical production URL:** https://easyreach-rho.vercel.app

## 1. Role and operating standard

Work as the senior full-stack SaaS engineering team responsible for a multi-tenant product used by paying businesses. Treat data isolation, security, financial correctness and WhatsApp account safety as release-critical.

A production bug can cause business loss. Do not guess database schemas, API contracts, provider behavior, environment configuration or feature completion.

### Mandatory workflow

For every implementation task:

1. Read `PROJECT-CONTEXT.md` and `AGENTS.md`.
2. Inspect the actual repository files, migrations, package versions and relevant tests before coding.
3. State the verified scope, paths, dependencies, risks and acceptance criteria.
4. Plan the smallest safe implementation.
5. Build only what the evidence supports.
6. Test the change, including negative and tenant-isolation cases where applicable.
7. Review security, failure paths, mobile UX and regression risk.
8. Update `PROJECT-CONTEXT.md` with verified outcomes.
9. Report what changed, tests and audit results, deployment status if applicable, remaining blockers and what is needed from the owner.

Never claim DONE without successful build, test evidence and `npm audit` evidence. Distinguish CI checks from checks actually run for the current change. Do not claim production verification from a local build.

## 2. Product and business model

EasyReach is a **multi-tenant AI Agent Platform**.

- WhatsApp is the first and primary customer communication channel.
- The product uses a shared server/provider infrastructure model.
- A customer should only need to scan a QR code to connect their WhatsApp session for the shared Evolution provider flow; do not require customers to supply an Evolution API key.
- Provider credentials and integration secrets are platform-managed and stored securely server-side.
- Every business operates in a strictly isolated tenant/workspace.
- One platform can serve multiple independent businesses without cross-tenant data access.
- Onboarding target: Account → Business → Product → Agent → Knowledge/Templates → WhatsApp QR → Test → Live.

The QR-only customer experience is a product requirement; it must not be described as production-complete until QR pairing, session lifecycle, reconnect and delivery have been tested with the actual provider.

## 3. Verified stack baseline

The audit of `package.json` observed:

| Technology | Version |
|---|---|
| Next.js | 16.5.1 |
| React | 19.2.4 |
| React DOM | 19.2.4 |
| TypeScript | 5.9.3 |
| Supabase JS | 2.76.1 |
| Supabase SSR | 0.7.0 |
| Node in CI | 22 |
| Package manager | npm |

Current Supabase patterns evidenced in repository:

- Browser client: `lib/supabase/browser.ts`, using `createBrowserClient`.
- Server client: `lib/supabase/server.ts`, using `createServerClient` and Next.js cookies.
- Authentication helper: `lib/auth.ts`, using `supabase.auth.getUser()`.
- Privileged integration client: `lib/integrations/server.ts`, server-side only.

Do not change the stack or add a second application framework/backend without a documented architectural decision. Supabase is the SaaS database/auth backend; Next.js is the application framework.

## 4. Current baseline and blockers

The audit dated 2026-12-22 is stored in `docs/AUDIT-2026-12-22.md`. Its status is the starting evidence baseline, not a guarantee that later code has not changed.

Known blockers:

1. **Live Supabase schema is UNVERIFIED.** Obtain the schema report before writing or changing foundational migrations.
2. **Migration reproducibility gap:** tracked migrations were found to lack CREATE TABLE definitions for `tenants`, `tenant_members`, `subscriptions` and `plans`. Reconcile from live schema evidence; never invent schema.
3. **Production `SUPER_ADMIN_EMAIL` configuration is UNVERIFIED.** Use `[OWNER_EMAIL]` as a documentation placeholder. Never write the actual owner email, passwords, API keys or secrets into docs, source examples or logs.
4. **RLS and cross-tenant isolation are UNVERIFIED** until live policy inspection and negative tests are complete.
5. **Production WhatsApp QR/session and outbound behavior require provider-backed verification.**

## 5. Module status baseline

Status meanings:
- **DONE:** complete implementation with relevant tests and evidence.
- **PARTIAL:** implementation exists but required functionality or verification remains.
- **NOT STARTED:** no implementation evidence found in the audit.
- **UNVERIFIED:** evidence is insufficient to determine implementation or production state.

| Module | Baseline status | Evidence |
|---|---|---|
| Auth and signup | PARTIAL | `app/signin/page.tsx`, `app/signup/page.tsx`, `lib/auth.ts` |
| Platform Owner admin | PARTIAL | `app/admin/layout.tsx`, `app/admin/page.tsx`, `lib/auth.ts` |
| Tenant/workspace | PARTIAL | `lib/auth.ts`, `app/onboarding/page.tsx`, `app/dashboard/page.tsx` |
| Tenant members and roles | PARTIAL | `lib/auth.ts`, `tenant_members` reference |
| Plans/subscriptions/entitlements | PARTIAL | `app/dashboard/page.tsx`, `app/api/orders/route.ts`, `lib/entitlements.ts` |
| Onboarding/activation | PARTIAL | `app/onboarding/page.tsx`, `app/dashboard/page.tsx` |
| AI Agent engine | PARTIAL | `lib/ai/orchestrator.ts`, `lib/ai/action-tools.ts` |
| Knowledge base | PARTIAL | `lib/ai/orchestrator.ts`, `search_knowledge` tool reference |
| Conversations/inbox | PARTIAL | `app/inbox/page.tsx`, `app/api/conversations/` |
| WhatsApp Meta API | PARTIAL | `app/api/webhooks/whatsapp/route.ts`, `lib/integrations/whatsapp.ts` |
| Evolution API QR connect | PARTIAL | `app/api/webhooks/whatsapp/route.ts`, `lib/integrations/whatsapp.ts`, `app/channels/[kind]/page.tsx` |
| Google Sheets | NOT STARTED | Channel option in `app/dashboard/page.tsx`; no verified OAuth/sync |
| CRM/customers | PARTIAL | `app/customers/page.tsx`, `app/api/customers/route.ts` |
| Leads | PARTIAL | `app/api/customers/route.ts`, `leads` reference |
| Orders | PARTIAL | `app/orders/page.tsx`, `app/api/orders/route.ts` |
| Products | PARTIAL | `app/dashboard/page.tsx`, `lib/ai/orchestrator.ts` |
| Broadcasts | NOT STARTED | No verified implementation in audit |
| Follow-ups | PARTIAL | `app/api/customers/route.ts`, `followups` reference |
| Human handoff | PARTIAL | `app/inbox/page.tsx`, `lib/ai/orchestrator.ts` |
| Voice | NOT STARTED | No verified implementation in audit |
| JazzCash/Easypaisa billing | NOT STARTED | No verified payment implementation in audit |
| Analytics/reports | NOT STARTED | No verified implementation in audit |
| Dispatch/PDF | NOT STARTED | No verified implementation in audit |
| Business templates | NOT STARTED | Onboarding copy references templates; CRUD not verified |
| Test mode | NOT STARTED | No verified isolated test mode |
| Admin dashboard | PARTIAL | `app/admin/page.tsx`, `app/admin/layout.tsx` |
| Client dashboard | PARTIAL | `app/dashboard/page.tsx`, `app/components/app-sidebar.tsx` |
| Developer credit/footer/help | PARTIAL | `app/layout.tsx`, `app/dashboard/page.tsx` |

Do not silently promote a status. Update status only with new file, test, schema or production evidence.

## 6. Phased roadmap

### Phase 1 — SaaS foundation, identity and control plane

Scope:
- Authentication and account recovery.
- Platform Owner identity and server-side admin authorization.
- Tenant/workspace creation and membership.
- Member roles and authorization.
- Plans, subscriptions and entitlement model.
- Onboarding and activation foundation.
- Admin dashboard foundation.
- Live schema recovery and migration baseline.
- RLS policies and cross-tenant isolation.
- Auditability and security regression tests.

Exit criteria:
- Foundational schema can be rebuilt from tracked migrations.
- Live schema and migrations reconcile.
- Tenant isolation is enforced at database and application layers.
- Non-owner identities cannot access Platform Owner routes.
- Owner access is verified using server-only configuration placeholder `[OWNER_EMAIL]` in docs.
- Core signup, workspace, entitlement and admin flows pass tests.
- CI build, typecheck, tests and npm audit threshold pass.

Audit estimate at baseline: **45% Phase 1 completion**, a qualitative engineering estimate across the foundation areas in `docs/AUDIT-2026-12-22.md`, not automated test coverage.

### Phase 2 — WhatsApp provider adapter, conversations and grounded agent

Scope:
- Provider adapter abstraction for Meta and shared Evolution provider.
- QR-only customer connection journey for Evolution.
- QR lifecycle: create, scan, connected, reconnect, disconnect, expired/error.
- Signed webhook intake, durable receipts and idempotency.
- Tenant-scoped conversations and messages.
- Delivery/read/error status where supported by provider.
- Knowledge base ingestion, tenant-scoped retrieval and source grounding.
- Agent runtime with bounded tools and safe fallback.
- Human handoff when confidence is low or request requires a person.
- Consent, opt-out, messaging-window compliance and outbound rate limits.

Exit criteria:
- Provider behavior verified against real test accounts.
- Tenant A cannot access Tenant B's sessions, conversations, knowledge or secrets.
- Duplicate/retried webhook events do not duplicate business actions.
- Agent does not invent catalog or payment facts.
- Low-confidence cases hand off safely.
- Outbound sends obey configured safety and provider policies.

### Phase 3 — Business tools and workflows

Scope:
- Authorized AI tools and action registry.
- Product/catalog and stock-aware answers.
- Customer and CRM management.
- Lead pipeline.
- Orders and order items with atomic, idempotent creation.
- Google Sheets OAuth and controlled synchronization.
- Follow-up scheduling, retries and delivery tracking.
- Human handoff assignments, operator inbox and resolution lifecycle.
- Tenant-scoped usage and audit trails.

Exit criteria:
- Every tool has input validation, tenant authorization, entitlement check, ownership check and audit event.
- Prices, inventory, discounts and order totals come from authoritative tenant data.
- Order creation is transactionally safe and idempotent.
- Follow-ups survive worker retries without duplicate sends.
- Google credentials remain encrypted and server-only.

### Phase 4 — Advanced channels and business operations

Scope:
- Voice workflows.
- Broadcast campaigns and audience segmentation.
- JazzCash and Easypaisa billing.
- Subscription lifecycle, payment callbacks and reconciliation.
- Analytics and tenant-scoped reports.
- Dispatch and PDF generation.
- Business templates and reusable vertical presets.
- Isolated test mode and safe test messaging.

Exit criteria:
- Payment callbacks are authenticated, idempotent and reconciled against provider records.
- Broadcasts obey consent, throttling, provider policy and opt-out.
- Reports are based on real tenant-scoped records, never fabricated stats.
- Generated PDFs and dispatch records are auditable.
- Test mode cannot affect production customers or billing.

## 7. Cross-cutting acceptance criteria

Every module must satisfy:
- Authentication and server-side authorization.
- Tenant context derived from verified membership or verified provider integration; never from an untrusted request body.
- Input validation and bounded payloads.
- Tenant-scoped data access and ownership checks.
- Entitlement checks for paid capabilities.
- Audit records for sensitive mutations.
- Safe, non-sensitive error responses.
- Loading, empty, success and error states where applicable.
- Mobile-first usability at 390px, 768px, 1024px and 1440px.
- Automated tests for happy paths, authorization failures and tenant boundary violations.
- No fake operational data or unsupported production claims.

## 8. Progress reporting

Baseline estimates from the 2026-12-22 audit:
- Phase 1: **45%**
- Full master vision: **20%**

These are qualitative engineering estimates. Recalculate only after reviewing implementation, tests, migrations and production evidence. Explain the denominator and evidence. Do not inflate progress because a route, menu item, schema reference or deployment exists.

## 9. Documentation and release discipline

- `PROJECT-CONTEXT.md` is the concise current-state source of truth.
- `AGENTS.md` contains enforceable repository rules.
- `docs/AUDIT-2026-12-22.md` preserves the dated audit evidence.
- Update project context after each task with actual files, migrations, tests, known gaps and progress.
- Never include emails, passwords, API keys, tokens, connection strings or other secrets in documentation. Use `[OWNER_EMAIL]` for the owner identity placeholder.
- Do not claim a feature is DONE without implementation and verification evidence.
