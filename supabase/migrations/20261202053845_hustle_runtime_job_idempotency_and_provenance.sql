create or replace function public.hustle_npc_remember(p_npc uuid,p_memory_key text,p_type text,p_content jsonb,p_evidence uuid,p_scope uuid,p_confidence numeric default 0.5,p_visibility text default 'private') returns uuid language plpgsql security invoker set search_path='' as $$
declare v uuid;
begin
 if p_memory_key is null or length(p_memory_key)<4 or p_evidence is null then raise exception 'npc_memory_requires_stable_key_and_evidence' using errcode='22023'; end if;
 insert into public.npc_memory_records(npc_id,memory_key,memory_type,memory_content,source_evidence_id,scope_id,confidence,memory_visibility) values(p_npc,p_memory_key,p_type,p_content,p_evidence,p_scope,p_confidence,p_visibility)
 on conflict(npc_id,memory_key) where memory_key is not null do update set memory_content=excluded.memory_content,source_evidence_id=excluded.source_evidence_id,scope_id=excluded.scope_id,confidence=excluded.confidence,memory_visibility=excluded.memory_visibility returning id into v;
 return v;
end $$;
create or replace function public.hustle_queue_runtime_job(p_job_key text,p_job_type text,p_scope uuid,p_payload jsonb default '{}'::jsonb) returns uuid language plpgsql security invoker set search_path='' as $$
declare v uuid;
begin
 if p_job_key is null or length(p_job_key)<8 then raise exception 'runtime_job_requires_idempotency_key' using errcode='22023'; end if;
 insert into public.world_runtime_jobs(job_key,job_type,scope_id,input_payload) values(p_job_key,p_job_type,p_scope,coalesce(p_payload,'{}'::jsonb)) on conflict(job_key) do nothing returning id into v;
 if v is null then select id into v from public.world_runtime_jobs where job_key=p_job_key; end if;
 return v;
end $$;
create or replace function private.hustle_process_memory_ingestion_batch(p_limit integer default 10) returns integer language plpgsql security definer set search_path='' as $$
declare j public.world_runtime_jobs%rowtype; m jsonb; processed integer:=0;
begin
 if p_limit<1 or p_limit>50 then raise exception 'invalid_batch_size'; end if;
 for j in select * from public.world_runtime_jobs where job_type='memory_ingestion' and job_status in ('queued','failed') and available_at<=now() order by available_at,created_at for update skip locked limit p_limit loop
  update public.world_runtime_jobs set job_status='running',locked_at=now(),attempts=attempts+1,last_error=null where id=j.id;
  begin
   if coalesce(jsonb_typeof(j.input_payload->'memories'),'null')<>'array' or coalesce(jsonb_array_length(j.input_payload->'memories'),0)=0 then raise exception 'memory_ingestion_requires_nonempty_memories_array'; end if;
   for m in select value from jsonb_array_elements(j.input_payload->'memories') loop
    perform public.hustle_npc_remember((m->>'npc_id')::uuid,m->>'memory_key',m->>'memory_type',coalesce(m->'memory_content','{}'::jsonb),nullif(m->>'source_evidence_id','')::uuid,nullif(m->>'scope_id','')::uuid,coalesce(nullif(m->>'confidence','')::numeric,0.5),coalesce(nullif(m->>'memory_visibility',''),'private'));
   end loop;
   update public.world_runtime_jobs set job_status='completed',result_payload=jsonb_build_object('memories_ingested',jsonb_array_length(j.input_payload->'memories')),completed_at=now(),locked_at=null,last_error=null where id=j.id;
   processed:=processed+1;
  exception when others then
   update public.world_runtime_jobs set job_status='failed',last_error=left(sqlerrm,1000),available_at=now()+make_interval(secs=>least(3600,power(2,least(attempts,10))::integer*5)),locked_at=null where id=j.id;
  end;
 end loop;
 return processed;
end $$;
revoke all on function private.hustle_process_memory_ingestion_batch(integer) from public,anon,authenticated,service_role;
grant execute on function private.hustle_process_memory_ingestion_batch(integer) to postgres;
