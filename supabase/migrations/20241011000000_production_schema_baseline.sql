-- PRODUCTION SCHEMA BASELINE (REPRODUCIBILITY ONLY)
-- Read-only catalog evidence from Supabase project kgkqnvfsgalyhdxqcffl, captured 2026-12-22.
-- Restores the 23 public tables lacking CREATE TABLE definitions in tracked migrations.
-- DO NOT APPLY TO PRODUCTION. Intended for clean-database reconstruction and review.
-- Captured policies, function bodies, function ACLs, table grants, and application triggers are reproduced as observed.
-- Supabase-managed auth schema is assumed to exist; auth.users is managed by Supabase.

CREATE SCHEMA IF NOT EXISTS private;

CREATE SEQUENCE IF NOT EXISTS public.audit_logs_id_seq AS bigint INCREMENT BY 1 MINVALUE 1 MAXVALUE 9223372036854776000 START WITH 1 CACHE 1 NO CYCLE;

-- Table definitions; foreign keys and other constraints follow after all tables exist.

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

-- Match observed table grants. RLS policies remain the row-level authorization boundary.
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

-- RLS and exact observed policies. Policies targeting PUBLIC are retained here for fidelity; see security review.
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

-- Application functions from public/private schemas; retain captured ACLs and search_path settings.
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
$function$
REVOKE ALL ON FUNCTION private.audit_knowledge_document_change() FROM PUBLIC, anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION private.is_tenant_admin(p_tenant uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$ select exists(select 1 from public.tenant_members tm where tm.tenant_id=p_tenant and tm.user_id=auth.uid() and tm.role in ('owner','admin')); $function$
REVOKE ALL ON FUNCTION private.is_tenant_admin(p_tenant uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION private.is_tenant_admin(p_tenant uuid) TO "authenticated";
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
$function$
REVOKE ALL ON FUNCTION private.is_tenant_knowledge_editor(p_tenant uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION private.is_tenant_knowledge_editor(p_tenant uuid) TO "authenticated";
CREATE OR REPLACE FUNCTION private.is_tenant_member(p_tenant uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$ select exists(select 1 from public.tenant_members tm where tm.tenant_id=p_tenant and tm.user_id=auth.uid()); $function$
REVOKE ALL ON FUNCTION private.is_tenant_member(p_tenant uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION private.is_tenant_member(p_tenant uuid) TO "authenticated";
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
$function$
REVOKE ALL ON FUNCTION private.prevent_knowledge_tenant_reassignment() FROM PUBLIC, anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.ai_action_confirmations_immutable_guard()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public', 'pg_temp'
AS $function$
begin
  if new.tenant_id<>old.tenant_id or new.agent_id is distinct from old.agent_id or new.conversation_id is distinct from old.conversation_id or new.customer_id is distinct from old.customer_id or new.action_type<>old.action_type or new.payload<>old.payload or new.payload_hash<>old.payload_hash or new.token_hash<>old.token_hash or new.expires_at<>old.expires_at or new.created_at<>old.created_at then
    raise exception 'confirmation_immutable';
  end if;
  return new;
end
$function$
REVOKE ALL ON FUNCTION public.ai_action_confirmations_immutable_guard() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ai_action_confirmations_immutable_guard() TO PUBLIC;
GRANT EXECUTE ON FUNCTION public.ai_action_confirmations_immutable_guard() TO "anon";
GRANT EXECUTE ON FUNCTION public.ai_action_confirmations_immutable_guard() TO "authenticated";
GRANT EXECUTE ON FUNCTION public.ai_action_confirmations_immutable_guard() TO "service_role";
CREATE OR REPLACE FUNCTION public.bootstrap_tenant(p_business_name text, p_business_type text, p_agent_name text)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_uid uuid := auth.uid();
  v_tenant uuid;
  v_slug text;
  v_agent uuid;
  v_plan uuid;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '42501';
  end if;

  if pg_catalog.length(pg_catalog.btrim(coalesce(p_business_name, ''))) < 2
     or pg_catalog.length(pg_catalog.btrim(p_business_name)) > 120 then
    raise exception 'invalid_business_name';
  end if;
  if pg_catalog.length(pg_catalog.btrim(coalesce(p_business_type, ''))) < 2
     or pg_catalog.length(pg_catalog.btrim(p_business_type)) > 80 then
    raise exception 'invalid_business_type';
  end if;
  if pg_catalog.length(pg_catalog.btrim(coalesce(p_agent_name, ''))) < 2
     or pg_catalog.length(pg_catalog.btrim(p_agent_name)) > 80 then
    raise exception 'invalid_agent_name';
  end if;

  v_slug := pg_catalog.regexp_replace(pg_catalog.lower(pg_catalog.btrim(p_business_name)), '[^a-z0-9]+', '-', 'g');
  v_slug := pg_catalog.btrim(v_slug, '-');
  if v_slug = '' then v_slug := 'business'; end if;
  v_slug := pg_catalog.left(v_slug, 70) || '-' ||
    pg_catalog.substr(pg_catalog.replace(pg_catalog.gen_random_uuid()::text, '-', ''), 1, 8);

  insert into public.tenants(owner_id, name, slug, business_type, onboarding_step, onboarding_completed)
    values (v_uid, pg_catalog.btrim(p_business_name), v_slug, pg_catalog.btrim(p_business_type), 4, false)
    returning id into v_tenant;

  insert into public.tenant_members(tenant_id, user_id, role)
    values (v_tenant, v_uid, 'owner');

  insert into public.agents(tenant_id, name, status, language, language_mode)
    values (v_tenant, pg_catalog.btrim(p_agent_name), 'draft', 'auto', 'auto')
    returning id into v_agent;

  insert into public.integrations(tenant_id, kind, status, display_name)
    select v_tenant, k, 'not_connected', pg_catalog.initcap(pg_catalog.replace(k, '_', ' '))
    from pg_catalog.unnest(array[
      'website','whatsapp_meta','whatsapp_evolution','shopify','woocommerce',
      'instagram','facebook','email','google_sheets','crm','pos','custom_api'
    ]) as kinds(k);

  select id into v_plan from public.plans where code = 'trial' and active = true limit 1;
  if v_plan is null then raise exception 'trial_plan_missing'; end if;

  insert into public.subscriptions(tenant_id, plan_id, status)
    values (v_tenant, v_plan, 'trial');

  insert into public.audit_logs(tenant_id, actor_id, action, resource_type, resource_id, new_data)
    values (v_tenant, v_uid, 'tenant_bootstrap', 'tenant', v_tenant,
      pg_catalog.jsonb_build_object('agent_id', v_agent));

  return v_tenant;
end;
$function$
REVOKE ALL ON FUNCTION public.bootstrap_tenant(p_business_name text, p_business_type text, p_agent_name text) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.bootstrap_tenant(p_business_name text, p_business_type text, p_agent_name text) TO "service_role";
GRANT EXECUTE ON FUNCTION public.bootstrap_tenant(p_business_name text, p_business_type text, p_agent_name text) TO "authenticated";
CREATE OR REPLACE FUNCTION public.confirm_ai_action(p_tenant_id uuid, p_token_hash text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  c public.ai_action_confirmations%rowtype;
begin
  if auth.uid() is null
     or not exists (
       select 1 from public.tenant_members tm
       where tm.tenant_id=p_tenant_id and tm.user_id=auth.uid()
     ) then
    raise exception 'not_authorized';
  end if;

  select * into c
  from public.ai_action_confirmations
  where tenant_id=p_tenant_id
    and token_hash=p_token_hash
  for update;

  if not found then raise exception 'confirmation_not_found'; end if;
  if c.consumed_at is not null then raise exception 'confirmation_already_used'; end if;
  if c.expires_at <= now() then raise exception 'confirmation_expired'; end if;

  if c.confirmed_at is null then
    update public.ai_action_confirmations
    set confirmed_at=now(),confirmed_by=auth.uid()
    where id=c.id;
  end if;

  return jsonb_build_object(
    'confirmation_id',c.id,
    'action_type',c.action_type,
    'confirmed',true,
    'expires_at',c.expires_at
  );
end
$function$
REVOKE ALL ON FUNCTION public.confirm_ai_action(p_tenant_id uuid, p_token_hash text) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.confirm_ai_action(p_tenant_id uuid, p_token_hash text) TO "authenticated";
GRANT EXECUTE ON FUNCTION public.confirm_ai_action(p_tenant_id uuid, p_token_hash text) TO "service_role";
CREATE OR REPLACE FUNCTION public.consume_usage(p_tenant_id uuid, p_metric text, p_quantity bigint, p_limit bigint)
 RETURNS TABLE(allowed boolean, quantity bigint)
 LANGUAGE plpgsql
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
 v_period date:=date_trunc('month',now())::date;
 v_qty bigint;
 v_limit bigint;
begin
 if p_quantity is null or p_quantity<=0 then raise exception 'invalid_usage_request'; end if;
 if not exists(select 1 from tenant_members where tenant_id=p_tenant_id and user_id=auth.uid()) then raise exception 'not_authorized'; end if;
 select (pl.limits->>p_metric)::bigint into v_limit
 from subscriptions sub join plans pl on pl.id=sub.plan_id
 where sub.tenant_id=p_tenant_id
 order by sub.created_at desc
 limit 1;
 if v_limit is null or v_limit<0 then raise exception 'usage_limit_not_configured'; end if;
 insert into usage_counters(tenant_id,period_start,metric,quantity,updated_at)
 values(p_tenant_id,v_period,p_metric,p_quantity,now())
 on conflict(tenant_id,period_start,metric) do update
 set quantity=usage_counters.quantity+p_quantity,updated_at=now()
 returning usage_counters.quantity into v_qty;
 if v_qty>v_limit then
   update usage_counters set quantity=quantity-p_quantity,updated_at=now()
   where tenant_id=p_tenant_id and period_start=v_period and metric=p_metric
   returning quantity into v_qty;
   return query select false,v_qty;
 end if;
 return query select true,v_qty;
end
$function$
REVOKE ALL ON FUNCTION public.consume_usage(p_tenant_id uuid, p_metric text, p_quantity bigint, p_limit bigint) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.consume_usage(p_tenant_id uuid, p_metric text, p_quantity bigint, p_limit bigint) TO "authenticated";
GRANT EXECUTE ON FUNCTION public.consume_usage(p_tenant_id uuid, p_metric text, p_quantity bigint, p_limit bigint) TO "service_role";
CREATE OR REPLACE FUNCTION public.create_order_atomic(p_tenant_id uuid, p_customer_id uuid, p_source_channel text, p_currency text, p_items jsonb, p_idempotency_key text)
 RETURNS uuid
 LANGUAGE plpgsql
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare v_order uuid; v_item jsonb; v_product uuid; v_variant uuid; v_qty numeric; v_unit numeric; v_total numeric:=0; v_name text; v_avail boolean; v_inv numeric; v_variant_inv numeric;
begin
 if auth.uid() is null or not exists(select 1 from public.tenant_members where tenant_id=p_tenant_id and user_id=auth.uid() and role in ('owner','admin','manager','sales')) then raise exception 'not_authorized'; end if;
 if not exists(select 1 from public.subscriptions sub join public.plans pl on pl.id=sub.plan_id where sub.tenant_id=p_tenant_id and sub.status in ('active','trial') and sub.starts_at<=now() and (sub.ends_at is null or sub.ends_at>now()) and coalesce((pl.features->>'orders')::boolean,false)=true) then raise exception 'plan_inactive'; end if;
 if p_idempotency_key is null or length(trim(p_idempotency_key))<8 or length(trim(p_idempotency_key))>200 then raise exception 'invalid_idempotency_key'; end if;
 select id into v_order from public.orders where tenant_id=p_tenant_id and creation_idempotency_key=trim(p_idempotency_key) limit 1; if v_order is not null then return v_order; end if;
 if p_customer_id is not null and not exists(select 1 from public.customers where tenant_id=p_tenant_id and id=p_customer_id) then raise exception 'customer_not_found'; end if;
 if jsonb_typeof(p_items)<>'array' or jsonb_array_length(p_items)=0 or jsonb_array_length(p_items)>50 then raise exception 'invalid_items'; end if;
 v_order:=gen_random_uuid();
 insert into public.orders(id,tenant_id,customer_id,status,currency,subtotal,discount,total,payment_status,source_channel,metadata,creation_idempotency_key) values(v_order,p_tenant_id,p_customer_id,'pending',coalesce(nullif(p_currency,''),'PKR'),0,0,0,'unpaid',nullif(p_source_channel,''),'{}'::jsonb,trim(p_idempotency_key));
 for v_item in select value from jsonb_array_elements(p_items) loop
  v_product:=nullif(v_item->>'product_id','')::uuid; v_variant:=nullif(v_item->>'variant_id','')::uuid; v_qty:=coalesce((v_item->>'quantity')::numeric,0);
  if v_qty<=0 or v_qty>10000 then raise exception 'invalid_quantity'; end if;
  if v_variant is not null then
   select coalesce(pv.sale_price,pv.price),pv.availability,pv.inventory_quantity,pv.product_id,p.name into v_unit,v_avail,v_variant_inv,v_product,v_name from public.product_variants pv join public.products p on p.id=pv.product_id and p.tenant_id=pv.tenant_id where pv.tenant_id=p_tenant_id and pv.id=v_variant for update;
   if v_unit is null then raise exception 'variant_price_unavailable'; end if;
   if v_avail is false or (v_variant_inv is not null and v_variant_inv<v_qty) then raise exception 'insufficient_inventory'; end if;
   update public.product_variants set inventory_quantity=case when inventory_quantity is null then null else inventory_quantity-v_qty end where tenant_id=p_tenant_id and id=v_variant;
  elsif v_product is not null then
   select coalesce(sale_price,price),availability,inventory_quantity,name into v_unit,v_avail,v_inv,v_name from public.products where tenant_id=p_tenant_id and id=v_product for update;
   if v_unit is null then raise exception 'product_price_unavailable'; end if;
   if v_avail is false or (v_inv is not null and v_inv<v_qty) then raise exception 'insufficient_inventory'; end if;
   update public.products set inventory_quantity=case when inventory_quantity is null then null else inventory_quantity-v_qty end where tenant_id=p_tenant_id and id=v_product;
  else raise exception 'product_required'; end if;
  v_total:=v_total+(v_unit*v_qty); insert into public.order_items(tenant_id,order_id,product_id,variant_id,quantity,unit_price,total,metadata) values(p_tenant_id,v_order,v_product,v_variant,v_qty,v_unit,v_unit*v_qty,jsonb_build_object('product_name',v_name));
 end loop;
 update public.orders set subtotal=v_total,total=v_total where id=v_order and tenant_id=p_tenant_id; return v_order;
exception when unique_violation then select id into v_order from public.orders where tenant_id=p_tenant_id and creation_idempotency_key=trim(p_idempotency_key) limit 1; if v_order is not null then return v_order; end if; raise;
when invalid_text_representation then raise exception 'invalid_item_id';
end
$function$
REVOKE ALL ON FUNCTION public.create_order_atomic(p_tenant_id uuid, p_customer_id uuid, p_source_channel text, p_currency text, p_items jsonb, p_idempotency_key text) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.create_order_atomic(p_tenant_id uuid, p_customer_id uuid, p_source_channel text, p_currency text, p_items jsonb, p_idempotency_key text) TO PUBLIC;
GRANT EXECUTE ON FUNCTION public.create_order_atomic(p_tenant_id uuid, p_customer_id uuid, p_source_channel text, p_currency text, p_items jsonb, p_idempotency_key text) TO "anon";
GRANT EXECUTE ON FUNCTION public.create_order_atomic(p_tenant_id uuid, p_customer_id uuid, p_source_channel text, p_currency text, p_items jsonb, p_idempotency_key text) TO "authenticated";
GRANT EXECUTE ON FUNCTION public.create_order_atomic(p_tenant_id uuid, p_customer_id uuid, p_source_channel text, p_currency text, p_items jsonb, p_idempotency_key text) TO "service_role";
CREATE OR REPLACE FUNCTION public.create_order_confirmation(p_tenant_id uuid, p_agent_id uuid, p_conversation_id uuid, p_customer_id uuid, p_payload jsonb, p_token_hash text, p_expires_at timestamp with time zone)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  confirmation_id uuid;
begin
  if auth.uid() is null
     or not exists (
       select 1 from public.tenant_members tm
       where tm.tenant_id=p_tenant_id and tm.user_id=auth.uid()
     ) then
    raise exception 'not_authorized';
  end if;

  if p_token_hash is null or length(p_token_hash)<32 or length(p_token_hash)>128 then
    raise exception 'invalid_confirmation_token';
  end if;

  if p_expires_at <= now() or p_expires_at > now() + interval '15 minutes' then
    raise exception 'invalid_confirmation_expiry';
  end if;

  if p_customer_id is null
     or not exists (
       select 1 from public.customers c
       where c.tenant_id=p_tenant_id and c.id=p_customer_id
     ) then
    raise exception 'customer_not_found';
  end if;

  if p_conversation_id is not null
     and not exists (
       select 1 from public.conversations c
       where c.tenant_id=p_tenant_id and c.id=p_conversation_id
     ) then
    raise exception 'conversation_not_found';
  end if;

  if p_agent_id is not null
     and not exists (
       select 1 from public.agents a
       where a.tenant_id=p_tenant_id and a.id=p_agent_id
     ) then
    raise exception 'agent_not_found';
  end if;

  insert into public.ai_action_confirmations(
    tenant_id,agent_id,conversation_id,customer_id,action_type,payload,
    token_hash,expires_at
  ) values (
    p_tenant_id,p_agent_id,p_conversation_id,p_customer_id,'create_order',
    p_payload,p_token_hash,p_expires_at
  )
  returning id into confirmation_id;

  return jsonb_build_object(
    'confirmation_id',confirmation_id,
    'action_type','create_order',
    'expires_at',p_expires_at
  );
end
$function$
REVOKE ALL ON FUNCTION public.create_order_confirmation(p_tenant_id uuid, p_agent_id uuid, p_conversation_id uuid, p_customer_id uuid, p_payload jsonb, p_token_hash text, p_expires_at timestamp with time zone) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.create_order_confirmation(p_tenant_id uuid, p_agent_id uuid, p_conversation_id uuid, p_customer_id uuid, p_payload jsonb, p_token_hash text, p_expires_at timestamp with time zone) TO "authenticated";
GRANT EXECUTE ON FUNCTION public.create_order_confirmation(p_tenant_id uuid, p_agent_id uuid, p_conversation_id uuid, p_customer_id uuid, p_payload jsonb, p_token_hash text, p_expires_at timestamp with time zone) TO "service_role";
CREATE OR REPLACE FUNCTION public.enforce_resource_limit()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_metric text;
  v_limit bigint;
  v_count bigint;
  v_status text;
begin
  v_metric := case TG_TABLE_NAME
    when 'agents' then 'agents'
    when 'tenant_members' then 'team_members'
    when 'products' then 'products'
    when 'integrations' then 'channels'
    when 'conversations' then 'conversations'
    when 'orders' then 'orders'
    when 'followups' then 'followups'
    else null
  end;

  if v_metric is null then return NEW; end if;

  if TG_TABLE_NAME = 'integrations' then
    if coalesce(NEW.status, '') not in ('connected', 'connecting', 'pending') then
      return NEW;
    end if;
  end if;

  select sub.status, (pl.limits ->> v_metric)::bigint
    into v_status, v_limit
  from public.subscriptions sub
  join public.plans pl on pl.id = sub.plan_id
  where sub.tenant_id = NEW.tenant_id
  order by sub.created_at desc
  limit 1;

  if v_limit is null then
    select (pl.limits ->> v_metric)::bigint into v_limit
    from public.plans pl
    where pl.code = 'trial' and pl.active = true
    limit 1;
    v_status := 'trial';
  end if;

  if coalesce(v_status, 'trial') in ('expired', 'canceled', 'past_due', 'suspended') then
    raise exception 'plan_inactive';
  end if;
  if v_limit is null or v_limit < 0 then
    raise exception 'usage_limit_not_configured';
  end if;

  perform pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended(NEW.tenant_id::text || ':' || v_metric, 0)
  );

  if TG_TABLE_NAME = 'integrations' then
    if TG_OP = 'UPDATE' then
      select count(*) into v_count
      from public.integrations i
      where i.tenant_id = NEW.tenant_id
        and i.id <> NEW.id
        and i.status in ('connected', 'connecting', 'pending');
    else
      select count(*) into v_count
      from public.integrations i
      where i.tenant_id = NEW.tenant_id
        and i.status in ('connected', 'connecting', 'pending');
    end if;
  else
    execute pg_catalog.format(
      'select count(*) from public.%I where tenant_id = $1',
      TG_TABLE_NAME
    ) into v_count using NEW.tenant_id;
  end if;

  if v_count >= v_limit then
    raise exception 'resource_limit_exceeded';
  end if;

  return NEW;
end
$function$
REVOKE ALL ON FUNCTION public.enforce_resource_limit() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.enforce_resource_limit() TO "service_role";
CREATE OR REPLACE FUNCTION public.execute_confirmed_order_atomic(p_tenant_id uuid, p_token_hash text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare c public.ai_action_confirmations%rowtype; v_order uuid; v_key text; v_hash text;
begin
 if auth.uid() is null or not exists(select 1 from public.tenant_members where tenant_id=p_tenant_id and user_id=auth.uid() and role in ('owner','admin','manager','sales')) then raise exception 'not_authorized'; end if;
 if p_token_hash is null or length(p_token_hash)<>64 then raise exception 'invalid_confirmation_token'; end if;
 select * into c from public.ai_action_confirmations where tenant_id=p_tenant_id and token_hash=p_token_hash for update;
 if not found then raise exception 'confirmation_not_found'; end if;
 if c.action_type<>'create_order' then raise exception 'unsupported_confirmation_action'; end if;
 if c.consumed_at is not null then raise exception 'confirmation_already_used'; end if;
 if c.confirmed_at is null then raise exception 'confirmation_required'; end if;
 if c.expires_at<=now() then raise exception 'confirmation_expired'; end if;
 v_hash:=encode(digest(c.payload::text,'sha256'),'hex');
 if v_hash<>c.payload_hash then raise exception 'confirmation_integrity_failure'; end if;
 v_key:='ai-confirmation:'||c.id::text;
 v_order:=public.create_order_atomic(p_tenant_id,c.customer_id,coalesce(c.payload->>'source_channel','dashboard'),coalesce(c.payload->>'currency','PKR'),coalesce(c.payload->'items','[]'::jsonb),v_key);
 update public.ai_action_confirmations set consumed_at=now(),confirmed_by=auth.uid() where id=c.id;
 insert into public.order_action_receipts(tenant_id,order_id,action_key,action_type,result) values(p_tenant_id,v_order,v_key,'create_order',jsonb_build_object('confirmation_id',c.id,'confirmed_by',auth.uid())) on conflict do nothing;
 insert into public.audit_logs(tenant_id,actor_id,action,resource_type,resource_id,old_data,new_data,reason) values(p_tenant_id,auth.uid(),'ai.confirmed_order_created','order',v_order,jsonb_build_object('confirmation_id',c.id,'payload_hash',c.payload_hash),jsonb_build_object('order_id',v_order),'Explicit server-issued action confirmation');
 return jsonb_build_object('confirmation_id',c.id,'order_id',v_order,'action_type','create_order','consumed_at',now());
end
$function$
REVOKE ALL ON FUNCTION public.execute_confirmed_order_atomic(p_tenant_id uuid, p_token_hash text) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.execute_confirmed_order_atomic(p_tenant_id uuid, p_token_hash text) TO "authenticated";
GRANT EXECUTE ON FUNCTION public.execute_confirmed_order_atomic(p_tenant_id uuid, p_token_hash text) TO "service_role";
CREATE OR REPLACE FUNCTION public.handle_new_tenant_entitlement()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  INSERT INTO public.entitlements (tenant_id, plan, status)
  VALUES (NEW.id, 'trial', 'active')
  ON CONFLICT (tenant_id) DO NOTHING;
  RETURN NEW;
END;
$function$
REVOKE ALL ON FUNCTION public.handle_new_tenant_entitlement() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.handle_new_tenant_entitlement() TO "service_role";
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
$function$
REVOKE ALL ON FUNCTION public.handle_new_user() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.handle_new_user() TO "service_role";
CREATE OR REPLACE FUNCTION public.schedule_followup_atomic(p_tenant_id uuid, p_customer_id uuid, p_conversation_id uuid, p_channel text, p_message text, p_scheduled_for timestamp with time zone)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare v_followup uuid; v_allowed boolean; v_quantity bigint;
begin
 if auth.uid() is null or not exists(select 1 from public.tenant_members where tenant_id=p_tenant_id and user_id=auth.uid() and role in ('owner','admin','manager','sales')) then raise exception 'not_authorized'; end if;
 if not exists(select 1 from public.subscriptions sub join public.plans pl on pl.id=sub.plan_id where sub.tenant_id=p_tenant_id and sub.status in ('active','trial') and sub.starts_at<=now() and (sub.ends_at is null or sub.ends_at>now())) then raise exception 'plan_inactive'; end if;
 if not exists(select 1 from public.customers where tenant_id=p_tenant_id and id=p_customer_id) then raise exception 'customer_not_found'; end if;
 if p_conversation_id is not null and not exists(select 1 from public.conversations where tenant_id=p_tenant_id and id=p_conversation_id and (p_customer_id is null or customer_id=p_customer_id)) then raise exception 'conversation_not_found'; end if;
 if p_channel not in ('whatsapp','website','instagram','facebook','email') then raise exception 'invalid_channel'; end if;
 if p_message is null or length(trim(p_message))=0 or length(p_message)>4000 then raise exception 'message_required'; end if;
 if p_scheduled_for is null or p_scheduled_for<=now() then raise exception 'invalid_schedule'; end if;
 select allowed,quantity into v_allowed,v_quantity from public.consume_usage(p_tenant_id,'followups',1,0);
 if not v_allowed then raise exception 'usage_limit_exceeded'; end if;
 insert into public.followups(tenant_id,customer_id,conversation_id,channel,message,scheduled_for,status,attempts,last_error) values(p_tenant_id,p_customer_id,p_conversation_id,p_channel,trim(p_message),p_scheduled_for,'scheduled',0,null) returning id into v_followup;
 return jsonb_build_object('followup_id',v_followup,'quantity',v_quantity);
end
$function$
REVOKE ALL ON FUNCTION public.schedule_followup_atomic(p_tenant_id uuid, p_customer_id uuid, p_conversation_id uuid, p_channel text, p_message text, p_scheduled_for timestamp with time zone) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.schedule_followup_atomic(p_tenant_id uuid, p_customer_id uuid, p_conversation_id uuid, p_channel text, p_message text, p_scheduled_for timestamp with time zone) TO PUBLIC;
GRANT EXECUTE ON FUNCTION public.schedule_followup_atomic(p_tenant_id uuid, p_customer_id uuid, p_conversation_id uuid, p_channel text, p_message text, p_scheduled_for timestamp with time zone) TO "anon";
GRANT EXECUTE ON FUNCTION public.schedule_followup_atomic(p_tenant_id uuid, p_customer_id uuid, p_conversation_id uuid, p_channel text, p_message text, p_scheduled_for timestamp with time zone) TO "authenticated";
GRANT EXECUTE ON FUNCTION public.schedule_followup_atomic(p_tenant_id uuid, p_customer_id uuid, p_conversation_id uuid, p_channel text, p_message text, p_scheduled_for timestamp with time zone) TO "service_role";
CREATE OR REPLACE FUNCTION public.set_order_payment_atomic(p_tenant_id uuid, p_order_id uuid, p_payment_status text, p_idempotency_key text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare r public.orders%rowtype; existing jsonb; allowed boolean:=false;
begin
 if auth.uid() is null or not exists(select 1 from public.tenant_members tm where tm.tenant_id=p_tenant_id and tm.user_id=auth.uid()) then raise exception 'not_authorized'; end if;
 if length(coalesce(p_idempotency_key,''))<8 or length(p_idempotency_key)>200 then raise exception 'invalid_idempotency_key'; end if;
 if p_payment_status not in ('unpaid','pending','paid','failed','refunded') then raise exception 'invalid_payment_status'; end if;
 select result into existing from public.order_action_receipts where tenant_id=p_tenant_id and order_id=p_order_id and action_type='payment' and action_key=p_idempotency_key;
 if existing is not null then return existing; end if;
 select * into r from public.orders where tenant_id=p_tenant_id and id=p_order_id for update;
 if not found then raise exception 'order_not_found'; end if;
 allowed := case
 when r.payment_status='unpaid' and p_payment_status in ('pending','paid','failed') then true
 when r.payment_status='pending' and p_payment_status in ('paid','failed','unpaid') then true
 when r.payment_status='paid' and p_payment_status='refunded' then true
 when r.payment_status='failed' and p_payment_status in ('pending','unpaid') then true
 when r.payment_status='refunded' and p_payment_status='refunded' then true
 else false end;
 if not allowed then raise exception 'invalid_payment_transition'; end if;
 update public.orders set payment_status=p_payment_status,updated_at=now() where id=r.id and tenant_id=p_tenant_id;
 insert into public.audit_logs(tenant_id,actor_id,action,resource_type,resource_id,old_data,new_data,reason)
 values(p_tenant_id,auth.uid(),'order_payment_changed','order',r.id,
   jsonb_build_object('payment_status',r.payment_status),jsonb_build_object('payment_status',p_payment_status),'Payment state changed; no payment success fabricated');
 existing:=jsonb_build_object('order_id',r.id,'payment_status',p_payment_status);
 insert into public.order_action_receipts(tenant_id,order_id,action_key,action_type,result)
 values(p_tenant_id,r.id,p_idempotency_key,'payment',existing);
 return existing;
exception when unique_violation then
 select result into existing from public.order_action_receipts where tenant_id=p_tenant_id and order_id=p_order_id and action_type='payment' and action_key=p_idempotency_key;
 if existing is not null then return existing; end if; raise;
end $function$
REVOKE ALL ON FUNCTION public.set_order_payment_atomic(p_tenant_id uuid, p_order_id uuid, p_payment_status text, p_idempotency_key text) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.set_order_payment_atomic(p_tenant_id uuid, p_order_id uuid, p_payment_status text, p_idempotency_key text) TO "authenticated";
GRANT EXECUTE ON FUNCTION public.set_order_payment_atomic(p_tenant_id uuid, p_order_id uuid, p_payment_status text, p_idempotency_key text) TO "service_role";
CREATE OR REPLACE FUNCTION public.touch_conversation_from_message()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$ begin update public.conversations set last_message_at=new.created_at where id=new.conversation_id and tenant_id=new.tenant_id; return new; end; $function$
REVOKE ALL ON FUNCTION public.touch_conversation_from_message() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.touch_conversation_from_message() TO "service_role";
CREATE OR REPLACE FUNCTION public.transition_order_atomic(p_tenant_id uuid, p_order_id uuid, p_new_status text, p_idempotency_key text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO 'public', 'pg_temp'
AS $function$ declare r public.orders%rowtype; existing jsonb; allowed boolean:=false; begin if auth.uid() is null or not exists(select 1 from public.tenant_members tm where tm.tenant_id=p_tenant_id and tm.user_id=auth.uid()) then raise exception 'not_authorized'; end if; if length(coalesce(p_idempotency_key,''))<8 or length(p_idempotency_key)>200 then raise exception 'invalid_idempotency_key'; end if; if p_new_status not in ('draft','pending','confirmed','paid','fulfilled','canceled','failed') then raise exception 'invalid_status'; end if; select result into existing from public.order_action_receipts where tenant_id=p_tenant_id and order_id=p_order_id and action_type='status' and action_key=p_idempotency_key; if existing is not null then return existing; end if; select * into r from public.orders where tenant_id=p_tenant_id and id=p_order_id for update; if not found then raise exception 'order_not_found'; end if; if p_new_status='paid' and r.payment_status<>'paid' then raise exception 'payment_not_verified'; end if; if r.status='paid' and p_new_status='fulfilled' and r.payment_status<>'paid' then raise exception 'payment_not_verified'; end if; allowed:=case when r.status='draft' and p_new_status in ('pending','canceled','failed') then true when r.status='pending' and p_new_status in ('confirmed','canceled','failed') then true when r.status='confirmed' and p_new_status in ('paid','canceled','failed') then true when r.status='paid' and p_new_status in ('fulfilled','canceled','failed') then true when r.status='fulfilled' and p_new_status='fulfilled' then true when r.status='canceled' and p_new_status='canceled' then true when r.status='failed' and p_new_status='failed' then true else false end; if not allowed then raise exception 'invalid_status_transition'; end if; update public.orders set status=p_new_status,updated_at=now() where id=r.id and tenant_id=p_tenant_id; insert into public.audit_logs(tenant_id,actor_id,action,resource_type,resource_id,old_data,new_data,reason) values(p_tenant_id,auth.uid(),'order_status_changed','order',r.id,jsonb_build_object('status',r.status),jsonb_build_object('status',p_new_status),'Verified order lifecycle transition'); existing:=jsonb_build_object('order_id',r.id,'status',p_new_status); insert into public.order_action_receipts(tenant_id,order_id,action_key,action_type,result) values(p_tenant_id,r.id,p_idempotency_key,'status',existing); return existing; exception when unique_violation then select result into existing from public.order_action_receipts where tenant_id=p_tenant_id and order_id=p_order_id and action_type='status' and action_key=p_idempotency_key; if existing is not null then return existing; end if; raise; end $function$
REVOKE ALL ON FUNCTION public.transition_order_atomic(p_tenant_id uuid, p_order_id uuid, p_new_status text, p_idempotency_key text) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.transition_order_atomic(p_tenant_id uuid, p_order_id uuid, p_new_status text, p_idempotency_key text) TO "authenticated";
GRANT EXECUTE ON FUNCTION public.transition_order_atomic(p_tenant_id uuid, p_order_id uuid, p_new_status text, p_idempotency_key text) TO "service_role";
CREATE OR REPLACE FUNCTION public.validate_conversation_assignment()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$ begin if new.assigned_to is not null and not exists (select 1 from public.tenant_members tm where tm.tenant_id=new.tenant_id and tm.user_id=new.assigned_to) then raise exception 'invalid_assignee'; end if; return new; end; $function$
REVOKE ALL ON FUNCTION public.validate_conversation_assignment() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.validate_conversation_assignment() TO "service_role";

-- Application triggers attached to restored public tables.
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname='agents_resource_limit' AND tgrelid='public.agents'::regclass AND NOT tgisinternal) THEN CREATE TRIGGER agents_resource_limit BEFORE INSERT ON agents FOR EACH ROW EXECUTE FUNCTION enforce_resource_limit(); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname='conversations_assignment_guard' AND tgrelid='public.conversations'::regclass AND NOT tgisinternal) THEN CREATE TRIGGER conversations_assignment_guard BEFORE INSERT OR UPDATE OF assigned_to ON conversations FOR EACH ROW EXECUTE FUNCTION validate_conversation_assignment(); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname='conversations_resource_limit' AND tgrelid='public.conversations'::regclass AND NOT tgisinternal) THEN CREATE TRIGGER conversations_resource_limit BEFORE INSERT ON conversations FOR EACH ROW EXECUTE FUNCTION enforce_resource_limit(); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname='followups_resource_limit' AND tgrelid='public.followups'::regclass AND NOT tgisinternal) THEN CREATE TRIGGER followups_resource_limit BEFORE INSERT ON followups FOR EACH ROW EXECUTE FUNCTION enforce_resource_limit(); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname='integrations_resource_limit' AND tgrelid='public.integrations'::regclass AND NOT tgisinternal) THEN CREATE TRIGGER integrations_resource_limit BEFORE INSERT ON integrations FOR EACH ROW EXECUTE FUNCTION enforce_resource_limit(); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname='integrations_resource_limit_update' AND tgrelid='public.integrations'::regclass AND NOT tgisinternal) THEN CREATE TRIGGER integrations_resource_limit_update BEFORE UPDATE OF status, tenant_id ON integrations FOR EACH ROW EXECUTE FUNCTION enforce_resource_limit(); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname='knowledge_document_audit_after_write' AND tgrelid='public.knowledge_documents'::regclass AND NOT tgisinternal) THEN CREATE TRIGGER knowledge_document_audit_after_write AFTER INSERT OR UPDATE ON knowledge_documents FOR EACH ROW EXECUTE FUNCTION private.audit_knowledge_document_change(); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname='knowledge_document_tenant_immutable' AND tgrelid='public.knowledge_documents'::regclass AND NOT tgisinternal) THEN CREATE TRIGGER knowledge_document_tenant_immutable BEFORE UPDATE OF tenant_id ON knowledge_documents FOR EACH ROW EXECUTE FUNCTION private.prevent_knowledge_tenant_reassignment(); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname='messages_touch_conversation' AND tgrelid='public.messages'::regclass AND NOT tgisinternal) THEN CREATE TRIGGER messages_touch_conversation AFTER INSERT ON messages FOR EACH ROW EXECUTE FUNCTION touch_conversation_from_message(); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname='orders_resource_limit' AND tgrelid='public.orders'::regclass AND NOT tgisinternal) THEN CREATE TRIGGER orders_resource_limit BEFORE INSERT ON orders FOR EACH ROW EXECUTE FUNCTION enforce_resource_limit(); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname='products_resource_limit' AND tgrelid='public.products'::regclass AND NOT tgisinternal) THEN CREATE TRIGGER products_resource_limit BEFORE INSERT ON products FOR EACH ROW EXECUTE FUNCTION enforce_resource_limit(); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname='tenant_members_resource_limit' AND tgrelid='public.tenant_members'::regclass AND NOT tgisinternal) THEN CREATE TRIGGER tenant_members_resource_limit BEFORE INSERT ON tenant_members FOR EACH ROW EXECUTE FUNCTION enforce_resource_limit(); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname='on_tenant_created_entitlement' AND tgrelid='public.tenants'::regclass AND NOT tgisinternal) THEN CREATE TRIGGER on_tenant_created_entitlement AFTER INSERT ON tenants FOR EACH ROW EXECUTE FUNCTION handle_new_tenant_entitlement(); END IF; END $baseline$;

-- Supabase auth.users trigger (auth schema is platform-managed but the trigger is application-owned).
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname='on_auth_user_created' AND tgrelid='auth.users'::regclass AND NOT tgisinternal) THEN CREATE TRIGGER on_auth_user_created AFTER INSERT ON auth.users FOR EACH ROW EXECUTE FUNCTION public.handle_new_user(); END IF; END $baseline$;

-- Sequence ACL and ownership captured from production.
GRANT ALL PRIVILEGES ON SEQUENCE public.audit_logs_id_seq TO anon, authenticated, service_role;
ALTER SEQUENCE public.audit_logs_id_seq OWNED BY public.audit_logs.id;

-- FORCE ROW LEVEL SECURITY is intentionally not enabled; see docs/SCHEMA-EVIDENCE.json security_review.
