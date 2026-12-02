
create table public.world_runtime_jobs(id uuid primary key default gen_random_uuid(),job_key text not null unique,job_type text not null check(job_type in ('memory_ingestion','event_evaluation','relationship_update','story_eligibility','maintenance')),job_status text not null default 'queued' check(job_status in ('queued','running','completed','failed','cancelled')),scope_id uuid references public.world_scopes(id) on delete set null,input_payload jsonb not null default '{}'::jsonb,result_payload jsonb not null default '{}'::jsonb,attempts integer not null default 0 check(attempts>=0),available_at timestamptz not null default now(),locked_at timestamptz,completed_at timestamptz,last_error text,created_at timestamptz not null default now());
create index world_runtime_jobs_ready_idx on public.world_runtime_jobs(job_status,available_at) where job_status in ('queued','failed');
alter table public.world_runtime_jobs enable row level security;
revoke all on public.world_runtime_jobs from anon,authenticated;
grant all on public.world_runtime_jobs to service_role;

create or replace function public.hustle_npc_remember(p_npc uuid,p_memory_key text,p_type text,p_content jsonb,p_evidence uuid,p_scope uuid,p_confidence numeric default 0.5,p_visibility text default 'private') returns uuid language plpgsql security invoker set search_path='' as $$
declare v uuid;
begin
 insert into public.npc_memory_records(npc_id,memory_key,memory_type,memory_content,source_evidence_id,scope_id,confidence,memory_visibility) values(p_npc,p_memory_key,p_type,p_content,p_evidence,p_scope,p_confidence,p_visibility)
 on conflict(npc_id,memory_key) where memory_key is not null do update set memory_content=excluded.memory_content,source_evidence_id=excluded.source_evidence_id,scope_id=excluded.scope_id,confidence=excluded.confidence,memory_visibility=excluded.memory_visibility returning id into v;
 return v;
end $$;
create or replace function public.hustle_queue_runtime_job(p_job_key text,p_job_type text,p_scope uuid,p_payload jsonb default '{}'::jsonb) returns uuid language plpgsql security invoker set search_path='' as $$
declare v uuid;
begin
 insert into public.world_runtime_jobs(job_key,job_type,scope_id,input_payload) values(p_job_key,p_job_type,p_scope,coalesce(p_payload,'{}'::jsonb))
 on conflict(job_key) do update set input_payload=excluded.input_payload returning id into v;
 return v;
end $$;
create or replace function public.hustle_claim_runtime_jobs(p_limit integer default 10) returns setof public.world_runtime_jobs language plpgsql security invoker set search_path='' as $$
begin
 if p_limit<1 or p_limit>50 then raise exception 'invalid_batch_size'; end if;
 return query with picked as(select id from public.world_runtime_jobs where job_status in ('queued','failed') and available_at<=now() order by available_at,created_at for update skip locked limit p_limit)
 update public.world_runtime_jobs j set job_status='running',locked_at=now(),attempts=j.attempts+1,last_error=null from picked where j.id=picked.id returning j.*;
end $$;
create or replace function public.hustle_finish_runtime_job(p_job_id uuid,p_success boolean,p_result jsonb default '{}'::jsonb,p_error text default null) returns boolean language plpgsql security invoker set search_path='' as $$
begin
 update public.world_runtime_jobs set job_status=case when p_success then 'completed' else 'failed' end,result_payload=case when p_success then coalesce(p_result,'{}'::jsonb) else result_payload end,last_error=case when p_success then null else left(coalesce(p_error,'runtime job failed'),1000) end,available_at=case when p_success then available_at else now()+make_interval(secs=>least(3600,power(2,least(attempts,10))::integer*5)) end,completed_at=case when p_success then now() else null end,locked_at=null where id=p_job_id and job_status='running';
 return found;
end $$;
revoke all on function public.hustle_npc_remember(uuid,text,text,jsonb,uuid,uuid,numeric,text) from public,anon,authenticated;
revoke all on function public.hustle_queue_runtime_job(text,text,uuid,jsonb) from public,anon,authenticated;
revoke all on function public.hustle_claim_runtime_jobs(integer) from public,anon,authenticated;
revoke all on function public.hustle_finish_runtime_job(uuid,boolean,jsonb,text) from public,anon,authenticated;
grant execute on function public.hustle_npc_remember(uuid,text,text,jsonb,uuid,uuid,numeric,text) to service_role;
grant execute on function public.hustle_queue_runtime_job(text,text,uuid,jsonb) to service_role;
grant execute on function public.hustle_claim_runtime_jobs(integer) to service_role;
grant execute on function public.hustle_finish_runtime_job(uuid,boolean,jsonb,text) to service_role;
revoke all on function public.hustle_handle_new_auth_user() from public,anon,authenticated;
create index if not exists card_pack_contents_card_id_idx on public.card_pack_contents(card_id);
create index if not exists card_pack_openings_card_pack_id_idx on public.card_pack_openings(card_pack_id);
create index if not exists card_pack_openings_player_id_idx on public.card_pack_openings(player_id);
create index if not exists card_pack_openings_wallet_tx_idx on public.card_pack_openings(wallet_transaction_id);
create index if not exists mission_definitions_city_id_idx on public.mission_definitions(city_id);
create index if not exists mission_definitions_district_id_idx on public.mission_definitions(district_id);
create index if not exists player_asset_unlocks_claim_rule_id_idx on public.player_asset_unlocks(claim_rule_id);
create index if not exists player_card_locks_card_id_idx on public.player_card_locks(card_id);
create index if not exists player_card_locks_claim_rule_id_idx on public.player_card_locks(claim_rule_id);
