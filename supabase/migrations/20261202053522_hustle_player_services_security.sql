-- Hustle City player-facing security and server-authoritative game operations.
create unique index if not exists wallet_accounts_player_currency_uq on public.wallet_accounts(player_id,currency_code) where player_id is not null;
create unique index if not exists npc_memory_records_npc_key_uq on public.npc_memory_records(npc_id,memory_key) where memory_key is not null;

create table public.card_pack_contents(id uuid primary key default gen_random_uuid(),card_pack_id uuid not null references public.card_packs(id) on delete cascade,card_id uuid not null references public.collectible_cards(id) on delete restrict,weight integer not null default 1 check(weight>0),is_enabled boolean not null default true,unique(card_pack_id,card_id));
create table public.card_pack_purchase_rules(card_pack_id uuid primary key references public.card_packs(id) on delete cascade,is_enabled boolean not null default false,is_free boolean not null default false,currency_code text check(currency_code in ('HUSTLE_MONEY','POKER_CHIPS','WINGS','DIAMONDS')),cost_amount bigint check(cost_amount is null or cost_amount>0),updated_at timestamptz not null default now(),check((is_free and cost_amount is null and currency_code is null) or (not is_free and cost_amount is not null and currency_code is not null) or (not is_free and cost_amount is null and currency_code is null)));
create table public.card_pack_openings(id uuid primary key default gen_random_uuid(),player_id uuid not null references public.profiles(id) on delete cascade,card_pack_id uuid not null references public.card_packs(id) on delete restrict,idempotency_key text not null unique,granted_cards jsonb not null,wallet_transaction_id uuid references public.wallet_transactions(id),opened_at timestamptz not null default now());
create table public.collection_claim_rules(id uuid primary key default gen_random_uuid(),rule_key text not null unique,collection_name text not null,required_card_count integer not null default 5 check(required_card_count>0),asset_type text not null check(asset_type in ('unlock','property','business','vehicle')),asset_id uuid,ownership_share numeric(5,2) check(ownership_share is null or ownership_share between 0.01 and 100),consumption_policy text not null check(consumption_policy in ('retain','consume','lock')),is_enabled boolean not null default false,grant_payload jsonb not null default '{}'::jsonb,check((asset_type in ('property','business','vehicle') and asset_id is not null) or (asset_type='unlock' and asset_id is null)),check((asset_type in ('property','business') and ownership_share is not null) or (asset_type in ('vehicle','unlock') and ownership_share is null)));
create table public.player_card_locks(id uuid primary key default gen_random_uuid(),player_id uuid not null references public.profiles(id) on delete cascade,card_id uuid not null references public.collectible_cards(id),claim_rule_id uuid not null references public.collection_claim_rules(id) on delete cascade,locked_at timestamptz not null default now(),unique(player_id,card_id,claim_rule_id));
create table public.player_asset_unlocks(id uuid primary key default gen_random_uuid(),player_id uuid not null references public.profiles(id) on delete cascade,claim_rule_id uuid not null references public.collection_claim_rules(id),asset_key text not null,unlock_payload jsonb not null default '{}'::jsonb,unlocked_at timestamptz not null default now(),unique(player_id,claim_rule_id));
create table public.mission_definitions(mission_key text primary key,title text not null,city_id uuid references public.cities(id),district_id uuid references public.districts(id),is_available boolean not null default false,definition_payload jsonb not null default '{}'::jsonb);
create table public.mission_card_options(id uuid primary key default gen_random_uuid(),mission_key text not null references public.mission_definitions(mission_key) on delete cascade,card_number smallint not null check(card_number between 1 and 6),option_key text not null,result_band text not null check(result_band in ('wrong','middle','right')),points smallint not null check(points in (0,50,100)),option_payload jsonb not null default '{}'::jsonb,is_enabled boolean not null default true,unique(mission_key,card_number,option_key),check((result_band='wrong' and points=0) or (result_band='middle' and points=50) or (result_band='right' and points=100)));
create table public.mission_choice_actions(id uuid primary key default gen_random_uuid(),mission_instance_id uuid not null references public.mission_instances(id) on delete cascade,card_number smallint not null check(card_number between 1 and 6),choice_sequence smallint not null check(choice_sequence in (1,2)),option_key text not null,result_band text not null,points smallint not null,idempotency_key text not null unique,resolved_at timestamptz not null default now(),unique(mission_instance_id,card_number,choice_sequence));

create or replace function public.hustle_handle_new_auth_user() returns trigger language plpgsql security definer set search_path='' as $$
begin
 insert into public.profiles(id,display_name) values(new.id,coalesce(nullif(new.raw_user_meta_data->>'display_name',''),nullif(new.raw_user_meta_data->>'full_name',''))) on conflict(id) do nothing;
 insert into public.wallet_accounts(player_id,currency_code) values(new.id,'HUSTLE_MONEY'),(new.id,'POKER_CHIPS'),(new.id,'WINGS'),(new.id,'DIAMONDS') on conflict do nothing;
 return new;
end $$;
drop trigger if exists hustle_on_auth_user_created on auth.users;
create trigger hustle_on_auth_user_created after insert on auth.users for each row execute function public.hustle_handle_new_auth_user();

create or replace function public.hustle_wallet_apply_delta(p_player_id uuid,p_currency_code text,p_amount_delta bigint,p_transaction_type text,p_idempotency_key text,p_source_reference text default null,p_metadata jsonb default '{}'::jsonb) returns jsonb language plpgsql security invoker set search_path='' as $$
declare w uuid; tx uuid; owner_id uuid; bal bigint;
begin
 if p_player_id is null or p_amount_delta=0 or length(coalesce(p_idempotency_key,''))<8 then raise exception 'invalid_wallet_request' using errcode='22023'; end if;
 if p_currency_code not in ('HUSTLE_MONEY','POKER_CHIPS','WINGS','DIAMONDS') then raise exception 'invalid_currency' using errcode='22023'; end if;
 select id into w from public.wallet_accounts where player_id=p_player_id and currency_code=p_currency_code for update;
 if w is null then insert into public.wallet_accounts(player_id,currency_code) values(p_player_id,p_currency_code) on conflict(player_id,currency_code) where player_id is not null do update set currency_code=excluded.currency_code returning id into w; end if;
 select wt.id,(wt.metadata->>'player_id')::uuid into tx,owner_id from public.wallet_transactions wt where wt.idempotency_key=p_idempotency_key;
 if tx is not null then if owner_id is distinct from p_player_id then raise exception 'idempotency_key_conflict'; end if; select coalesce(sum(we.amount_delta),0)::bigint into bal from public.wallet_entries we where we.wallet_account_id=w; return jsonb_build_object('transaction_id',tx,'balance',bal,'replayed',true); end if;
 select coalesce(sum(we.amount_delta),0)::bigint into bal from public.wallet_entries we where we.wallet_account_id=w;
 if bal+p_amount_delta<0 then raise exception 'insufficient_funds' using errcode='P0001'; end if;
 insert into public.wallet_transactions(idempotency_key,transaction_type,transaction_status,source_reference,metadata) values(p_idempotency_key,p_transaction_type,'posted',p_source_reference,coalesce(p_metadata,'{}'::jsonb)||jsonb_build_object('player_id',p_player_id,'currency_code',p_currency_code,'amount_delta',p_amount_delta)) returning id into tx;
 insert into public.wallet_entries(transaction_id,wallet_account_id,amount_delta) values(tx,w,p_amount_delta);
 return jsonb_build_object('transaction_id',tx,'balance',bal+p_amount_delta,'replayed',false);
end $$;

create or replace function public.hustle_open_card_pack(p_player_id uuid,p_pack_id uuid,p_key text) returns jsonb language plpgsql security invoker set search_path='' as $$
declare o public.card_pack_openings%rowtype; r public.card_pack_purchase_rules%rowtype; c uuid; cards jsonb; tx jsonb;
begin
 if length(coalesce(p_key,''))<8 then raise exception 'invalid_idempotency_key'; end if;
 select * into o from public.card_pack_openings where idempotency_key=p_key;
 if found then if o.player_id<>p_player_id or o.card_pack_id<>p_pack_id then raise exception 'idempotency_key_conflict'; end if; return jsonb_build_object('opening_id',o.id,'cards',o.granted_cards,'replayed',true); end if;
 if not exists(select 1 from public.card_packs where id=p_pack_id and is_available) then raise exception 'pack_unavailable'; end if;
 select * into r from public.card_pack_purchase_rules where card_pack_id=p_pack_id and is_enabled;
 if not found then raise exception 'pack_purchase_not_configured'; end if;
 if not r.is_free then if r.currency_code is null or r.cost_amount is null then raise exception 'pack_cost_not_configured'; end if; tx:=public.hustle_wallet_apply_delta(p_player_id,r.currency_code,-r.cost_amount,'card_pack_purchase',p_key||':cost',p_pack_id::text,jsonb_build_object('card_pack_id',p_pack_id)); end if;
 select card_id into c from public.card_pack_contents where card_pack_id=p_pack_id and is_enabled order by -ln(greatest(random(),0.000001))/weight limit 1;
 if c is null then raise exception 'pack_has_no_configured_cards'; end if;
 cards:=jsonb_build_array(c);
 insert into public.player_cards(player_id,card_id,quantity) values(p_player_id,c,1) on conflict(player_id,card_id) do update set quantity=public.player_cards.quantity+1;
 insert into public.card_pack_openings(player_id,card_pack_id,idempotency_key,granted_cards,wallet_transaction_id) values(p_player_id,p_pack_id,p_key,cards,(tx->>'transaction_id')::uuid) returning * into o;
 return jsonb_build_object('opening_id',o.id,'cards',cards,'replayed',false);
end $$;

create or replace function public.hustle_claim_collection_asset(p_player_id uuid,p_rule_id uuid,p_key text) returns jsonb language plpgsql security invoker set search_path='' as $$
declare r public.collection_claim_rules%rowtype; u public.player_asset_unlocks%rowtype; n integer; c record;
begin
 if length(coalesce(p_key,''))<8 then raise exception 'invalid_idempotency_key'; end if;
 select * into r from public.collection_claim_rules where id=p_rule_id and is_enabled for update;
 if not found then raise exception 'collection_rule_unavailable'; end if;
 select * into u from public.player_asset_unlocks where player_id=p_player_id and claim_rule_id=p_rule_id;
 if found then return jsonb_build_object('unlock_id',u.id,'asset_key',u.asset_key,'replayed',true); end if;
 select count(*) into n from public.player_cards pc join public.collectible_cards cc on cc.id=pc.card_id where pc.player_id=p_player_id and cc.collection_name=r.collection_name and pc.quantity>(select count(*) from public.player_card_locks l where l.player_id=p_player_id and l.card_id=pc.card_id);
 if n<r.required_card_count then raise exception 'collection_incomplete'; end if;
 if r.consumption_policy in ('lock','consume') then
  for c in select pc.card_id from public.player_cards pc join public.collectible_cards cc on cc.id=pc.card_id where pc.player_id=p_player_id and cc.collection_name=r.collection_name and pc.quantity>(select count(*) from public.player_card_locks l where l.player_id=p_player_id and l.card_id=pc.card_id) order by cc.card_key limit r.required_card_count loop
   if r.consumption_policy='lock' then insert into public.player_card_locks(player_id,card_id,claim_rule_id) values(p_player_id,c.card_id,p_rule_id) on conflict do nothing;
   else update public.player_cards set quantity=quantity-1 where player_id=p_player_id and card_id=c.card_id; delete from public.player_cards where player_id=p_player_id and card_id=c.card_id and quantity<=0; end if;
  end loop;
 end if;
 if r.asset_type='property' then insert into public.property_ownership(property_id,player_id,ownership_share) values(r.asset_id,p_player_id,r.ownership_share);
 elsif r.asset_type='business' then insert into public.business_ownership(business_id,player_id,ownership_share) values(r.asset_id,p_player_id,r.ownership_share);
 elsif r.asset_type='vehicle' then insert into public.vehicle_ownership(vehicle_id,player_id) values(r.asset_id,p_player_id); end if;
 insert into public.player_asset_unlocks(player_id,claim_rule_id,asset_key,unlock_payload) values(p_player_id,p_rule_id,coalesce(r.grant_payload->>'asset_key',r.rule_key),r.grant_payload) returning * into u;
 return jsonb_build_object('unlock_id',u.id,'asset_key',u.asset_key,'replayed',false);
end $$;

create or replace function public.hustle_start_mission(p_player_id uuid,p_mission_key text,p_key text) returns jsonb language plpgsql security invoker set search_path='' as $$
declare v uuid; d public.mission_definitions%rowtype;
begin
 if length(coalesce(p_key,''))<8 then raise exception 'invalid_idempotency_key'; end if;
 select id into v from public.mission_instances where player_id=p_player_id and mission_state->>'start_key'=p_key;
 if v is not null then return jsonb_build_object('mission_instance_id',v,'replayed',true); end if;
 select * into d from public.mission_definitions where mission_key=p_mission_key and is_available;
 if not found then raise exception 'mission_not_configured'; end if;
 insert into public.mission_instances(player_id,city_id,district_id,mission_key,mission_status,current_card,mission_state,started_at) values(p_player_id,d.city_id,d.district_id,p_mission_key,'active',1,jsonb_build_object('start_key',p_key),now()) returning id into v;
 return jsonb_build_object('mission_instance_id',v,'replayed',false);
end $$;

create or replace function public.hustle_choose_mission_option(p_player_id uuid,p_instance uuid,p_card smallint,p_sequence smallint,p_option text,p_key text) returns jsonb language plpgsql security invoker set search_path='' as $$
declare m public.mission_instances%rowtype; o public.mission_card_options%rowtype; a public.mission_choice_actions%rowtype; n integer;
begin
 if length(coalesce(p_key,''))<8 then raise exception 'invalid_idempotency_key'; end if;
 select * into a from public.mission_choice_actions where idempotency_key=p_key;
 if found then select * into m from public.mission_instances where id=a.mission_instance_id; if m.player_id<>p_player_id or m.id<>p_instance then raise exception 'idempotency_key_conflict'; end if; return jsonb_build_object('points',a.points,'result_band',a.result_band,'replayed',true); end if;
 select * into m from public.mission_instances where id=p_instance and player_id=p_player_id for update;
 if not found or m.mission_status<>'active' or m.current_card<>p_card then raise exception 'mission_not_active_or_wrong_card'; end if;
 if (p_card=1 and p_sequence not in (1,2)) or (p_card>1 and p_sequence<>1) then raise exception 'invalid_choice_sequence'; end if;
 if p_card=1 and p_sequence=2 and not exists(select 1 from public.mission_choice_actions where mission_instance_id=p_instance and card_number=1 and choice_sequence=1) then raise exception 'first_choice_required'; end if;
 if p_card=1 and p_sequence=2 and exists(select 1 from public.mission_choice_actions where mission_instance_id=p_instance and card_number=1 and option_key=p_option) then raise exception 'duplicate_card_one_choice'; end if;
 select * into o from public.mission_card_options where mission_key=m.mission_key and card_number=p_card and option_key=p_option and is_enabled;
 if not found then raise exception 'mission_option_not_configured'; end if;
 insert into public.mission_choice_actions(mission_instance_id,card_number,choice_sequence,option_key,result_band,points,idempotency_key) values(p_instance,p_card,p_sequence,p_option,o.result_band,o.points,p_key) returning * into a;
 update public.mission_instances set score_total=score_total+o.points where id=p_instance;
 select count(*) into n from public.mission_choice_actions where mission_instance_id=p_instance and card_number=p_card;
 if (p_card=1 and n=2) or (p_card>1 and n=1) then
  if p_card>1 then insert into public.mission_card_results(mission_instance_id,card_number,choice_key,result_band,points,result_metadata) values(p_instance,p_card,p_option,o.result_band,o.points,jsonb_build_object('choice_sequence',p_sequence)); end if;
  if p_card=6 then update public.mission_instances set mission_status='completed',completed_at=now() where id=p_instance; else update public.mission_instances set current_card=p_card+1 where id=p_instance; end if;
 end if;
 select * into m from public.mission_instances where id=p_instance;
 return jsonb_build_object('points',o.points,'result_band',o.result_band,'score_total',m.score_total,'card_complete',((p_card=1 and n=2) or (p_card>1 and n=1)),'mission_complete',(p_card=6 and n=1),'replayed',false);
end $$;

create or replace function public.hustle_record_discovery(p_player uuid,p_claim uuid,p_context jsonb default '{}'::jsonb,p_confidence numeric default null) returns jsonb language plpgsql security invoker set search_path='' as $$
declare d public.player_discoveries%rowtype;
begin
 insert into public.player_discoveries(player_id,claim_id,discovery_context,player_confidence) values(p_player,p_claim,coalesce(p_context,'{}'::jsonb),p_confidence)
 on conflict(player_id,claim_id) do update set discovery_context=public.player_discoveries.discovery_context||excluded.discovery_context,player_confidence=coalesce(excluded.player_confidence,public.player_discoveries.player_confidence),last_updated_at=now() returning * into d;
 return jsonb_build_object('discovery_id',d.id,'claim_id',d.claim_id);
end $$;
create or replace function public.hustle_record_decision(p_player uuid,p_scope uuid,p_decision text,p_choice text,p_key text,p_context jsonb default '{}'::jsonb) returns jsonb language plpgsql security invoker set search_path='' as $$
declare d public.player_decisions%rowtype; n integer;
begin
 insert into public.player_decisions(player_id,scope_id,decision_key,choice_key,idempotency_key,decision_context) values(p_player,p_scope,p_decision,p_choice,p_key,coalesce(p_context,'{}'::jsonb)) on conflict(idempotency_key) do nothing;
 get diagnostics n=row_count; select * into d from public.player_decisions where idempotency_key=p_key;
 if d.player_id<>p_player then raise exception 'idempotency_key_conflict'; end if;
 return jsonb_build_object('decision_id',d.id,'replayed',(n=0));
end $$;

alter table public.profiles enable row level security;
do $$ declare t text; begin
 foreach t in array array['card_pack_contents','card_pack_purchase_rules','card_pack_openings','collection_claim_rules','player_card_locks','player_asset_unlocks','mission_definitions','mission_card_options','mission_choice_actions'] loop execute format('alter table public.%I enable row level security',t); end loop;
 foreach t in array array['player_characters','player_city_unlocks','player_home_cities','neighborhood_residencies','crew_memberships','crew_leadership','property_ownership','business_ownership','wallet_accounts','player_inventory','player_cards','venue_presence','event_participants','vehicle_ownership','player_discoveries','player_decisions','npc_encounters','mission_instances','card_pack_openings','player_card_locks','player_asset_unlocks'] loop
  execute format('drop policy if exists player_select_own on public.%I',t);
  execute format('create policy player_select_own on public.%I for select to authenticated using(player_id=(select auth.uid()))',t);
 end loop;
 foreach t in array array['cities','districts','neighborhoods','city_blocks','properties','businesses','venues','vehicles','collectible_cards','card_packs','inventory_items','city_events'] loop
  execute format('drop policy if exists catalog_select_authenticated on public.%I',t);
  execute format('create policy catalog_select_authenticated on public.%I for select to authenticated using(true)',t);
 end loop;
end $$;
drop policy if exists profiles_select_self on public.profiles;
create policy profiles_select_self on public.profiles for select to authenticated using(id=(select auth.uid()));
drop policy if exists profiles_update_self on public.profiles;
create policy profiles_update_self on public.profiles for update to authenticated using(id=(select auth.uid())) with check(id=(select auth.uid()));
drop policy if exists neighborhood_ownership_select_own on public.neighborhood_ownership;
create policy neighborhood_ownership_select_own on public.neighborhood_ownership for select to authenticated using(owner_player_id=(select auth.uid()) or founder_player_id=(select auth.uid()));
drop policy if exists wallet_entries_select_own on public.wallet_entries;
create policy wallet_entries_select_own on public.wallet_entries for select to authenticated using(exists(select 1 from public.wallet_accounts a where a.id=wallet_account_id and a.player_id=(select auth.uid())));
drop policy if exists wallet_transactions_select_own on public.wallet_transactions;
create policy wallet_transactions_select_own on public.wallet_transactions for select to authenticated using(exists(select 1 from public.wallet_entries e join public.wallet_accounts a on a.id=e.wallet_account_id where e.transaction_id=wallet_transactions.id and a.player_id=(select auth.uid())));
drop policy if exists mission_card_results_select_own on public.mission_card_results;
create policy mission_card_results_select_own on public.mission_card_results for select to authenticated using(exists(select 1 from public.mission_instances m where m.id=mission_instance_id and m.player_id=(select auth.uid())));
drop policy if exists mission_choice_actions_select_own on public.mission_choice_actions;
create policy mission_choice_actions_select_own on public.mission_choice_actions for select to authenticated using(exists(select 1 from public.mission_instances m where m.id=mission_instance_id and m.player_id=(select auth.uid())));
drop policy if exists travel_trips_select_own on public.travel_trips;
create policy travel_trips_select_own on public.travel_trips for select to authenticated using(requested_by_player_id=(select auth.uid()));
drop policy if exists table_seats_select_own on public.table_seats;
create policy table_seats_select_own on public.table_seats for select to authenticated using(player_id=(select auth.uid()));
drop policy if exists social_conversations_select_member on public.social_conversations;
create policy social_conversations_select_member on public.social_conversations for select to authenticated using(exists(select 1 from public.conversation_participants cp where cp.conversation_id=social_conversations.id and cp.player_id=(select auth.uid()) and cp.left_at is null));
drop policy if exists conversation_participants_select_member on public.conversation_participants;
create policy conversation_participants_select_member on public.conversation_participants for select to authenticated using(exists(select 1 from public.conversation_participants mine where mine.conversation_id=conversation_participants.conversation_id and mine.player_id=(select auth.uid()) and mine.left_at is null));
drop policy if exists messages_select_member on public.messages;
create policy messages_select_member on public.messages for select to authenticated using(exists(select 1 from public.conversation_participants cp where cp.conversation_id=messages.conversation_id and cp.player_id=(select auth.uid()) and cp.left_at is null));
drop policy if exists contact_exchange_select_party on public.contact_exchange_requests;
create policy contact_exchange_select_party on public.contact_exchange_requests for select to authenticated using(requester_player_id=(select auth.uid()) or recipient_player_id=(select auth.uid()));
drop policy if exists player_blocks_select_party on public.player_blocks;
create policy player_blocks_select_party on public.player_blocks for select to authenticated using(blocker_player_id=(select auth.uid()) or blocked_player_id=(select auth.uid()));
drop policy if exists moderation_reports_select_reporter on public.moderation_reports;
create policy moderation_reports_select_reporter on public.moderation_reports for select to authenticated using(reporter_player_id=(select auth.uid()));

revoke all privileges on all tables in schema public from anon,authenticated;
grant select on public.profiles,public.player_characters,public.player_city_unlocks,public.player_home_cities,public.neighborhood_ownership,public.neighborhood_residencies,public.crew_memberships,public.crew_leadership,public.property_ownership,public.business_ownership,public.wallet_accounts,public.wallet_entries,public.wallet_transactions,public.player_inventory,public.player_cards,public.venue_presence,public.table_seats,public.social_conversations,public.conversation_participants,public.messages,public.contact_exchange_requests,public.event_participants,public.vehicle_ownership,public.travel_trips,public.player_discoveries,public.player_decisions,public.npc_encounters,public.mission_instances,public.mission_card_results,public.mission_choice_actions,public.card_pack_openings,public.player_card_locks,public.player_asset_unlocks,public.player_blocks,public.moderation_reports to authenticated;
grant update(username,display_name,avatar_asset_id,bio) on public.profiles to authenticated;
grant select on public.cities,public.districts,public.neighborhoods,public.city_blocks,public.properties,public.businesses,public.venues,public.vehicles,public.collectible_cards,public.card_packs,public.inventory_items,public.city_events to authenticated;
grant all on public.card_pack_contents,public.card_pack_purchase_rules,public.card_pack_openings,public.collection_claim_rules,public.player_card_locks,public.player_asset_unlocks,public.mission_definitions,public.mission_card_options,public.mission_choice_actions to service_role;

revoke all on function public.hustle_handle_new_auth_user() from public,anon,authenticated;
revoke all on function public.hustle_wallet_apply_delta(uuid,text,bigint,text,text,text,jsonb) from public,anon,authenticated;
revoke all on function public.hustle_open_card_pack(uuid,uuid,text) from public,anon,authenticated;
revoke all on function public.hustle_claim_collection_asset(uuid,uuid,text) from public,anon,authenticated;
revoke all on function public.hustle_start_mission(uuid,text,text) from public,anon,authenticated;
revoke all on function public.hustle_choose_mission_option(uuid,uuid,smallint,smallint,text,text) from public,anon,authenticated;
revoke all on function public.hustle_record_discovery(uuid,uuid,jsonb,numeric) from public,anon,authenticated;
revoke all on function public.hustle_record_decision(uuid,uuid,text,text,text,jsonb) from public,anon,authenticated;
grant execute on function public.hustle_wallet_apply_delta(uuid,text,bigint,text,text,text,jsonb) to service_role;
grant execute on function public.hustle_open_card_pack(uuid,uuid,text) to service_role;
grant execute on function public.hustle_claim_collection_asset(uuid,uuid,text) to service_role;
grant execute on function public.hustle_start_mission(uuid,text,text) to service_role;
grant execute on function public.hustle_choose_mission_option(uuid,uuid,smallint,smallint,text,text) to service_role;
grant execute on function public.hustle_record_discovery(uuid,uuid,jsonb,numeric) to service_role;
grant execute on function public.hustle_record_decision(uuid,uuid,text,text,text,jsonb) to service_role;
