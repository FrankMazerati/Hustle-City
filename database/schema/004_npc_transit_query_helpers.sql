-- HC-NPC-LIFE-003: service query helpers.
-- Applied as npc_transit_departure_and_crossing_queries_v1.
create or replace view public.active_transit_service_alerts
with (security_invoker=true) as
select a.*,now() as evaluated_at from public.transit_service_alerts a
where a.starts_at<=now() and (a.ends_at is null or a.ends_at>now());

create or replace view public.active_rail_crossing_states
with (security_invoker=true) as
select c.id as crossing_id,c.crossing_key,c.crossing_name,c.road_location_key,
 e.id as event_id,e.event_status,e.estimated_train_arrival,e.train_entered_at,e.train_cleared_at,
 e.gates_lowered_at,e.gates_raised_at,e.event_source,e.event_metadata
from public.rail_crossings c
left join lateral (
 select e1.* from public.rail_crossing_events e1
 where e1.crossing_id=c.id and e1.event_status not in ('open','cancelled')
 order by coalesce(e1.estimated_train_arrival,e1.gates_lowered_at,e1.train_entered_at) desc nulls last
 limit 1
) e on true;

create or replace function public.get_next_transit_departures(
 p_stop_id uuid,p_after timestamptz default now(),p_limit integer default 5
)
returns table (
 agency_name text,route_key text,route_name text,mode text,direction_key text,stop_name text,trip_key text,
 scheduled_arrival timestamptz,estimated_arrival timestamptz,effective_arrival timestamptz,
 scheduled_departure timestamptz,estimated_departure timestamptz,effective_departure timestamptz,
 stop_status text,trip_status text,departure_source text,minutes_until_departure integer
)
language sql stable security invoker set search_path=public
as $$
 select ag.agency_name,r.route_key,r.route_name,r.mode,rs.direction_key,s.stop_name,t.trip_key,
 st.scheduled_arrival,st.estimated_arrival,coalesce(st.actual_arrival,st.estimated_arrival,st.scheduled_arrival),
 st.scheduled_departure,st.estimated_departure,coalesce(st.actual_departure,st.estimated_departure,st.scheduled_departure),
 st.stop_status,t.service_status,
 case when st.actual_departure is not null then 'operator_observed'
      when st.estimated_departure is not null then 'estimated' else 'scheduled' end,
 greatest(0,ceil(extract(epoch from (coalesce(st.actual_departure,st.estimated_departure,st.scheduled_departure)-p_after))/60)::integer)
 from public.transit_stop_times st
 join public.transit_trips t on t.id=st.trip_id
 join public.transit_route_stops rs on rs.id=st.route_stop_id
 join public.transit_stops s on s.id=rs.stop_id
 join public.transit_routes r on r.id=rs.route_id
 join public.transit_agencies ag on ag.id=r.agency_id
 where s.id=p_stop_id
 and coalesce(st.actual_departure,st.estimated_departure,st.scheduled_departure)>=p_after
 and st.stop_status not in ('departed','skipped','cancelled')
 and t.service_status not in ('cancelled','completed') and r.route_status='active'
 order by coalesce(st.actual_departure,st.estimated_departure,st.scheduled_departure)
 limit greatest(1,least(coalesce(p_limit,5),25));
$$;
revoke all on public.active_transit_service_alerts,public.active_rail_crossing_states from anon,authenticated;
grant select on public.active_transit_service_alerts,public.active_rail_crossing_states to service_role;
revoke all on function public.get_next_transit_departures(uuid,timestamptz,integer) from public,anon,authenticated;
grant execute on function public.get_next_transit_departures(uuid,timestamptz,integer) to service_role;
