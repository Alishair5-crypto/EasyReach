# AGENTS.md — Enforceable Repository Rules

1. Read `PROJECT-CONTEXT.md` before starting every task.
2. Update `PROJECT-CONTEXT.md` after every task with verified file, migration, test and status changes.
3. Tenant isolation is mandatory for every tenant-owned read, write, update, delete, background job and privileged operation.
4. Never trust `tenant_id` supplied in a request body, query parameter or client-controlled header as authorization. Derive tenant context from authenticated membership or a verified provider integration.
5. Scope tenant-owned database operations by the resolved tenant and verify resource ownership before mutation.
6. Do not invent or display fake data, statistics, customers, leads, orders, stock, prices, payment states, delivery states or WhatsApp connection statuses. Show an explicit empty or unknown state when authoritative data is unavailable.
7. Never place secrets, passwords, tokens, private keys, service-role keys or provider credentials in frontend code, browser bundles, committed files, logs or documentation.
8. Use the Supabase service-role key only in server-side code. Never expose it to a client or browser environment.
9. Never create or expose an admin route or admin action without server-side authorization on every request. Platform Owner authorization must fail closed and must not be inferred from tenant-owner status.
10. Verify webhook signatures or provider-specific shared secrets before processing webhook payloads. Reject missing or invalid verification.
11. Make webhook processing idempotent. Persist a durable event receipt and prevent duplicate business actions on provider retries or replay.
12. Apply input validation, payload-size limits, authorization and safe error handling to every API route and server action.
13. Apply rate limits and outbound throttling to WhatsApp sends, broadcasts, webhook-sensitive operations and other abuse-prone endpoints.
14. AI responses must never fabricate product prices, stock, discounts, order totals, delivery status or payment confirmation. Retrieve these facts from authoritative tenant-scoped data.
15. Ground business answers in the current tenant's approved knowledge and records. Do not use another tenant's data or unverified general assumptions as tenant facts.
16. Hand off to a human when confidence is low, required facts are missing, the request is ambiguous or a sensitive action cannot be safely verified.
17. Require explicit authorization and validated parameters before AI tools perform mutations. Enforce tenant ownership, entitlements and audit logging for sensitive actions.
18. Treat payment as confirmed only after a verified, authenticated and idempotent provider confirmation has been reconciled with the expected tenant, amount, currency and transaction.
19. Enforce WhatsApp consent, opt-out, applicable messaging windows, provider policies and configured sending limits before outbound messages.
20. Never apply a database migration to production without explicit authorization and verified schema/migration review.
21. Do not claim a task is DONE unless the relevant tests, typecheck, production build and `npm audit --audit-level=high` have passed and the evidence is reported.
22. Do not mark a module DONE based only on a route, navigation link, helper function, database reference, mockup or successful deployment.
23. Do not include real owner email addresses, passwords, API keys or secrets in repository documentation. Use `[OWNER_EMAIL]` as the owner identity placeholder.
