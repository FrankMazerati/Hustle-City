-- Hustle City NPC schedule resolver v1
-- Read-only resolver: reports commitments and travel-preparation windows.
-- It never changes NPC location or activity state.
-- Recurrence day values follow PostgreSQL DOW: Sunday=0 through Saturday=6.
-- Function body is deployed in Supabase migration npc_schedule_resolver_v1.
create or replace function public.resolve_npc_schedule(p_npc_id uuid, p_at timestamptz default now())
returns jsonb
language sql stable security invoker
set search_path = public, pg_temp
as $function$
with chosen_template as (
 select t.id,t.timezone_name from public.npc_schedule_templates t
 where t.npc_id=p_npc_id and t.is_active=true
 and (t.effective_from is null or t.effective_from <= (p_at at time zone t.timezone_name)::date)
 and (t.effective_until is null or t.effective_until >= (p_at at time zone t.timezone_name)::date)
 order by t.is_default desc,t.effective_from desc nulls last,t.created_at desc limit 1
), clock_context as (
 select coalesce((select timezone_name from chosen_template),'America/Chicago') timezone_name
), local_clock as (
 select timezone_name,p_at at time zone timezone_name local_at from clock_context
), schedule_instances as (
 select e.id entry_id,e.entry_key,e.activity_type,e.activity_label,e.priority,e.destination_key,
 e.travel_buffer_minutes,e.requires_supervision,
 ((d.day_value::date+e.start_time) at time zone lc.timezone_name) starts_at,
 (((d.day_value::date+case when e.end_time<=e.start_time then e.end_time+interval '1 day' else e.end_time end))
  at time zone lc.timezone_name) ends_at
 from chosen_template ct join public.npc_schedule_entries e on e.template_id=ct.id
 cross join local_clock lc
 cross join lateral generate_series((lc.local_at::date-1)::timestamp,(lc.local_at::date+8)::timestamp,interval '1 day') d(day_value)
 where extract(dow from d.day_value)::smallint=any(e.recurrence_days)
), active_entries as (
 select si.*,case when p_at<si.starts_at then 'travel_preparation' else 'scheduled_activity' end phase
 from schedule_instances si
 where p_at>=si.starts_at-make_interval(mins=>greatest(si.travel_buffer_minutes,0)) and p_at<si.ends_at
), ranked_active as (
 select ae.*,count(*) over() active_conflict_count,
 row_number() over(order by ae.priority desc,ae.starts_at,ae.entry_id) priority_rank from active_entries ae
), active_exception as (
 select x.id,x.exception_type,x.starts_at,x.ends_at,x.override_activity,x.override_location_key,x.priority,x.exception_metadata
 from public.npc_schedule_exceptions x where x.npc_id=p_npc_id and x.resolution_status='active'
 and x.starts_at<=p_at and (x.ends_at is null or x.ends_at>p_at)
 order by x.priority desc,x.starts_at desc,x.created_at desc limit 1
), next_entry as (
 select si.* from schedule_instances si where si.starts_at>p_at
 order by si.starts_at,si.priority desc,si.entry_id limit 1
), activity_state as (
 select s.activity_state,s.current_location_key,s.current_schedule_entry_id,s.current_route_plan_id,s.state_started_at,s.last_validated_at
 from public.npc_activity_states s where s.npc_id=p_npc_id
), resolved as (
 select (select to_jsonb(a) from ranked_active a where priority_rank=1) active_item,
 (select active_conflict_count from ranked_active where priority_rank=1) conflict_count,
 (select to_jsonb(n) from next_entry n) next_item,
 (select to_jsonb(x) from active_exception x) exception_item,
 (select to_jsonb(s) from activity_state s) activity_item,
 (select timezone_name from local_clock) timezone_name,(select local_at from local_clock) local_at
)
select jsonb_build_object('npc_id',p_npc_id,'evaluated_at',p_at,'timezone',r.timezone_name,'local_time',r.local_at,
 'status',case when r.exception_item is not null then 'exception_active' when r.active_item is not null then 'scheduled'
 when r.next_item is not null then 'between_activities' else 'no_schedule_found' end,
 'current',case when r.exception_item is not null then jsonb_build_object('source','schedule_exception',
 'exception_id',r.exception_item->>'id','exception_type',r.exception_item->>'exception_type',
 'activity',coalesce(r.exception_item->>'override_activity',r.exception_item->>'exception_type'),
 'location_key',r.exception_item->>'override_location_key','starts_at',r.exception_item->>'starts_at',
 'ends_at',r.exception_item->>'ends_at','priority',(r.exception_item->>'priority')::integer,
 'metadata',coalesce(r.exception_item->'exception_metadata','{}'::jsonb))
 when r.active_item is not null then jsonb_build_object('source','weekly_schedule','entry_id',r.active_item->>'entry_id',
 'entry_key',r.active_item->>'entry_key','activity_type',r.active_item->>'activity_type','activity_label',r.active_item->>'activity_label',
 'phase',r.active_item->>'phase','starts_at',r.active_item->>'starts_at','ends_at',r.active_item->>'ends_at',
 'destination_key',r.active_item->>'destination_key','travel_buffer_minutes',(r.active_item->>'travel_buffer_minutes')::integer,
 'requires_supervision',(r.active_item->>'requires_supervision')::boolean,'priority',(r.active_item->>'priority')::integer,
 'location_mismatch',(r.activity_item->>'current_location_key' is distinct from r.active_item->>'destination_key')) else null end,
 'next',case when r.next_item is null then null else jsonb_build_object('entry_id',r.next_item->>'entry_id',
 'entry_key',r.next_item->>'entry_key','activity_type',r.next_item->>'activity_type','activity_label',r.next_item->>'activity_label',
 'starts_at',r.next_item->>'starts_at','ends_at',r.next_item->>'ends_at','destination_key',r.next_item->>'destination_key',
 'travel_buffer_minutes',(r.next_item->>'travel_buffer_minutes')::integer,
 'requires_supervision',(r.next_item->>'requires_supervision')::boolean) end,
 'schedule_conflicts',greatest(coalesce(r.conflict_count,0)-1,0),'observed_activity_state',r.activity_item,
 'movement_instruction','Do not change current_location_key from this schedule result. A route planner and movement validation must authorize each movement step.',
 'resolution_version',1) from resolved r;
$function$;
revoke all on function public.resolve_npc_schedule(uuid,timestamptz) from public,anon,authenticated;
grant execute on function public.resolve_npc_schedule(uuid,timestamptz) to service_role;
