-- Hustle City NPC conversation context and mobility option planner v1
-- Functions are read-only decision support. No dialogue generation, trip creation, or movement occurs here.
CREATE OR REPLACE FUNCTION public.get_npc_conversation_context(p_npc_id uuid, p_other_npc_id uuid, p_at timestamp with time zone DEFAULT now(), p_topic_key text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_left jsonb;
  v_right jsonb;
  v_thread jsonb;
begin
  if p_npc_id is null or p_other_npc_id is null or p_npc_id = p_other_npc_id then
    raise exception 'Two distinct NPC ids are required' using errcode = '22023';
  end if;

  select jsonb_build_object(
    'id', n.id,
    'npc_key', n.npc_key,
    'display_name', n.display_name,
    'occupation', n.occupation,
    'narrative_role', n.narrative_role,
    'public_profile', n.public_profile,
    'personality', coalesce(to_jsonb(pp), '{}'::jsonb),
    'needs', coalesce(to_jsonb(ns), '{}'::jsonb),
    'relationship_to_other', coalesce((
      select to_jsonb(r)
      from public.npc_relationships r
      where r.source_npc_id = n.id and r.target_npc_id = p_other_npc_id
      order by r.updated_at desc limit 1
    ), '{}'::jsonb),
    'recent_memories', coalesce((
      select jsonb_agg(jsonb_build_object(
        'memory_type', m.memory_type,
        'memory_content', m.memory_content,
        'confidence', m.confidence,
        'learned_at', m.learned_at,
        'expires_at', m.expires_at
      ) order by m.learned_at desc)
      from (
        select mm.memory_type, mm.memory_content, mm.confidence, mm.learned_at, mm.expires_at
        from public.npc_memory_records mm
        where mm.npc_id = n.id
          and (mm.expires_at is null or mm.expires_at > p_at)
        order by mm.learned_at desc
        limit 12
      ) m
    ), '[]'::jsonb)
  )
  into v_left
  from public.npc_profiles n
  left join public.npc_personality_profiles pp on pp.npc_id = n.id
  left join public.npc_need_states ns on ns.npc_id = n.id
  where n.id = p_npc_id and n.character_status = 'active';

  if v_left is null then
    raise exception 'Active NPC % was not found', p_npc_id using errcode = 'P0002';
  end if;

  select jsonb_build_object(
    'id', n.id,
    'npc_key', n.npc_key,
    'display_name', n.display_name,
    'occupation', n.occupation,
    'narrative_role', n.narrative_role,
    'public_profile', n.public_profile,
    'personality', coalesce(to_jsonb(pp), '{}'::jsonb),
    'needs', coalesce(to_jsonb(ns), '{}'::jsonb),
    'relationship_to_other', coalesce((
      select to_jsonb(r)
      from public.npc_relationships r
      where r.source_npc_id = n.id and r.target_npc_id = p_npc_id
      order by r.updated_at desc limit 1
    ), '{}'::jsonb),
    'recent_memories', coalesce((
      select jsonb_agg(jsonb_build_object(
        'memory_type', m.memory_type,
        'memory_content', m.memory_content,
        'confidence', m.confidence,
        'learned_at', m.learned_at,
        'expires_at', m.expires_at
      ) order by m.learned_at desc)
      from (
        select mm.memory_type, mm.memory_content, mm.confidence, mm.learned_at, mm.expires_at
        from public.npc_memory_records mm
        where mm.npc_id = n.id
          and (mm.expires_at is null or mm.expires_at > p_at)
        order by mm.learned_at desc
        limit 12
      ) m
    ), '[]'::jsonb)
  )
  into v_right
  from public.npc_profiles n
  left join public.npc_personality_profiles pp on pp.npc_id = n.id
  left join public.npc_need_states ns on ns.npc_id = n.id
  where n.id = p_other_npc_id and n.character_status = 'active';

  if v_right is null then
    raise exception 'Active NPC % was not found', p_other_npc_id using errcode = 'P0002';
  end if;

  select jsonb_build_object(
    'thread_id', t.id,
    'thread_type', t.thread_type,
    'thread_status', t.thread_status,
    'started_at', t.started_at,
    'last_turns', coalesce((
      select jsonb_agg(jsonb_build_object(
        'sequence_number', recent.sequence_number,
        'speaker_npc_id', recent.speaker_npc_id,
        'utterance_text', recent.utterance_text,
        'intent_key', recent.intent_key,
        'emotion_key', recent.emotion_key,
        'created_at', recent.created_at
      ) order by recent.sequence_number)
      from (
        select ct.sequence_number, ct.speaker_npc_id, ct.utterance_text,
               ct.intent_key, ct.emotion_key, ct.created_at
        from public.npc_chat_turns ct
        where ct.thread_id = t.id
        order by ct.sequence_number desc
        limit 8
      ) recent
    ), '[]'::jsonb)
  )
  into v_thread
  from public.npc_chat_threads t
  where t.thread_status = 'active'
    and exists (select 1 from public.npc_chat_participants cp
                where cp.thread_id = t.id and cp.npc_id = p_npc_id and cp.left_at is null)
    and exists (select 1 from public.npc_chat_participants cp
                where cp.thread_id = t.id and cp.npc_id = p_other_npc_id and cp.left_at is null)
  order by t.started_at desc
  limit 1;

  return jsonb_build_object(
    'contract_version', 1,
    'evaluated_at', p_at,
    'topic_key', nullif(trim(p_topic_key), ''),
    'participants', jsonb_build_array(v_left, v_right),
    'active_thread', v_thread,
    'rules', jsonb_build_array(
      'Only use memories belonging to the participant who owns them.',
      'Do not infer shared knowledge from one participant memory.',
      'Treat inferred and low-confidence memories as uncertain, not verified facts.',
      'Personality is stable; emotion and needs are time-varying.',
      'This function supplies context only; it does not author dialogue or mutate relationships, memories, or activity.'
    )
  );
end;
$function$

CREATE OR REPLACE FUNCTION public.plan_npc_mobility_options(p_npc_id uuid, p_destination_location_key text, p_depart_at timestamp with time zone DEFAULT now(), p_max_wait_minutes integer DEFAULT 90)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_origin text;
  v_profile jsonb;
  v_modes jsonb := '[]'::jsonb;
  v_transit jsonb := '[]'::jsonb;
  v_crossings jsonb := '[]'::jsonb;
  v_incidents jsonb := '[]'::jsonb;
  v_can_drive boolean := false;
  v_vehicle_id uuid;
  v_wait integer := greatest(0, least(coalesce(p_max_wait_minutes, 90), 240));
begin
  if p_npc_id is null or nullif(trim(p_destination_location_key), '') is null then
    raise exception 'NPC id and destination location key are required' using errcode = '22023';
  end if;
  select s.current_location_key into v_origin
  from public.npc_activity_states s where s.npc_id = p_npc_id;
  if v_origin is null then
    raise exception 'NPC has no validated current location; route planning is blocked' using errcode = 'P0002';
  end if;
  select to_jsonb(mp), coalesce(mp.can_drive, false) and coalesce(mp.has_drivers_license, false), mp.vehicle_id
  into v_profile, v_can_drive, v_vehicle_id
  from public.npc_mobility_profiles mp where mp.npc_id = p_npc_id;
  if v_profile is null then
    v_profile := jsonb_build_object('primary_mode','walk','fallback_modes',jsonb_build_array('walk'),'mobility_profile_missing',true);
  end if;
  if v_origin = p_destination_location_key then
    v_modes := jsonb_build_array(jsonb_build_object('mode','already_at_destination','eligible',true,'reason','Origin equals destination.'));
  else
    v_modes := jsonb_build_array(jsonb_build_object('mode','walk','eligible',true,'reason','Candidate only; a pedestrian-safe path and distance estimate must be supplied by the world routing service.'));
    if v_can_drive and v_vehicle_id is not null then
      v_modes := v_modes || jsonb_build_array(jsonb_build_object('mode','personal_vehicle','eligible',true,'vehicle_id',v_vehicle_id,'reason','License, driving permission, and assigned vehicle are present; road route, parking, and vehicle availability still require validation.'));
    else
      v_modes := v_modes || jsonb_build_array(jsonb_build_object('mode','personal_vehicle','eligible',false,'reason','Requires both driving permission, a license, and an assigned vehicle.'));
    end if;
    select coalesce(jsonb_agg(jsonb_build_object(
      'agency_name', d.agency_name, 'route_key', d.route_key, 'route_name', d.route_name,
      'mode', d.mode, 'direction_key', d.direction_key, 'origin_stop', d.origin_stop,
      'destination_stop', d.destination_stop, 'trip_key', d.trip_key,
      'departure_at', d.effective_departure, 'arrival_at_destination', d.destination_arrival,
      'departure_source', d.departure_source, 'minutes_until_departure', d.minutes_until_departure,
      'service_alerts', d.alerts
    ) order by d.effective_departure), '[]'::jsonb)
    into v_transit
    from (
      select ag.agency_name, r.route_key, r.route_name, r.mode, ors.direction_key,
        os.stop_name as origin_stop, ds.stop_name as destination_stop, tr.trip_key,
        coalesce(ost.actual_departure, ost.estimated_departure, ost.scheduled_departure) as effective_departure,
        coalesce(dst.actual_arrival, dst.estimated_arrival, dst.scheduled_arrival) as destination_arrival,
        case when ost.actual_departure is not null then 'operator_observed'
             when ost.estimated_departure is not null then 'estimated' else 'scheduled' end as departure_source,
        greatest(0, ceil(extract(epoch from (coalesce(ost.actual_departure, ost.estimated_departure, ost.scheduled_departure) - p_depart_at))/60)::integer) as minutes_until_departure,
        coalesce((
          select jsonb_agg(jsonb_build_object('alert_type', a.alert_type, 'severity', a.severity,
            'headline', a.headline, 'source_type', a.source_type, 'starts_at', a.starts_at, 'ends_at', a.ends_at))
          from public.transit_service_alerts a
          where (a.route_id = r.id or a.stop_id in (ors.stop_id, drs.stop_id))
            and a.starts_at <= p_depart_at + make_interval(mins => v_wait)
            and (a.ends_at is null or a.ends_at > p_depart_at)
        ), '[]'::jsonb) as alerts
      from public.transit_route_stops ors
      join public.transit_stops os on os.id = ors.stop_id
      join public.transit_route_stops drs on drs.route_id = ors.route_id and drs.direction_key = ors.direction_key
        and drs.stop_sequence > ors.stop_sequence and drs.dropoff_allowed = true
      join public.transit_stops ds on ds.id = drs.stop_id
      join public.transit_routes r on r.id = ors.route_id and r.route_status = 'active'
      join public.transit_agencies ag on ag.id = r.agency_id
      join public.transit_stop_times ost on ost.route_stop_id = ors.id
      join public.transit_trips tr on tr.id = ost.trip_id and tr.route_id = r.id
      join public.transit_stop_times dst on dst.trip_id = tr.id and dst.route_stop_id = drs.id
      where os.location_key = v_origin and ds.location_key = p_destination_location_key
        and ors.pickup_allowed = true
        and coalesce(ost.actual_departure, ost.estimated_departure, ost.scheduled_departure) >= p_depart_at
        and coalesce(ost.actual_departure, ost.estimated_departure, ost.scheduled_departure) <= p_depart_at + make_interval(mins => v_wait)
        and ost.stop_status not in ('departed','skipped','cancelled')
        and dst.stop_status not in ('skipped','cancelled')
        and tr.service_status not in ('cancelled','completed')
    ) d;
    v_modes := v_modes || jsonb_build_array(jsonb_build_object(
      'mode','public_transit','eligible',jsonb_array_length(v_transit) > 0,'direct_options',v_transit,
      'reason',case when jsonb_array_length(v_transit) > 0 then 'Direct HCTA/HIM Rail timetable matches found; source and alert metadata are attached.'
        else 'No direct scheduled transit match found at the exact origin/destination stop locations. Transfers and first/last-mile routing are not yet evaluated.' end));
    v_modes := v_modes || jsonb_build_array(jsonb_build_object('mode','taxi_or_rideshare','eligible',true,'reason','Request may be created by the dispatch service; this planner does not claim a driver is available or invent an ETA.'));
    v_modes := v_modes || jsonb_build_array(jsonb_build_object('mode','friend_or_family_ride','eligible',true,'reason','Requires a consenting, available driver and pickup validation; no ride is assumed.'));
  end if;
  select coalesce(jsonb_agg(jsonb_build_object('crossing_key',c.crossing_key,'event_status',e.event_status,
    'estimated_train_arrival',e.estimated_train_arrival,'train_entered_at',e.train_entered_at,'train_cleared_at',e.train_cleared_at)), '[]'::jsonb)
  into v_crossings
  from public.rail_crossings c join public.rail_crossing_events e on e.crossing_id=c.id
  where e.event_status in ('approaching','gates_lowering','blocked','train_passing','clearing')
    and c.road_location_key in (v_origin,p_destination_location_key);
  select coalesce(jsonb_agg(jsonb_build_object('incident_key',i.incident_key,'incident_type',i.incident_type,
    'severity',i.severity,'location_key',i.location_key,'affected_route_keys',i.affected_route_keys,
    'starts_at',i.starts_at,'ends_at',i.ends_at)), '[]'::jsonb)
  into v_incidents
  from public.road_incidents i
  where i.incident_status='active' and i.starts_at<=p_depart_at and (i.ends_at is null or i.ends_at>p_depart_at)
    and (i.location_key in (v_origin,p_destination_location_key)
      or i.affected_route_keys && coalesce((select array_agg(el.value->>'route_key') from jsonb_array_elements(v_transit) as el(value)),array[]::text[]));
  return jsonb_build_object('contract_version',1,'npc_id',p_npc_id,'origin_location_key',v_origin,
    'destination_location_key',p_destination_location_key,'depart_at',p_depart_at,'max_wait_minutes',v_wait,
    'mobility_profile',v_profile,'mode_options',v_modes,'active_crossing_constraints',v_crossings,
    'active_road_incidents',v_incidents,
    'safety_rules',jsonb_build_array('Do not move or teleport the NPC from this result.',
      'A route geometry/path service must validate walk and road segments.',
      'A transit result is scheduled, estimated, or operator-observed as explicitly labeled.',
      'A crossing in a closed/active state blocks vehicle movement until cleared.',
      'Phone interaction while driving must be hands-free or after pulling over.',
      'A taxi or friend ride is only a candidate until dispatch/consent confirms it.'));
end;
$function$

revoke all on function public.get_npc_conversation_context(uuid, uuid, timestamptz, text) from public, anon, authenticated;
revoke all on function public.plan_npc_mobility_options(uuid, text, timestamptz, integer) from public, anon, authenticated;
grant execute on function public.get_npc_conversation_context(uuid, uuid, timestamptz, text) to service_role;
grant execute on function public.plan_npc_mobility_options(uuid, text, timestamptz, integer) to service_role;
