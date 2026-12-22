-- PRODUCTION FUNCTION/TRIGGER RECONCILIATION (REPRODUCIBILITY ONLY)
-- Restores all 20 public/private function definitions and two production triggers missing from tracked migrations
-- or whose tracked definitions may not match the live production catalog.
-- Apply only after the 23-table baseline AND tracked migrations that create entitlements/order_action_receipts/ai_action_confirmations.
-- DO NOT APPLY TO PRODUCTION.

-- Remove known obsolete tracked-migration artifacts and the superseded five-argument order RPC.
DROP POLICY IF EXISTS usage_member_insert ON public.usage_counters;
DROP POLICY IF EXISTS usage_member_update ON public.usage_counters;
DROP FUNCTION IF EXISTS public.create_order_atomic(uuid, uuid, text, text, jsonb);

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
$function$;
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
$function$;
REVOKE ALL ON FUNCTION public.bootstrap_tenant(text, text, text) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.bootstrap_tenant(text, text, text) TO "service_role";
GRANT EXECUTE ON FUNCTION public.bootstrap_tenant(text, text, text) TO "authenticated";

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
$function$;
REVOKE ALL ON FUNCTION public.confirm_ai_action(uuid, text) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.confirm_ai_action(uuid, text) TO "authenticated";
GRANT EXECUTE ON FUNCTION public.confirm_ai_action(uuid, text) TO "service_role";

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
$function$;
REVOKE ALL ON FUNCTION public.consume_usage(uuid, text, bigint, bigint) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.consume_usage(uuid, text, bigint, bigint) TO "authenticated";
GRANT EXECUTE ON FUNCTION public.consume_usage(uuid, text, bigint, bigint) TO "service_role";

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
$function$;
REVOKE ALL ON FUNCTION public.create_order_atomic(uuid, uuid, text, text, jsonb, text) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.create_order_atomic(uuid, uuid, text, text, jsonb, text) TO PUBLIC;
GRANT EXECUTE ON FUNCTION public.create_order_atomic(uuid, uuid, text, text, jsonb, text) TO "anon";
GRANT EXECUTE ON FUNCTION public.create_order_atomic(uuid, uuid, text, text, jsonb, text) TO "authenticated";
GRANT EXECUTE ON FUNCTION public.create_order_atomic(uuid, uuid, text, text, jsonb, text) TO "service_role";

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
$function$;
REVOKE ALL ON FUNCTION public.create_order_confirmation(uuid, uuid, uuid, uuid, jsonb, text, timestamp with time zone) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.create_order_confirmation(uuid, uuid, uuid, uuid, jsonb, text, timestamp with time zone) TO "authenticated";
GRANT EXECUTE ON FUNCTION public.create_order_confirmation(uuid, uuid, uuid, uuid, jsonb, text, timestamp with time zone) TO "service_role";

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
$function$;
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
$function$;
REVOKE ALL ON FUNCTION public.execute_confirmed_order_atomic(uuid, text) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.execute_confirmed_order_atomic(uuid, text) TO "authenticated";
GRANT EXECUTE ON FUNCTION public.execute_confirmed_order_atomic(uuid, text) TO "service_role";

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
$function$;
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
$function$;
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
$function$;
REVOKE ALL ON FUNCTION public.schedule_followup_atomic(uuid, uuid, uuid, text, text, timestamp with time zone) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.schedule_followup_atomic(uuid, uuid, uuid, text, text, timestamp with time zone) TO PUBLIC;
GRANT EXECUTE ON FUNCTION public.schedule_followup_atomic(uuid, uuid, uuid, text, text, timestamp with time zone) TO "anon";
GRANT EXECUTE ON FUNCTION public.schedule_followup_atomic(uuid, uuid, uuid, text, text, timestamp with time zone) TO "authenticated";
GRANT EXECUTE ON FUNCTION public.schedule_followup_atomic(uuid, uuid, uuid, text, text, timestamp with time zone) TO "service_role";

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
end $function$;
REVOKE ALL ON FUNCTION public.set_order_payment_atomic(uuid, uuid, text, text) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.set_order_payment_atomic(uuid, uuid, text, text) TO "authenticated";
GRANT EXECUTE ON FUNCTION public.set_order_payment_atomic(uuid, uuid, text, text) TO "service_role";

CREATE OR REPLACE FUNCTION public.touch_conversation_from_message()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$ begin update public.conversations set last_message_at=new.created_at where id=new.conversation_id and tenant_id=new.tenant_id; return new; end; $function$;
REVOKE ALL ON FUNCTION public.touch_conversation_from_message() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.touch_conversation_from_message() TO "service_role";

CREATE OR REPLACE FUNCTION public.transition_order_atomic(p_tenant_id uuid, p_order_id uuid, p_new_status text, p_idempotency_key text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO 'public', 'pg_temp'
AS $function$ declare r public.orders%rowtype; existing jsonb; allowed boolean:=false; begin if auth.uid() is null or not exists(select 1 from public.tenant_members tm where tm.tenant_id=p_tenant_id and tm.user_id=auth.uid()) then raise exception 'not_authorized'; end if; if length(coalesce(p_idempotency_key,''))<8 or length(p_idempotency_key)>200 then raise exception 'invalid_idempotency_key'; end if; if p_new_status not in ('draft','pending','confirmed','paid','fulfilled','canceled','failed') then raise exception 'invalid_status'; end if; select result into existing from public.order_action_receipts where tenant_id=p_tenant_id and order_id=p_order_id and action_type='status' and action_key=p_idempotency_key; if existing is not null then return existing; end if; select * into r from public.orders where tenant_id=p_tenant_id and id=p_order_id for update; if not found then raise exception 'order_not_found'; end if; if p_new_status='paid' and r.payment_status<>'paid' then raise exception 'payment_not_verified'; end if; if r.status='paid' and p_new_status='fulfilled' and r.payment_status<>'paid' then raise exception 'payment_not_verified'; end if; allowed:=case when r.status='draft' and p_new_status in ('pending','canceled','failed') then true when r.status='pending' and p_new_status in ('confirmed','canceled','failed') then true when r.status='confirmed' and p_new_status in ('paid','canceled','failed') then true when r.status='paid' and p_new_status in ('fulfilled','canceled','failed') then true when r.status='fulfilled' and p_new_status='fulfilled' then true when r.status='canceled' and p_new_status='canceled' then true when r.status='failed' and p_new_status='failed' then true else false end; if not allowed then raise exception 'invalid_status_transition'; end if; update public.orders set status=p_new_status,updated_at=now() where id=r.id and tenant_id=p_tenant_id; insert into public.audit_logs(tenant_id,actor_id,action,resource_type,resource_id,old_data,new_data,reason) values(p_tenant_id,auth.uid(),'order_status_changed','order',r.id,jsonb_build_object('status',r.status),jsonb_build_object('status',p_new_status),'Verified order lifecycle transition'); existing:=jsonb_build_object('order_id',r.id,'status',p_new_status); insert into public.order_action_receipts(tenant_id,order_id,action_key,action_type,result) values(p_tenant_id,r.id,p_idempotency_key,'status',existing); return existing; exception when unique_violation then select result into existing from public.order_action_receipts where tenant_id=p_tenant_id and order_id=p_order_id and action_type='status' and action_key=p_idempotency_key; if existing is not null then return existing; end if; raise; end $function$;
REVOKE ALL ON FUNCTION public.transition_order_atomic(uuid, uuid, text, text) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.transition_order_atomic(uuid, uuid, text, text) TO "authenticated";
GRANT EXECUTE ON FUNCTION public.transition_order_atomic(uuid, uuid, text, text) TO "service_role";

CREATE OR REPLACE FUNCTION public.validate_conversation_assignment()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$ begin if new.assigned_to is not null and not exists (select 1 from public.tenant_members tm where tm.tenant_id=new.tenant_id and tm.user_id=new.assigned_to) then raise exception 'invalid_assignee'; end if; return new; end; $function$;
REVOKE ALL ON FUNCTION public.validate_conversation_assignment() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.validate_conversation_assignment() TO "service_role";

DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname='integrations_resource_limit_update' AND tgrelid='public.integrations'::regclass AND NOT tgisinternal) THEN CREATE TRIGGER integrations_resource_limit_update BEFORE UPDATE OF status, tenant_id ON public.integrations FOR EACH ROW EXECUTE FUNCTION public.enforce_resource_limit(); END IF; END $baseline$;
DO $baseline$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname='ai_action_confirmations_immutable' AND tgrelid='public.ai_action_confirmations'::regclass AND NOT tgisinternal) THEN CREATE TRIGGER ai_action_confirmations_immutable BEFORE UPDATE ON public.ai_action_confirmations FOR EACH ROW EXECUTE FUNCTION public.ai_action_confirmations_immutable_guard(); END IF; END $baseline$;
