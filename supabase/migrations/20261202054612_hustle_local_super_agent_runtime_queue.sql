create or replace function public.hustle_claim_agent_runtime_jobs(p_limit integer default 5) returns setof public.world_runtime_jobs language plpgsql security invoker set search_path='' as $$
begin
 if p_limit<1 or p_limit>25 then raise exception 'invalid_batch_size'; end if;
 return query with picked as(select id from public.world_runtime_jobs where job_type in ('event_evaluation','relationship_update','story_eligibility','maintenance') and job_status in ('queued','failed') and available_at<=now() order by available_at,created_at for update skip locked limit p_limit)
 update public.world_runtime_jobs j set job_status='running',locked_at=now(),attempts=j.attempts+1,last_error=null from picked where j.id=picked.id returning j.*;
end $$;
revoke all on function public.hustle_claim_agent_runtime_jobs(integer) from public,anon,authenticated;
grant execute on function public.hustle_claim_agent_runtime_jobs(integer) to service_role;
