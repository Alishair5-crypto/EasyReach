-- PRODUCTION SCHEMA BASELINE (REPRODUCIBILITY ONLY)
-- Read-only catalog evidence from Supabase project kgkqnvfsgalyhdxqcffl, captured 2026-12-22.
-- Restores the 23 public tables lacking CREATE TABLE definitions in tracked migrations.
-- DO NOT APPLY TO PRODUCTION. Intended for clean-database reconstruction and review.
-- Current policies, table grants, indexes and constraints are reproduced as observed.
-- The six functions below are required by baseline RLS policies/triggers; remaining catalog functions are restored
-- by 20261222000000_production_function_trigger_reconciliation.sql after tracked table migrations.
-- Supabase-managed auth schema and auth.users are platform prerequisites.

CREATE SCHEMA IF NOT EXISTS private;

CREATE SEQUENCE IF NOT EXISTS public.audit_logs_id_seq AS bigint INCREMENT BY 1 MINVALUE 1 MAXVALUE 9223372036854775807 START WITH 1 CACHE 1 NO CYCLE;

-- Create all baseline tables before adding cross-table constraints.

CREATE TABLE IF NOT EXISTS public.profiles (
  "id" uuid NOT NULL,
  "full_name" text,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.tenants (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "owner_id" uuid NOT NULL,
  "name" text NOT NULL,
  "slug" text NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "business_type" text,
  "country" text DEFAULT 'PK'::text,
  "currency" text DEFAULT 'PKR'::text,
  "timezone" text DEFAULT 'Asia/Karachi'::text,
  "onboarding_step" smallint DEFAULT 1 NOT NULL,
  "onboarding_completed" boolean DEFAULT false NOT NULL
);

CREATE TABLE IF NOT EXISTS public.tenant_members (
  "tenant_id" uuid NOT NULL,
  "user_id" uuid NOT NULL,
  "role" text NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.agents (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "tenant_id" uuid NOT NULL,
  "name" text NOT NULL,
  "status" text DEFAULT 'draft'::text NOT NULL,
  "language" text DEFAULT 'auto'::text NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL,
  "description" text,
  "language_mode" text DEFAULT 'auto'::text NOT NULL,
  "system_prompt" text,
  "sales_rules" jsonb DEFAULT '{}'::jsonb NOT NULL,
  "published_at" timestamp with time zone,
  "widget_public_key" text,
  "widget_allowed_origins" jsonb DEFAULT '[]'::jsonb NOT NULL
);

CREATE TABLE IF NOT EXISTS public.integrations (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "tenant_id" uuid NOT NULL,
  "kind" text NOT NULL,
  "status" text DEFAULT 'not_connected'::text NOT NULL,
  "display_name" text,
  "last_sync_at" timestamp with time zone,
  "error_message" text,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL,
  "provider_external_id" text,
  "metadata" jsonb DEFAULT '{}'::jsonb NOT NULL
);

CREATE TABLE IF NOT EXISTS public.audit_logs (
  "id" bigint GENERATED ALWAYS AS IDENTITY NOT NULL,
  "tenant_id" uuid NOT NULL,
  "actor_id" uuid,
  "action" text NOT NULL,
  "resource_type" text,
  "resource_id" uuid,
  "old_data" jsonb,
  "new_data" jsonb,
  "reason" text,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.plans (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "code" text NOT NULL,
  "name" text NOT NULL,
  "description" text,
  "limits" jsonb DEFAULT '{}'::jsonb NOT NULL,
  "features" jsonb DEFAULT '{}'::jsonb NOT NULL,
  "active" boolean DEFAULT true NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.subscriptions (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "tenant_id" uuid NOT NULL,
  "plan_id" uuid NOT NULL,
  "status" text DEFAULT 'trial'::text NOT NULL,
  "starts_at" timestamp with time zone DEFAULT now() NOT NULL,
  "ends_at" timestamp with time zone,
  "provider" text,
  "external_id" text,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.usage_counters (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "tenant_id" uuid NOT NULL,
  "period_start" date NOT NULL,
  "metric" text NOT NULL,
  "quantity" bigint DEFAULT 0 NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.customers (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "tenant_id" uuid NOT NULL,
  "external_key" text,
  "name" text,
  "phone" text,
  "email" text,
  "preferred_language" text,
  "consent" jsonb DEFAULT '{}'::jsonb NOT NULL,
  "tags" text[] DEFAULT '{}'::text[] NOT NULL,
  "notes" text,
  "last_seen_at" timestamp with time zone,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.conversations (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "tenant_id" uuid NOT NULL,
  "customer_id" uuid,
  "channel" text NOT NULL,
  "external_id" text,
  "status" text DEFAULT 'open'::text NOT NULL,
  "priority" text DEFAULT 'normal'::text NOT NULL,
  "assigned_to" uuid,
  "handoff" boolean DEFAULT false NOT NULL,
  "last_message_at" timestamp with time zone,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.messages (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "tenant_id" uuid NOT NULL,
  "conversation_id" uuid NOT NULL,
  "direction" text NOT NULL,
  "sender_type" text NOT NULL,
  "external_id" text,
  "content" text,
  "media" jsonb,
  "tool_trace" jsonb,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "read_at" timestamp with time zone
);

CREATE TABLE IF NOT EXISTS public.products (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "tenant_id" uuid NOT NULL,
  "external_id" text,
  "sku" text,
  "name" text NOT NULL,
  "description" text,
  "category" text,
  "price" numeric(14,2),
  "sale_price" numeric(14,2),
  "currency" text DEFAULT 'PKR'::text,
  "images" jsonb DEFAULT '[]'::jsonb NOT NULL,
  "attributes" jsonb DEFAULT '{}'::jsonb NOT NULL,
  "availability" boolean,
  "inventory_quantity" numeric(14,3),
  "product_url" text,
  "source" text DEFAULT 'manual'::text NOT NULL,
  "last_synced_at" timestamp with time zone,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.product_variants (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "tenant_id" uuid NOT NULL,
  "product_id" uuid NOT NULL,
  "external_id" text,
  "sku" text,
  "name" text,
  "size" text,
  "color" text,
  "price" numeric(14,2),
  "inventory_quantity" numeric(14,3),
  "availability" boolean,
  "attributes" jsonb DEFAULT '{}'::jsonb NOT NULL
);

CREATE TABLE IF NOT EXISTS public.knowledge_documents (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "tenant_id" uuid NOT NULL,
  "title" text NOT NULL,
  "source_type" text NOT NULL,
  "source_url" text,
  "content" text,
  "status" text DEFAULT 'active'::text NOT NULL,
  "last_synced_at" timestamp with time zone,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "verification_status" text DEFAULT 'pending'::text NOT NULL,
  "verified_at" timestamp with time zone,
  "verified_by" uuid
);

CREATE TABLE IF NOT EXISTS public.leads (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "tenant_id" uuid NOT NULL,
  "customer_id" uuid,
  "status" text DEFAULT 'new'::text NOT NULL,
  "source_channel" text,
  "budget" numeric(14,2),
  "intent" text,
  "notes" text,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.orders (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "tenant_id" uuid NOT NULL,
  "customer_id" uuid,
  "external_id" text,
  "status" text DEFAULT 'draft'::text NOT NULL,
  "currency" text DEFAULT 'PKR'::text NOT NULL,
  "subtotal" numeric(14,2) DEFAULT 0 NOT NULL,
  "discount" numeric(14,2) DEFAULT 0 NOT NULL,
  "total" numeric(14,2) DEFAULT 0 NOT NULL,
  "payment_status" text DEFAULT 'unpaid'::text NOT NULL,
  "source_channel" text,
  "metadata" jsonb DEFAULT '{}'::jsonb NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL,
  "creation_idempotency_key" text
);

CREATE TABLE IF NOT EXISTS public.order_items (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "tenant_id" uuid NOT NULL,
  "order_id" uuid NOT NULL,
  "product_id" uuid,
  "variant_id" uuid,
  "quantity" numeric(14,3) NOT NULL,
  "unit_price" numeric(14,2) NOT NULL,
  "total" numeric(14,2) NOT NULL,
  "metadata" jsonb DEFAULT '{}'::jsonb NOT NULL
);

CREATE TABLE IF NOT EXISTS public.integration_secrets (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "tenant_id" uuid NOT NULL,
  "integration_id" uuid NOT NULL,
  "provider" text NOT NULL,
  "encrypted_payload" text NOT NULL,
  "key_version" integer DEFAULT 1 NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.webhook_events (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "tenant_id" uuid,
  "integration_id" uuid,
  "provider" text NOT NULL,
  "external_event_id" text,
  "event_type" text,
  "payload" jsonb DEFAULT '{}'::jsonb NOT NULL,
  "signature_verified" boolean DEFAULT false NOT NULL,
  "status" text DEFAULT 'received'::text NOT NULL,
  "error_message" text,
  "received_at" timestamp with time zone DEFAULT now() NOT NULL,
  "processed_at" timestamp with time zone
);

CREATE TABLE IF NOT EXISTS public.ai_usage_events (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "tenant_id" uuid NOT NULL,
  "agent_id" uuid,
  "conversation_id" uuid,
  "provider" text NOT NULL,
  "model" text,
  "input_tokens" integer,
  "output_tokens" integer,
  "latency_ms" integer,
  "status" text DEFAULT 'success'::text NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.followups (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "tenant_id" uuid NOT NULL,
  "customer_id" uuid,
  "conversation_id" uuid,
  "channel" text NOT NULL,
  "message" text NOT NULL,
  "scheduled_for" timestamp with time zone NOT NULL,
  "status" text DEFAULT 'scheduled'::text NOT NULL,
  "attempts" integer DEFAULT 0 NOT NULL,
  "last_error" text,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.agent_test_runs (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "tenant_id" uuid NOT NULL,
  "agent_id" uuid NOT NULL,
  "status" text NOT NULL,
  "config_fingerprint" text NOT NULL,
  "test_message" text NOT NULL,
  "response_preview" text,
  "error_code" text,
  "actor_id" uuid,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL
);

-- Captured table grants.
GRANT ALL PRIVILEGES ON TABLE public.profiles TO anon, authenticated, service_role;
GRANT ALL PRIVILEGES ON TABLE public.tenants TO anon, authenticated, service_role;
GRANT ALL PRIVILEGES ON TABLE public.tenant_members TO anon, authenticated, service_role;
GRANT ALL PRIVILEGES ON TABLE public.agents TO anon, authenticated, service_role;
GRANT ALL PRIVILEGES ON TABLE public.integrations TO anon, authenticated, service_role;
GRANT ALL PRIVILEGES ON TABLE public.audit_logs TO anon, authenticated, service_role;
GRANT ALL PRIVILEGES ON TABLE public.plans TO anon, authenticated, service_role;
GRANT ALL PRIVILEGES ON TABLE public.subscriptions TO anon, authenticated, service_role;
GRANT ALL PRIVILEGES ON TABLE public.usage_counters TO anon, authenticated, service_role;
GRANT ALL PRIVILEGES ON TABLE public.customers TO anon, authenticated, service_role;
GRANT ALL PRIVILEGES ON TABLE public.conversations TO anon, authenticated, service_role;
GRANT ALL PRIVILEGES ON TABLE public.messages TO anon, authenticated, service_role;
GRANT ALL PRIVILEGES ON TABLE public.products TO anon, authenticated, service_role;
GRANT ALL PRIVILEGES ON TABLE public.product_variants TO anon, authenticated, service_role;
GRANT ALL PRIVILEGES ON TABLE public.knowledge_documents TO anon, authenticated, service_role;
GRANT ALL PRIVILEGES ON TABLE public.leads TO anon, authenticated, service_role;
GRANT ALL PRIVILEGES ON TABLE public.orders TO anon, authenticated, service_role;
GRANT ALL PRIVILEGES ON TABLE public.order_items TO anon, authenticated, service_role;
GRANT ALL PRIVILEGES ON TABLE public.integration_secrets TO anon, authenticated, service_role;
GRANT ALL PRIVILEGES ON TABLE public.webhook_events TO anon, authenticated, service_role;
GRANT ALL PRIVILEGES ON TABLE public.ai_usage_events TO anon, authenticated, service_role;
GRANT ALL PRIVILEGES ON TABLE public.followups TO anon, authenticated, service_role;
GRANT ALL PRIVILEGES ON TABLE public.agent_test_runs TO anon, authenticated, service_role;

-- Constraints, idempotently added by name and relation.
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='profiles_id_fkey' AND conrelid='public.profiles'::regclass) THEN ALTER TABLE public.profiles ADD CONSTRAINT "profiles_id_fkey" FOREIGN KEY (id) REFERENCES auth.users(id) ON DELETE CASCADE; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='profiles_pkey' AND conrelid='public.profiles'::regclass) THEN ALTER TABLE public.profiles ADD CONSTRAINT "profiles_pkey" PRIMARY KEY (id); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='tenants_owner_id_fkey' AND conrelid='public.tenants'::regclass) THEN ALTER TABLE public.tenants ADD CONSTRAINT "tenants_owner_id_fkey" FOREIGN KEY (owner_id) REFERENCES auth.users(id) ON DELETE RESTRICT; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='tenants_pkey' AND conrelid='public.tenants'::regclass) THEN ALTER TABLE public.tenants ADD CONSTRAINT "tenants_pkey" PRIMARY KEY (id); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='tenants_slug_key' AND conrelid='public.tenants'::regclass) THEN ALTER TABLE public.tenants ADD CONSTRAINT "tenants_slug_key" UNIQUE (slug); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='tenant_members_pkey' AND conrelid='public.tenant_members'::regclass) THEN ALTER TABLE public.tenant_members ADD CONSTRAINT "tenant_members_pkey" PRIMARY KEY (tenant_id, user_id); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='tenant_members_role_check' AND conrelid='public.tenant_members'::regclass) THEN ALTER TABLE public.tenant_members ADD CONSTRAINT "tenant_members_role_check" CHECK (role = ANY (ARRAY['owner'::text, 'admin'::text, 'manager'::text, 'sales'::text, 'support'::text, 'viewer'::text])); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='tenant_members_tenant_id_fkey' AND conrelid='public.tenant_members'::regclass) THEN ALTER TABLE public.tenant_members ADD CONSTRAINT "tenant_members_tenant_id_fkey" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='tenant_members_user_id_fkey' AND conrelid='public.tenant_members'::regclass) THEN ALTER TABLE public.tenant_members ADD CONSTRAINT "tenant_members_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='agents_pkey' AND conrelid='public.agents'::regclass) THEN ALTER TABLE public.agents ADD CONSTRAINT "agents_pkey" PRIMARY KEY (id); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='agents_status_check' AND conrelid='public.agents'::regclass) THEN ALTER TABLE public.agents ADD CONSTRAINT "agents_status_check" CHECK (status = ANY (ARRAY['draft'::text, 'testing'::text, 'active'::text, 'paused'::text])); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='agents_tenant_id_fkey' AND conrelid='public.agents'::regclass) THEN ALTER TABLE public.agents ADD CONSTRAINT "agents_tenant_id_fkey" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='agents_widget_allowed_origins_array_chk' AND conrelid='public.agents'::regclass) THEN ALTER TABLE public.agents ADD CONSTRAINT "agents_widget_allowed_origins_array_chk" CHECK (jsonb_typeof(widget_allowed_origins) = 'array'::text); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='integrations_kind_check' AND conrelid='public.integrations'::regclass) THEN ALTER TABLE public.integrations ADD CONSTRAINT "integrations_kind_check" CHECK (kind = ANY (ARRAY['whatsapp_meta'::text, 'whatsapp_evolution'::text, 'website'::text, 'shopify'::text, 'woocommerce'::text, 'instagram'::text, 'facebook'::text, 'email'::text, 'google_sheets'::text, 'crm'::text, 'pos'::text, 'custom_api'::text])); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='integrations_pkey' AND conrelid='public.integrations'::regclass) THEN ALTER TABLE public.integrations ADD CONSTRAINT "integrations_pkey" PRIMARY KEY (id); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='integrations_status_check' AND conrelid='public.integrations'::regclass) THEN ALTER TABLE public.integrations ADD CONSTRAINT "integrations_status_check" CHECK (status = ANY (ARRAY['not_connected'::text, 'preparing'::text, 'qr_ready'::text, 'waiting_for_scan'::text, 'connecting'::text, 'connected'::text, 'reconnecting'::text, 'disconnected'::text, 'authentication_required'::text, 'error'::text])); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='integrations_tenant_id_fkey' AND conrelid='public.integrations'::regclass) THEN ALTER TABLE public.integrations ADD CONSTRAINT "integrations_tenant_id_fkey" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='audit_logs_actor_id_fkey' AND conrelid='public.audit_logs'::regclass) THEN ALTER TABLE public.audit_logs ADD CONSTRAINT "audit_logs_actor_id_fkey" FOREIGN KEY (actor_id) REFERENCES auth.users(id) ON DELETE SET NULL; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='audit_logs_pkey' AND conrelid='public.audit_logs'::regclass) THEN ALTER TABLE public.audit_logs ADD CONSTRAINT "audit_logs_pkey" PRIMARY KEY (id); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='audit_logs_tenant_id_fkey' AND conrelid='public.audit_logs'::regclass) THEN ALTER TABLE public.audit_logs ADD CONSTRAINT "audit_logs_tenant_id_fkey" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='plans_code_check' AND conrelid='public.plans'::regclass) THEN ALTER TABLE public.plans ADD CONSTRAINT "plans_code_check" CHECK (code = ANY (ARRAY['trial'::text, 'silver'::text, 'gold'::text, 'diamond'::text])); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='plans_code_key' AND conrelid='public.plans'::regclass) THEN ALTER TABLE public.plans ADD CONSTRAINT "plans_code_key" UNIQUE (code); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='plans_pkey' AND conrelid='public.plans'::regclass) THEN ALTER TABLE public.plans ADD CONSTRAINT "plans_pkey" PRIMARY KEY (id); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='subscriptions_pkey' AND conrelid='public.subscriptions'::regclass) THEN ALTER TABLE public.subscriptions ADD CONSTRAINT "subscriptions_pkey" PRIMARY KEY (id); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='subscriptions_plan_id_fkey' AND conrelid='public.subscriptions'::regclass) THEN ALTER TABLE public.subscriptions ADD CONSTRAINT "subscriptions_plan_id_fkey" FOREIGN KEY (plan_id) REFERENCES plans(id); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='subscriptions_status_check' AND conrelid='public.subscriptions'::regclass) THEN ALTER TABLE public.subscriptions ADD CONSTRAINT "subscriptions_status_check" CHECK (status = ANY (ARRAY['trial'::text, 'active'::text, 'past_due'::text, 'grace'::text, 'canceled'::text, 'expired'::text, 'suspended'::text])); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='subscriptions_tenant_id_fkey' AND conrelid='public.subscriptions'::regclass) THEN ALTER TABLE public.subscriptions ADD CONSTRAINT "subscriptions_tenant_id_fkey" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='subscriptions_tenant_id_key' AND conrelid='public.subscriptions'::regclass) THEN ALTER TABLE public.subscriptions ADD CONSTRAINT "subscriptions_tenant_id_key" UNIQUE (tenant_id); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='usage_counters_pkey' AND conrelid='public.usage_counters'::regclass) THEN ALTER TABLE public.usage_counters ADD CONSTRAINT "usage_counters_pkey" PRIMARY KEY (id); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='usage_counters_quantity_check' AND conrelid='public.usage_counters'::regclass) THEN ALTER TABLE public.usage_counters ADD CONSTRAINT "usage_counters_quantity_check" CHECK (quantity >= 0); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='usage_counters_tenant_id_fkey' AND conrelid='public.usage_counters'::regclass) THEN ALTER TABLE public.usage_counters ADD CONSTRAINT "usage_counters_tenant_id_fkey" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='usage_counters_tenant_id_period_start_metric_key' AND conrelid='public.usage_counters'::regclass) THEN ALTER TABLE public.usage_counters ADD CONSTRAINT "usage_counters_tenant_id_period_start_metric_key" UNIQUE (tenant_id, period_start, metric); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='customers_pkey' AND conrelid='public.customers'::regclass) THEN ALTER TABLE public.customers ADD CONSTRAINT "customers_pkey" PRIMARY KEY (id); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='customers_tenant_id_fkey' AND conrelid='public.customers'::regclass) THEN ALTER TABLE public.customers ADD CONSTRAINT "customers_tenant_id_fkey" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='customers_tenant_id_unique' AND conrelid='public.customers'::regclass) THEN ALTER TABLE public.customers ADD CONSTRAINT "customers_tenant_id_unique" UNIQUE (tenant_id, id); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='conversations_assigned_to_fkey' AND conrelid='public.conversations'::regclass) THEN ALTER TABLE public.conversations ADD CONSTRAINT "conversations_assigned_to_fkey" FOREIGN KEY (assigned_to) REFERENCES profiles(id) ON DELETE SET NULL; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='conversations_customer_id_fkey' AND conrelid='public.conversations'::regclass) THEN ALTER TABLE public.conversations ADD CONSTRAINT "conversations_customer_id_fkey" FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE SET NULL; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='conversations_pkey' AND conrelid='public.conversations'::regclass) THEN ALTER TABLE public.conversations ADD CONSTRAINT "conversations_pkey" PRIMARY KEY (id); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='conversations_priority_check' AND conrelid='public.conversations'::regclass) THEN ALTER TABLE public.conversations ADD CONSTRAINT "conversations_priority_check" CHECK (priority = ANY (ARRAY['low'::text, 'normal'::text, 'high'::text, 'urgent'::text])); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='conversations_status_check' AND conrelid='public.conversations'::regclass) THEN ALTER TABLE public.conversations ADD CONSTRAINT "conversations_status_check" CHECK (status = ANY (ARRAY['open'::text, 'pending'::text, 'closed'::text])); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='conversations_tenant_customer_fkey' AND conrelid='public.conversations'::regclass) THEN ALTER TABLE public.conversations ADD CONSTRAINT "conversations_tenant_customer_fkey" FOREIGN KEY (tenant_id, customer_id) REFERENCES customers(tenant_id, id) ON DELETE SET NULL; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='conversations_tenant_id_channel_external_id_key' AND conrelid='public.conversations'::regclass) THEN ALTER TABLE public.conversations ADD CONSTRAINT "conversations_tenant_id_channel_external_id_key" UNIQUE (tenant_id, channel, external_id); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='conversations_tenant_id_fkey' AND conrelid='public.conversations'::regclass) THEN ALTER TABLE public.conversations ADD CONSTRAINT "conversations_tenant_id_fkey" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='messages_conversation_id_fkey' AND conrelid='public.messages'::regclass) THEN ALTER TABLE public.messages ADD CONSTRAINT "messages_conversation_id_fkey" FOREIGN KEY (conversation_id) REFERENCES conversations(id) ON DELETE CASCADE; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='messages_direction_check' AND conrelid='public.messages'::regclass) THEN ALTER TABLE public.messages ADD CONSTRAINT "messages_direction_check" CHECK (direction = ANY (ARRAY['inbound'::text, 'outbound'::text])); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='messages_pkey' AND conrelid='public.messages'::regclass) THEN ALTER TABLE public.messages ADD CONSTRAINT "messages_pkey" PRIMARY KEY (id); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='messages_sender_type_check' AND conrelid='public.messages'::regclass) THEN ALTER TABLE public.messages ADD CONSTRAINT "messages_sender_type_check" CHECK (sender_type = ANY (ARRAY['customer'::text, 'ai'::text, 'human'::text, 'system'::text])); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='messages_tenant_id_external_id_key' AND conrelid='public.messages'::regclass) THEN ALTER TABLE public.messages ADD CONSTRAINT "messages_tenant_id_external_id_key" UNIQUE (tenant_id, external_id); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='messages_tenant_id_fkey' AND conrelid='public.messages'::regclass) THEN ALTER TABLE public.messages ADD CONSTRAINT "messages_tenant_id_fkey" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='products_pkey' AND conrelid='public.products'::regclass) THEN ALTER TABLE public.products ADD CONSTRAINT "products_pkey" PRIMARY KEY (id); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='products_tenant_id_fkey' AND conrelid='public.products'::regclass) THEN ALTER TABLE public.products ADD CONSTRAINT "products_tenant_id_fkey" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='product_variants_pkey' AND conrelid='public.product_variants'::regclass) THEN ALTER TABLE public.product_variants ADD CONSTRAINT "product_variants_pkey" PRIMARY KEY (id); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='product_variants_product_id_fkey' AND conrelid='public.product_variants'::regclass) THEN ALTER TABLE public.product_variants ADD CONSTRAINT "product_variants_product_id_fkey" FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='product_variants_tenant_id_fkey' AND conrelid='public.product_variants'::regclass) THEN ALTER TABLE public.product_variants ADD CONSTRAINT "product_variants_tenant_id_fkey" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='product_variants_tenant_id_product_id_external_id_key' AND conrelid='public.product_variants'::regclass) THEN ALTER TABLE public.product_variants ADD CONSTRAINT "product_variants_tenant_id_product_id_external_id_key" UNIQUE (tenant_id, product_id, external_id); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='knowledge_documents_pkey' AND conrelid='public.knowledge_documents'::regclass) THEN ALTER TABLE public.knowledge_documents ADD CONSTRAINT "knowledge_documents_pkey" PRIMARY KEY (id); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='knowledge_documents_status_check' AND conrelid='public.knowledge_documents'::regclass) THEN ALTER TABLE public.knowledge_documents ADD CONSTRAINT "knowledge_documents_status_check" CHECK (status = ANY (ARRAY['pending'::text, 'active'::text, 'failed'::text, 'archived'::text])); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='knowledge_documents_tenant_id_fkey' AND conrelid='public.knowledge_documents'::regclass) THEN ALTER TABLE public.knowledge_documents ADD CONSTRAINT "knowledge_documents_tenant_id_fkey" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='knowledge_documents_verification_status_check' AND conrelid='public.knowledge_documents'::regclass) THEN ALTER TABLE public.knowledge_documents ADD CONSTRAINT "knowledge_documents_verification_status_check" CHECK (verification_status = ANY (ARRAY['pending'::text, 'verified'::text, 'rejected'::text])); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='knowledge_documents_verified_by_fkey' AND conrelid='public.knowledge_documents'::regclass) THEN ALTER TABLE public.knowledge_documents ADD CONSTRAINT "knowledge_documents_verified_by_fkey" FOREIGN KEY (verified_by) REFERENCES auth.users(id); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='leads_customer_id_fkey' AND conrelid='public.leads'::regclass) THEN ALTER TABLE public.leads ADD CONSTRAINT "leads_customer_id_fkey" FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE SET NULL; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='leads_pkey' AND conrelid='public.leads'::regclass) THEN ALTER TABLE public.leads ADD CONSTRAINT "leads_pkey" PRIMARY KEY (id); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='leads_status_check' AND conrelid='public.leads'::regclass) THEN ALTER TABLE public.leads ADD CONSTRAINT "leads_status_check" CHECK (status = ANY (ARRAY['new'::text, 'qualified'::text, 'won'::text, 'lost'::text])); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='leads_tenant_customer_fkey' AND conrelid='public.leads'::regclass) THEN ALTER TABLE public.leads ADD CONSTRAINT "leads_tenant_customer_fkey" FOREIGN KEY (tenant_id, customer_id) REFERENCES customers(tenant_id, id) ON DELETE SET NULL; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='leads_tenant_id_fkey' AND conrelid='public.leads'::regclass) THEN ALTER TABLE public.leads ADD CONSTRAINT "leads_tenant_id_fkey" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='orders_customer_id_fkey' AND conrelid='public.orders'::regclass) THEN ALTER TABLE public.orders ADD CONSTRAINT "orders_customer_id_fkey" FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE SET NULL; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='orders_payment_status_check' AND conrelid='public.orders'::regclass) THEN ALTER TABLE public.orders ADD CONSTRAINT "orders_payment_status_check" CHECK (payment_status = ANY (ARRAY['unpaid'::text, 'pending'::text, 'paid'::text, 'failed'::text, 'refunded'::text])); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='orders_pkey' AND conrelid='public.orders'::regclass) THEN ALTER TABLE public.orders ADD CONSTRAINT "orders_pkey" PRIMARY KEY (id); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='orders_status_check' AND conrelid='public.orders'::regclass) THEN ALTER TABLE public.orders ADD CONSTRAINT "orders_status_check" CHECK (status = ANY (ARRAY['draft'::text, 'pending'::text, 'confirmed'::text, 'paid'::text, 'fulfilled'::text, 'canceled'::text, 'failed'::text])); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='orders_tenant_customer_fkey' AND conrelid='public.orders'::regclass) THEN ALTER TABLE public.orders ADD CONSTRAINT "orders_tenant_customer_fkey" FOREIGN KEY (tenant_id, customer_id) REFERENCES customers(tenant_id, id) ON DELETE SET NULL; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='orders_tenant_id_fkey' AND conrelid='public.orders'::regclass) THEN ALTER TABLE public.orders ADD CONSTRAINT "orders_tenant_id_fkey" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='order_items_order_id_fkey' AND conrelid='public.order_items'::regclass) THEN ALTER TABLE public.order_items ADD CONSTRAINT "order_items_order_id_fkey" FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='order_items_pkey' AND conrelid='public.order_items'::regclass) THEN ALTER TABLE public.order_items ADD CONSTRAINT "order_items_pkey" PRIMARY KEY (id); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='order_items_product_id_fkey' AND conrelid='public.order_items'::regclass) THEN ALTER TABLE public.order_items ADD CONSTRAINT "order_items_product_id_fkey" FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE SET NULL; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='order_items_quantity_check' AND conrelid='public.order_items'::regclass) THEN ALTER TABLE public.order_items ADD CONSTRAINT "order_items_quantity_check" CHECK (quantity > 0::numeric); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='order_items_tenant_id_fkey' AND conrelid='public.order_items'::regclass) THEN ALTER TABLE public.order_items ADD CONSTRAINT "order_items_tenant_id_fkey" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='order_items_total_check' AND conrelid='public.order_items'::regclass) THEN ALTER TABLE public.order_items ADD CONSTRAINT "order_items_total_check" CHECK (total >= 0::numeric); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='order_items_unit_price_check' AND conrelid='public.order_items'::regclass) THEN ALTER TABLE public.order_items ADD CONSTRAINT "order_items_unit_price_check" CHECK (unit_price >= 0::numeric); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='order_items_variant_id_fkey' AND conrelid='public.order_items'::regclass) THEN ALTER TABLE public.order_items ADD CONSTRAINT "order_items_variant_id_fkey" FOREIGN KEY (variant_id) REFERENCES product_variants(id) ON DELETE SET NULL; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='integration_secrets_integration_id_fkey' AND conrelid='public.integration_secrets'::regclass) THEN ALTER TABLE public.integration_secrets ADD CONSTRAINT "integration_secrets_integration_id_fkey" FOREIGN KEY (integration_id) REFERENCES integrations(id) ON DELETE CASCADE; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='integration_secrets_integration_id_key' AND conrelid='public.integration_secrets'::regclass) THEN ALTER TABLE public.integration_secrets ADD CONSTRAINT "integration_secrets_integration_id_key" UNIQUE (integration_id); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='integration_secrets_pkey' AND conrelid='public.integration_secrets'::regclass) THEN ALTER TABLE public.integration_secrets ADD CONSTRAINT "integration_secrets_pkey" PRIMARY KEY (id); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='integration_secrets_tenant_id_fkey' AND conrelid='public.integration_secrets'::regclass) THEN ALTER TABLE public.integration_secrets ADD CONSTRAINT "integration_secrets_tenant_id_fkey" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='webhook_events_integration_id_fkey' AND conrelid='public.webhook_events'::regclass) THEN ALTER TABLE public.webhook_events ADD CONSTRAINT "webhook_events_integration_id_fkey" FOREIGN KEY (integration_id) REFERENCES integrations(id) ON DELETE SET NULL; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='webhook_events_pkey' AND conrelid='public.webhook_events'::regclass) THEN ALTER TABLE public.webhook_events ADD CONSTRAINT "webhook_events_pkey" PRIMARY KEY (id); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='webhook_events_status_check' AND conrelid='public.webhook_events'::regclass) THEN ALTER TABLE public.webhook_events ADD CONSTRAINT "webhook_events_status_check" CHECK (status = ANY (ARRAY['received'::text, 'processing'::text, 'processed'::text, 'failed'::text, 'ignored'::text])); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='webhook_events_tenant_id_fkey' AND conrelid='public.webhook_events'::regclass) THEN ALTER TABLE public.webhook_events ADD CONSTRAINT "webhook_events_tenant_id_fkey" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE SET NULL; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='ai_usage_events_agent_id_fkey' AND conrelid='public.ai_usage_events'::regclass) THEN ALTER TABLE public.ai_usage_events ADD CONSTRAINT "ai_usage_events_agent_id_fkey" FOREIGN KEY (agent_id) REFERENCES agents(id) ON DELETE SET NULL; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='ai_usage_events_conversation_id_fkey' AND conrelid='public.ai_usage_events'::regclass) THEN ALTER TABLE public.ai_usage_events ADD CONSTRAINT "ai_usage_events_conversation_id_fkey" FOREIGN KEY (conversation_id) REFERENCES conversations(id) ON DELETE SET NULL; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='ai_usage_events_pkey' AND conrelid='public.ai_usage_events'::regclass) THEN ALTER TABLE public.ai_usage_events ADD CONSTRAINT "ai_usage_events_pkey" PRIMARY KEY (id); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='ai_usage_events_tenant_id_fkey' AND conrelid='public.ai_usage_events'::regclass) THEN ALTER TABLE public.ai_usage_events ADD CONSTRAINT "ai_usage_events_tenant_id_fkey" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='followups_conversation_id_fkey' AND conrelid='public.followups'::regclass) THEN ALTER TABLE public.followups ADD CONSTRAINT "followups_conversation_id_fkey" FOREIGN KEY (conversation_id) REFERENCES conversations(id) ON DELETE SET NULL; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='followups_customer_id_fkey' AND conrelid='public.followups'::regclass) THEN ALTER TABLE public.followups ADD CONSTRAINT "followups_customer_id_fkey" FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE SET NULL; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='followups_pkey' AND conrelid='public.followups'::regclass) THEN ALTER TABLE public.followups ADD CONSTRAINT "followups_pkey" PRIMARY KEY (id); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='followups_status_check' AND conrelid='public.followups'::regclass) THEN ALTER TABLE public.followups ADD CONSTRAINT "followups_status_check" CHECK (status = ANY (ARRAY['scheduled'::text, 'processing'::text, 'sent'::text, 'cancelled'::text, 'failed'::text])); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='followups_tenant_customer_fkey' AND conrelid='public.followups'::regclass) THEN ALTER TABLE public.followups ADD CONSTRAINT "followups_tenant_customer_fkey" FOREIGN KEY (tenant_id, customer_id) REFERENCES customers(tenant_id, id) ON DELETE SET NULL; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='followups_tenant_id_fkey' AND conrelid='public.followups'::regclass) THEN ALTER TABLE public.followups ADD CONSTRAINT "followups_tenant_id_fkey" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='agent_test_runs_actor_id_fkey' AND conrelid='public.agent_test_runs'::regclass) THEN ALTER TABLE public.agent_test_runs ADD CONSTRAINT "agent_test_runs_actor_id_fkey" FOREIGN KEY (actor_id) REFERENCES auth.users(id); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='agent_test_runs_agent_id_fkey' AND conrelid='public.agent_test_runs'::regclass) THEN ALTER TABLE public.agent_test_runs ADD CONSTRAINT "agent_test_runs_agent_id_fkey" FOREIGN KEY (agent_id) REFERENCES agents(id) ON DELETE CASCADE; END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='agent_test_runs_pkey' AND conrelid='public.agent_test_runs'::regclass) THEN ALTER TABLE public.agent_test_runs ADD CONSTRAINT "agent_test_runs_pkey" PRIMARY KEY (id); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='agent_test_runs_status_check' AND conrelid='public.agent_test_runs'::regclass) THEN ALTER TABLE public.agent_test_runs ADD CONSTRAINT "agent_test_runs_status_check" CHECK (status = ANY (ARRAY['passed'::text, 'failed'::text])); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='agent_test_runs_tenant_id_fkey' AND conrelid='public.agent_test_runs'::regclass) THEN ALTER TABLE public.agent_test_runs ADD CONSTRAINT "agent_test_runs_tenant_id_fkey" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE; END IF; END $baseline$;

-- Supporting indexes not generated by primary/unique constraints.
CREATE INDEX IF NOT EXISTS tenants_owner_idx ON public.tenants USING btree (owner_id);
CREATE UNIQUE INDEX IF NOT EXISTS tenants_slug_unique ON public.tenants USING btree (slug) WHERE (slug IS NOT NULL);
CREATE INDEX IF NOT EXISTS idx_tenant_members_user ON public.tenant_members USING btree (user_id);
CREATE UNIQUE INDEX IF NOT EXISTS agents_widget_public_key_unique ON public.agents USING btree (widget_public_key) WHERE (widget_public_key IS NOT NULL);
CREATE INDEX IF NOT EXISTS idx_agents_tenant ON public.agents USING btree (tenant_id);
CREATE INDEX IF NOT EXISTS idx_integrations_tenant ON public.integrations USING btree (tenant_id);
CREATE UNIQUE INDEX IF NOT EXISTS integrations_kind_external_unique ON public.integrations USING btree (kind, provider_external_id) WHERE (provider_external_id IS NOT NULL);
CREATE INDEX IF NOT EXISTS integrations_tenant_kind_idx ON public.integrations USING btree (tenant_id, kind);
CREATE INDEX IF NOT EXISTS audit_actor_idx ON public.audit_logs USING btree (actor_id);
CREATE INDEX IF NOT EXISTS audit_tenant_created_idx ON public.audit_logs USING btree (tenant_id, created_at DESC);
CREATE INDEX IF NOT EXISTS subscriptions_plan_idx ON public.subscriptions USING btree (plan_id);
CREATE INDEX IF NOT EXISTS subscriptions_tenant_idx ON public.subscriptions USING btree (tenant_id);
CREATE INDEX IF NOT EXISTS usage_tenant_period_idx ON public.usage_counters USING btree (tenant_id, period_start);
CREATE UNIQUE INDEX IF NOT EXISTS customers_external_key_unique ON public.customers USING btree (tenant_id, external_key) WHERE (external_key IS NOT NULL);
CREATE INDEX IF NOT EXISTS customers_tenant_email_idx ON public.customers USING btree (tenant_id, email);
CREATE INDEX IF NOT EXISTS customers_tenant_name_idx ON public.customers USING btree (tenant_id, name COLLATE "C");
CREATE INDEX IF NOT EXISTS customers_tenant_phone_idx ON public.customers USING btree (tenant_id, phone);
CREATE INDEX IF NOT EXISTS conversations_assigned_idx ON public.conversations USING btree (assigned_to);
CREATE INDEX IF NOT EXISTS conversations_customer_idx ON public.conversations USING btree (customer_id);
CREATE INDEX IF NOT EXISTS conversations_customer_last_message_idx ON public.conversations USING btree (tenant_id, customer_id, last_message_at DESC);
CREATE INDEX IF NOT EXISTS conversations_tenant_inbox_idx ON public.conversations USING btree (tenant_id, last_message_at DESC, status, priority, assigned_to);
CREATE INDEX IF NOT EXISTS conversations_tenant_last_idx ON public.conversations USING btree (tenant_id, last_message_at DESC);
CREATE INDEX IF NOT EXISTS messages_conversation_created_idx ON public.messages USING btree (conversation_id, created_at);
CREATE UNIQUE INDEX IF NOT EXISTS products_external_unique ON public.products USING btree (tenant_id, external_id) WHERE (external_id IS NOT NULL);
CREATE UNIQUE INDEX IF NOT EXISTS products_sku_unique ON public.products USING btree (tenant_id, sku) WHERE (sku IS NOT NULL);
CREATE INDEX IF NOT EXISTS products_tenant_name_idx ON public.products USING btree (tenant_id, name);
CREATE UNIQUE INDEX IF NOT EXISTS products_tenant_sku_unique ON public.products USING btree (tenant_id, sku) WHERE ((sku IS NOT NULL) AND (sku <> ''::text));
CREATE INDEX IF NOT EXISTS idx_product_variants_tenant_product ON public.product_variants USING btree (tenant_id, product_id);
CREATE INDEX IF NOT EXISTS idx_product_variants_tenant_sku ON public.product_variants USING btree (tenant_id, sku);
CREATE INDEX IF NOT EXISTS product_variants_product_fk_idx ON public.product_variants USING btree (product_id);
CREATE UNIQUE INDEX IF NOT EXISTS variants_tenant_external_unique ON public.product_variants USING btree (tenant_id, external_id) WHERE (external_id IS NOT NULL);
CREATE UNIQUE INDEX IF NOT EXISTS variants_tenant_sku_unique ON public.product_variants USING btree (tenant_id, sku) WHERE ((sku IS NOT NULL) AND (sku <> ''::text));
CREATE INDEX IF NOT EXISTS knowledge_documents_verified_by_idx ON public.knowledge_documents USING btree (verified_by);
CREATE INDEX IF NOT EXISTS knowledge_tenant_idx ON public.knowledge_documents USING btree (tenant_id, created_at DESC);
CREATE INDEX IF NOT EXISTS knowledge_verified_tenant_idx ON public.knowledge_documents USING btree (tenant_id, status, verification_status);
CREATE INDEX IF NOT EXISTS leads_customer_created_idx ON public.leads USING btree (tenant_id, customer_id, created_at DESC);
CREATE INDEX IF NOT EXISTS leads_customer_idx ON public.leads USING btree (customer_id);
CREATE INDEX IF NOT EXISTS leads_tenant_idx ON public.leads USING btree (tenant_id, created_at DESC);
CREATE INDEX IF NOT EXISTS leads_tenant_status_idx ON public.leads USING btree (tenant_id, status, updated_at DESC);
CREATE INDEX IF NOT EXISTS orders_customer_created_idx ON public.orders USING btree (tenant_id, customer_id, created_at DESC);
CREATE INDEX IF NOT EXISTS orders_customer_idx ON public.orders USING btree (customer_id);
CREATE UNIQUE INDEX IF NOT EXISTS orders_external_unique ON public.orders USING btree (tenant_id, external_id) WHERE (external_id IS NOT NULL);
CREATE UNIQUE INDEX IF NOT EXISTS orders_tenant_creation_idempotency_key_uq ON public.orders USING btree (tenant_id, creation_idempotency_key) WHERE (creation_idempotency_key IS NOT NULL);
CREATE UNIQUE INDEX IF NOT EXISTS orders_tenant_external_unique ON public.orders USING btree (tenant_id, source_channel, external_id) WHERE (external_id IS NOT NULL);
CREATE INDEX IF NOT EXISTS orders_tenant_idx ON public.orders USING btree (tenant_id, created_at DESC);
CREATE INDEX IF NOT EXISTS order_items_order_idx ON public.order_items USING btree (order_id);
CREATE INDEX IF NOT EXISTS order_items_product_idx ON public.order_items USING btree (product_id);
CREATE INDEX IF NOT EXISTS order_items_tenant_idx ON public.order_items USING btree (tenant_id);
CREATE INDEX IF NOT EXISTS order_items_variant_idx ON public.order_items USING btree (variant_id);
CREATE INDEX IF NOT EXISTS integration_secrets_tenant_idx ON public.integration_secrets USING btree (tenant_id);
CREATE INDEX IF NOT EXISTS idx_webhook_tenant_received ON public.webhook_events USING btree (tenant_id, received_at DESC);
CREATE INDEX IF NOT EXISTS webhook_events_integration_idx ON public.webhook_events USING btree (integration_id);
CREATE UNIQUE INDEX IF NOT EXISTS webhook_events_provider_external_unique ON public.webhook_events USING btree (provider, external_event_id) WHERE (external_event_id IS NOT NULL);
CREATE INDEX IF NOT EXISTS ai_usage_agent_idx ON public.ai_usage_events USING btree (agent_id);
CREATE INDEX IF NOT EXISTS ai_usage_conversation_idx ON public.ai_usage_events USING btree (conversation_id);
CREATE INDEX IF NOT EXISTS idx_ai_usage_tenant_created ON public.ai_usage_events USING btree (tenant_id, created_at DESC);
CREATE INDEX IF NOT EXISTS followups_conversation_idx ON public.followups USING btree (conversation_id);
CREATE INDEX IF NOT EXISTS followups_customer_idx ON public.followups USING btree (customer_id);
CREATE INDEX IF NOT EXISTS followups_customer_scheduled_idx ON public.followups USING btree (tenant_id, customer_id, scheduled_for);
CREATE INDEX IF NOT EXISTS idx_followups_due ON public.followups USING btree (status, scheduled_for);
CREATE INDEX IF NOT EXISTS agent_test_runs_actor_id_idx ON public.agent_test_runs USING btree (actor_id);
CREATE INDEX IF NOT EXISTS agent_test_runs_agent_id_idx ON public.agent_test_runs USING btree (agent_id);
CREATE INDEX IF NOT EXISTS agent_test_runs_lookup_idx ON public.agent_test_runs USING btree (tenant_id, agent_id, created_at DESC);

-- Six helper functions required by the captured policies and baseline triggers.
CREATE OR REPLACE FUNCTION private.audit_knowledge_document_change()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$
declare
  v_action text;
  v_reason text;
begin
  if tg_op = 'INSERT' then
    v_action := 'knowledge.created';
    v_reason := 'Business Brain document created';
    insert into public.audit_logs (
      tenant_id, actor_id, action, resource_type, resource_id, old_data, new_data, reason
    ) values (
      new.tenant_id, auth.uid(), v_action, 'knowledge_document', new.id, null, to_jsonb(new), v_reason
    );
    return new;
  end if;

  if old.verification_status is distinct from new.verification_status
     and new.verification_status = 'verified' then
    v_action := 'knowledge.verified';
    v_reason := 'Business Brain document verified';
  elsif old.verification_status is distinct from new.verification_status
     and new.verification_status = 'rejected' then
    v_action := 'knowledge.rejected';
    v_reason := 'Business Brain document rejected';
  else
    v_action := 'knowledge.updated';
    v_reason := 'Business Brain document updated';
  end if;

  insert into public.audit_logs (
    tenant_id, actor_id, action, resource_type, resource_id, old_data, new_data, reason
  ) values (
    new.tenant_id, auth.uid(), v_action, 'knowledge_document', new.id, to_jsonb(old), to_jsonb(new), v_reason
  );
  return new;
end;
$function$;
REVOKE ALL ON FUNCTION private.audit_knowledge_document_change() FROM PUBLIC, anon, authenticated, service_role;

CREATE OR REPLACE FUNCTION private.is_tenant_admin(p_tenant uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$ select exists(select 1 from public.tenant_members tm where tm.tenant_id=p_tenant and tm.user_id=auth.uid() and tm.role in ('owner','admin')); $function$;
REVOKE ALL ON FUNCTION private.is_tenant_admin(uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION private.is_tenant_admin(uuid) TO "authenticated";

CREATE OR REPLACE FUNCTION private.is_tenant_knowledge_editor(p_tenant uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (
    select 1
    from public.tenant_members tm
    where tm.tenant_id = p_tenant
      and tm.user_id = auth.uid()
      and tm.role in ('owner', 'admin', 'manager')
  );
$function$;
REVOKE ALL ON FUNCTION private.is_tenant_knowledge_editor(uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION private.is_tenant_knowledge_editor(uuid) TO "authenticated";

CREATE OR REPLACE FUNCTION private.is_tenant_member(p_tenant uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$ select exists(select 1 from public.tenant_members tm where tm.tenant_id=p_tenant and tm.user_id=auth.uid()); $function$;
REVOKE ALL ON FUNCTION private.is_tenant_member(uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION private.is_tenant_member(uuid) TO "authenticated";

CREATE OR REPLACE FUNCTION private.prevent_knowledge_tenant_reassignment()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$
begin
  if old.tenant_id is distinct from new.tenant_id then
    raise exception 'knowledge_document_tenant_immutable'
      using errcode = '42501';
  end if;
  return new;
end;
$function$;
REVOKE ALL ON FUNCTION private.prevent_knowledge_tenant_reassignment() FROM PUBLIC, anon, authenticated, service_role;

CREATE OR REPLACE FUNCTION public.handle_new_user()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  insert into public.profiles(id,full_name)
  values(new.id,coalesce(new.raw_user_meta_data->>'full_name',''))
  on conflict (id) do nothing;
  return new;
end;
$function$;
REVOKE ALL ON FUNCTION public.handle_new_user() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.handle_new_user() TO "service_role";


-- Row-level security and exact captured policies.
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='profiles' AND policyname='profiles_self') THEN CREATE POLICY "profiles_self" ON public.profiles FOR ALL TO "authenticated" USING ((( SELECT auth.uid() AS uid) = id)) WITH CHECK ((( SELECT auth.uid() AS uid) = id)); END IF; END $baseline$;
ALTER TABLE public.tenants ENABLE ROW LEVEL SECURITY;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='tenants' AND policyname='tenants_admin_update') THEN CREATE POLICY "tenants_admin_update" ON public.tenants FOR UPDATE TO "authenticated" USING (( SELECT private.is_tenant_admin(tenants.id) AS is_tenant_admin)) WITH CHECK (( SELECT private.is_tenant_admin(tenants.id) AS is_tenant_admin)); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='tenants' AND policyname='tenants_member_read') THEN CREATE POLICY "tenants_member_read" ON public.tenants FOR SELECT TO "authenticated" USING (( SELECT private.is_tenant_member(tenants.id) AS is_tenant_member)); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='tenants' AND policyname='tenants_owner_insert') THEN CREATE POLICY "tenants_owner_insert" ON public.tenants FOR INSERT TO "authenticated" WITH CHECK ((( SELECT auth.uid() AS uid) = owner_id)); END IF; END $baseline$;
ALTER TABLE public.tenant_members ENABLE ROW LEVEL SECURITY;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='tenant_members' AND policyname='tenant_members_admin_delete') THEN CREATE POLICY "tenant_members_admin_delete" ON public.tenant_members FOR DELETE TO "authenticated" USING ((( SELECT private.is_tenant_admin(tenant_members.tenant_id) AS is_tenant_admin) AND (role <> 'owner'::text))); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='tenant_members' AND policyname='tenant_members_admin_update') THEN CREATE POLICY "tenant_members_admin_update" ON public.tenant_members FOR UPDATE TO "authenticated" USING ((( SELECT private.is_tenant_admin(tenant_members.tenant_id) AS is_tenant_admin) AND (role <> 'owner'::text))) WITH CHECK ((( SELECT private.is_tenant_admin(tenant_members.tenant_id) AS is_tenant_admin) AND (role = ANY (ARRAY['admin'::text, 'manager'::text, 'sales'::text, 'support'::text, 'viewer'::text])))); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='tenant_members' AND policyname='tenant_members_insert') THEN CREATE POLICY "tenant_members_insert" ON public.tenant_members FOR INSERT TO "authenticated" WITH CHECK (((( SELECT private.is_tenant_admin(tenant_members.tenant_id) AS is_tenant_admin) AND (role = ANY (ARRAY['admin'::text, 'manager'::text, 'sales'::text, 'support'::text, 'viewer'::text]))) OR ((user_id = ( SELECT auth.uid() AS uid)) AND (role = 'owner'::text) AND (EXISTS ( SELECT 1
   FROM tenants t
  WHERE ((t.id = tenant_members.tenant_id) AND (t.owner_id = ( SELECT auth.uid() AS uid)))))))); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='tenant_members' AND policyname='tenant_members_member_read') THEN CREATE POLICY "tenant_members_member_read" ON public.tenant_members FOR SELECT TO "authenticated" USING (( SELECT private.is_tenant_member(tenant_members.tenant_id) AS is_tenant_member)); END IF; END $baseline$;
ALTER TABLE public.agents ENABLE ROW LEVEL SECURITY;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='agents' AND policyname='agents_member_access') THEN CREATE POLICY "agents_member_access" ON public.agents FOR ALL TO "authenticated" USING (( SELECT private.is_tenant_member(agents.tenant_id) AS is_tenant_member)) WITH CHECK (( SELECT private.is_tenant_member(agents.tenant_id) AS is_tenant_member)); END IF; END $baseline$;
ALTER TABLE public.integrations ENABLE ROW LEVEL SECURITY;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='integrations' AND policyname='integrations_member_access') THEN CREATE POLICY "integrations_member_access" ON public.integrations FOR ALL TO "authenticated" USING (( SELECT private.is_tenant_member(integrations.tenant_id) AS is_tenant_member)) WITH CHECK (( SELECT private.is_tenant_member(integrations.tenant_id) AS is_tenant_member)); END IF; END $baseline$;
ALTER TABLE public.audit_logs ENABLE ROW LEVEL SECURITY;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='audit_logs' AND policyname='audit_member_insert') THEN CREATE POLICY "audit_member_insert" ON public.audit_logs FOR INSERT TO "authenticated" WITH CHECK ((( SELECT private.is_tenant_member(audit_logs.tenant_id) AS is_tenant_member) AND (actor_id = ( SELECT auth.uid() AS uid)))); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='audit_logs' AND policyname='audit_member_read') THEN CREATE POLICY "audit_member_read" ON public.audit_logs FOR SELECT TO "authenticated" USING (( SELECT private.is_tenant_member(audit_logs.tenant_id) AS is_tenant_member)); END IF; END $baseline$;
ALTER TABLE public.plans ENABLE ROW LEVEL SECURITY;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='plans' AND policyname='plans_read_authenticated') THEN CREATE POLICY "plans_read_authenticated" ON public.plans FOR SELECT TO "authenticated" USING ((active = true)); END IF; END $baseline$;
ALTER TABLE public.subscriptions ENABLE ROW LEVEL SECURITY;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='subscriptions' AND policyname='subscriptions_admin_delete') THEN CREATE POLICY "subscriptions_admin_delete" ON public.subscriptions FOR DELETE TO "authenticated" USING (( SELECT private.is_tenant_admin(subscriptions.tenant_id) AS is_tenant_admin)); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='subscriptions' AND policyname='subscriptions_admin_insert') THEN CREATE POLICY "subscriptions_admin_insert" ON public.subscriptions FOR INSERT TO "authenticated" WITH CHECK (( SELECT private.is_tenant_admin(subscriptions.tenant_id) AS is_tenant_admin)); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='subscriptions' AND policyname='subscriptions_admin_update') THEN CREATE POLICY "subscriptions_admin_update" ON public.subscriptions FOR UPDATE TO "authenticated" USING (( SELECT private.is_tenant_admin(subscriptions.tenant_id) AS is_tenant_admin)) WITH CHECK (( SELECT private.is_tenant_admin(subscriptions.tenant_id) AS is_tenant_admin)); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='subscriptions' AND policyname='subscriptions_member_read') THEN CREATE POLICY "subscriptions_member_read" ON public.subscriptions FOR SELECT TO "authenticated" USING (( SELECT private.is_tenant_member(subscriptions.tenant_id) AS is_tenant_member)); END IF; END $baseline$;
ALTER TABLE public.usage_counters ENABLE ROW LEVEL SECURITY;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='usage_counters' AND policyname='usage_member') THEN CREATE POLICY "usage_member" ON public.usage_counters FOR SELECT TO "authenticated" USING (( SELECT private.is_tenant_member(usage_counters.tenant_id) AS is_tenant_member)); END IF; END $baseline$;
ALTER TABLE public.customers ENABLE ROW LEVEL SECURITY;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='customers' AND policyname='customers_member') THEN CREATE POLICY "customers_member" ON public.customers FOR ALL TO "authenticated" USING (( SELECT private.is_tenant_member(customers.tenant_id) AS is_tenant_member)) WITH CHECK (( SELECT private.is_tenant_member(customers.tenant_id) AS is_tenant_member)); END IF; END $baseline$;
ALTER TABLE public.conversations ENABLE ROW LEVEL SECURITY;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='conversations' AND policyname='conversations_member') THEN CREATE POLICY "conversations_member" ON public.conversations FOR ALL TO "authenticated" USING (( SELECT private.is_tenant_member(conversations.tenant_id) AS is_tenant_member)) WITH CHECK (( SELECT private.is_tenant_member(conversations.tenant_id) AS is_tenant_member)); END IF; END $baseline$;
ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='messages' AND policyname='messages_member') THEN CREATE POLICY "messages_member" ON public.messages FOR ALL TO "authenticated" USING (( SELECT private.is_tenant_member(messages.tenant_id) AS is_tenant_member)) WITH CHECK (( SELECT private.is_tenant_member(messages.tenant_id) AS is_tenant_member)); END IF; END $baseline$;
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='products' AND policyname='products_member') THEN CREATE POLICY "products_member" ON public.products FOR ALL TO "authenticated" USING (( SELECT private.is_tenant_member(products.tenant_id) AS is_tenant_member)) WITH CHECK (( SELECT private.is_tenant_member(products.tenant_id) AS is_tenant_member)); END IF; END $baseline$;
ALTER TABLE public.product_variants ENABLE ROW LEVEL SECURITY;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='product_variants' AND policyname='product_variants_member') THEN CREATE POLICY "product_variants_member" ON public.product_variants FOR ALL TO "authenticated" USING (( SELECT private.is_tenant_member(product_variants.tenant_id) AS is_tenant_member)) WITH CHECK (( SELECT private.is_tenant_member(product_variants.tenant_id) AS is_tenant_member)); END IF; END $baseline$;
ALTER TABLE public.knowledge_documents ENABLE ROW LEVEL SECURITY;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='knowledge_documents' AND policyname='knowledge_editor_insert') THEN CREATE POLICY "knowledge_editor_insert" ON public.knowledge_documents FOR INSERT TO "authenticated" WITH CHECK (private.is_tenant_knowledge_editor(tenant_id)); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='knowledge_documents' AND policyname='knowledge_editor_update') THEN CREATE POLICY "knowledge_editor_update" ON public.knowledge_documents FOR UPDATE TO "authenticated" USING (private.is_tenant_knowledge_editor(tenant_id)) WITH CHECK (private.is_tenant_knowledge_editor(tenant_id)); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='knowledge_documents' AND policyname='knowledge_member_read') THEN CREATE POLICY "knowledge_member_read" ON public.knowledge_documents FOR SELECT TO "authenticated" USING (private.is_tenant_member(tenant_id)); END IF; END $baseline$;
ALTER TABLE public.leads ENABLE ROW LEVEL SECURITY;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='leads' AND policyname='leads_member') THEN CREATE POLICY "leads_member" ON public.leads FOR ALL TO "authenticated" USING (( SELECT private.is_tenant_member(leads.tenant_id) AS is_tenant_member)) WITH CHECK (( SELECT private.is_tenant_member(leads.tenant_id) AS is_tenant_member)); END IF; END $baseline$;
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='orders' AND policyname='orders_member') THEN CREATE POLICY "orders_member" ON public.orders FOR ALL TO "authenticated" USING (( SELECT private.is_tenant_member(orders.tenant_id) AS is_tenant_member)) WITH CHECK (( SELECT private.is_tenant_member(orders.tenant_id) AS is_tenant_member)); END IF; END $baseline$;
ALTER TABLE public.order_items ENABLE ROW LEVEL SECURITY;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='order_items' AND policyname='order_items_member') THEN CREATE POLICY "order_items_member" ON public.order_items FOR ALL TO "authenticated" USING (( SELECT private.is_tenant_member(order_items.tenant_id) AS is_tenant_member)) WITH CHECK (( SELECT private.is_tenant_member(order_items.tenant_id) AS is_tenant_member)); END IF; END $baseline$;
ALTER TABLE public.integration_secrets ENABLE ROW LEVEL SECURITY;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='integration_secrets' AND policyname='integration_secrets_member_none') THEN CREATE POLICY "integration_secrets_member_none" ON public.integration_secrets FOR ALL TO "authenticated" USING (false) WITH CHECK (false); END IF; END $baseline$;
ALTER TABLE public.webhook_events ENABLE ROW LEVEL SECURITY;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='webhook_events' AND policyname='webhook_events_member_read') THEN CREATE POLICY "webhook_events_member_read" ON public.webhook_events FOR SELECT TO "authenticated" USING (( SELECT private.is_tenant_member(webhook_events.tenant_id) AS is_tenant_member)); END IF; END $baseline$;
ALTER TABLE public.ai_usage_events ENABLE ROW LEVEL SECURITY;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='ai_usage_events' AND policyname='ai_usage_member_read') THEN CREATE POLICY "ai_usage_member_read" ON public.ai_usage_events FOR SELECT TO "authenticated" USING (( SELECT private.is_tenant_member(ai_usage_events.tenant_id) AS is_tenant_member)); END IF; END $baseline$;
ALTER TABLE public.followups ENABLE ROW LEVEL SECURITY;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='followups' AND policyname='followups_member_access') THEN CREATE POLICY "followups_member_access" ON public.followups FOR ALL TO "authenticated" USING (( SELECT private.is_tenant_member(followups.tenant_id) AS is_tenant_member)) WITH CHECK (( SELECT private.is_tenant_member(followups.tenant_id) AS is_tenant_member)); END IF; END $baseline$;
ALTER TABLE public.agent_test_runs ENABLE ROW LEVEL SECURITY;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='agent_test_runs' AND policyname='agent_test_runs_member_read') THEN CREATE POLICY "agent_test_runs_member_read" ON public.agent_test_runs FOR SELECT TO PUBLIC USING (private.is_tenant_member(tenant_id)); END IF; END $baseline$;

-- Missing application triggers whose tables/functions exist at this migration point.
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname='knowledge_document_audit_after_write' AND tgrelid='public.knowledge_documents'::regclass AND NOT tgisinternal) THEN CREATE TRIGGER knowledge_document_audit_after_write AFTER INSERT OR UPDATE ON knowledge_documents FOR EACH ROW EXECUTE FUNCTION private.audit_knowledge_document_change(); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname='knowledge_document_tenant_immutable' AND tgrelid='public.knowledge_documents'::regclass AND NOT tgisinternal) THEN CREATE TRIGGER knowledge_document_tenant_immutable BEFORE UPDATE OF tenant_id ON knowledge_documents FOR EACH ROW EXECUTE FUNCTION private.prevent_knowledge_tenant_reassignment(); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname='on_auth_user_created' AND tgrelid='auth.users'::regclass AND NOT tgisinternal) THEN CREATE TRIGGER on_auth_user_created AFTER INSERT ON auth.users FOR EACH ROW EXECUTE FUNCTION public.handle_new_user(); END IF; END $baseline$;

GRANT ALL PRIVILEGES ON SEQUENCE public.audit_logs_id_seq TO anon, authenticated, service_role;
ALTER SEQUENCE public.audit_logs_id_seq OWNED BY public.audit_logs.id;

-- FORCE ROW LEVEL SECURITY is intentionally not enabled; see docs/SCHEMA-EVIDENCE.json security_review.
