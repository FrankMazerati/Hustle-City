create extension if not exists pg_cron with schema pg_catalog;
grant usage on schema cron to postgres;
grant all privileges on all tables in schema cron to postgres;
create or replace function private.hustle_process_memory_ingestion_batch(p_limit integer default 10) returns integer language plpgsql security definer set search_path='' as $$
declare j public.world_runtime_jobs%rowtype; m jsonb; processed integer:=0;
begin
 if p_limit<1 or p_limit>50 then raise exception 'invalid_batch_size'; end if;
 for j in select * from public.world_runtime_jobs where job_type='memory_ingestion' and job_status in ('queued','failed') and available_at<=now() order by available_at,created_at for update skip locked limit p_limit loop
  update public.world_runtime_jobs set job_status='running',locked_at=now(),attempts=attempts+1,last_error=null where id=j.id;
  begin
   if jsonb_typeof(j.input_payload->'memories')<>'array' or jsonb_array_length(j.input_payload->'memories')=0 then raise exception 'memory_ingestion_requires_nonempty_memories_array'; end if;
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
select cron.unschedule(jobid) from cron.job where jobname='hustle-city-npc-memory-ingestion';
select cron.schedule('hustle-city-npc-memory-ingestion','* * * * *','select private.hustle_process_memory_ingestion_batch(10);');
