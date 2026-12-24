-- HC-NPC-LIFE-002: personality, needs, preferences, social behavior, inventory and city transit.
-- Applied in Supabase as npc_social_personality_transit_operations_v1.
-- Follow-up indexes applied as npc_social_transit_fk_indexes_v1.
-- Additive only. RLS is enabled and grants are server-role-only.

create table public.npc_personality_profiles (
 npc_id uuid primary key references public.npc_profiles(id) on delete cascade,
 temperament text not null default 'balanced', personality_traits jsonb not null default '{}',
 behavioral_tendencies jsonb not null default '{}', communication_style jsonb not null default '{}',
 quirks jsonb not null default '[]', strengths jsonb not null default '[]', weaknesses jsonb not null default '[]',
 stress_responses jsonb not null default '{}', conflict_style text,
 sociability numeric(5,2) not null default 50 check(sociability between 0 and 100),
 impulsiveness numeric(5,2) not null default 50 check(impulsiveness between 0 and 100),
 conscientiousness numeric(5,2) not null default 50 check(conscientiousness between 0 and 100),
 patience numeric(5,2) not null default 50 check(patience between 0 and 100),
 risk_tolerance numeric(5,2) not null default 50 check(risk_tolerance between 0 and 100),
 updated_at timestamptz not null default now()
);
create table public.npc_need_states (
 npc_id uuid primary key references public.npc_profiles(id) on delete cascade,
 energy numeric(5,2) not null default 75 check(energy between 0 and 100),
 hunger numeric(5,2) not null default 20 check(hunger between 0 and 100),
 thirst numeric(5,2) not null default 20 check(thirst between 0 and 100),
 social_need numeric(5,2) not null default 40 check(social_need between 0 and 100),
 comfort numeric(5,2) not null default 75 check(comfort between 0 and 100),
 hygiene numeric(5,2) not null default 80 check(hygiene between 0 and 100),
 stress numeric(5,2) not null default 15 check(stress between 0 and 100),
 mood_score numeric(5,2) not null default 70 check(mood_score between 0 and 100),
 current_mood text not null default 'neutral', last_need_update_at timestamptz not null default now(),
 need_metadata jsonb not null default '{}'
);
create table public.npc_lifestyle_preferences (
 npc_id uuid primary key references public.npc_profiles(id) on delete cascade,
 food_preferences jsonb not null default '{}', drink_preferences jsonb not null default '{}',
 coffee_habits jsonb not null default '{}', shopping_preferences jsonb not null default '{}',
 music_preferences jsonb not null default '{}', recreation_preferences jsonb not null default '{}',
 fashion_preferences jsonb not null default '{}', social_preferences jsonb not null default '{}',
 travel_preferences jsonb not null default '{}', routine_preferences jsonb not null default '{}',
 dislikes jsonb not null default '[]', accessibility_preferences jsonb not null default '{}',
 updated_at timestamptz not null default now()
);
create table public.npc_social_groups (
 id uuid primary key default gen_random_uuid(), city_id uuid not null references public.cities(id) on delete cascade,
 group_key text not null unique, group_name text not null,
 group_type text not null check(group_type in ('friend_circle','coworkers','school_club','sports_team','family_network','neighborhood_group','crew','hobby_group','community_group','other')),
 home_location_key text, group_metadata jsonb not null default '{}', created_at timestamptz not null default now()
);
create table public.npc_social_group_members (
 id uuid primary key default gen_random_uuid(), group_id uuid not null references public.npc_social_groups(id) on delete cascade,
 npc_id uuid not null references public.npc_profiles(id) on delete cascade,
 member_role text not null default 'member',
 membership_status text not null default 'active' check(membership_status in ('active','inactive','left','suspended')),
 joined_at timestamptz not null default now(), left_at timestamptz, membership_metadata jsonb not null default '{}',
 unique(group_id,npc_id), check(left_at is null or left_at>=joined_at)
);
create table public.npc_social_interactions (
 id uuid primary key default gen_random_uuid(), city_id uuid references public.cities(id) on delete set null,
 initiator_npc_id uuid not null references public.npc_profiles(id) on delete cascade,
 target_npc_id uuid references public.npc_profiles(id) on delete set null, target_player_id uuid,
 interaction_type text not null check(interaction_type in ('greeting','conversation','argument','joke','favor','invitation','rejection','apology','compliment','trade','help','shared_activity','phone_call','text_message','other')),
 interaction_context jsonb not null default '{}', outcome jsonb not null default '{}', location_key text,
 started_at timestamptz not null default now(), ended_at timestamptz, memory_recorded boolean not null default false,
 check(target_npc_id is not null or target_player_id is not null), check(ended_at is null or ended_at>=started_at)
);
create table public.npc_chat_threads (
 id uuid primary key default gen_random_uuid(), thread_key text not null unique,
 thread_type text not null default 'in_person' check(thread_type in ('in_person','phone_call','text_chat','group_chat','video_call','voice_message')),
 location_key text, started_at timestamptz not null default now(), ended_at timestamptz,
 thread_status text not null default 'active' check(thread_status in ('active','paused','ended','abandoned')),
 thread_metadata jsonb not null default '{}', check(ended_at is null or ended_at>=started_at)
);
create table public.npc_chat_participants (
 id uuid primary key default gen_random_uuid(), thread_id uuid not null references public.npc_chat_threads(id) on delete cascade,
 npc_id uuid not null references public.npc_profiles(id) on delete cascade, participant_role text not null default 'participant',
 joined_at timestamptz not null default now(), left_at timestamptz, participant_metadata jsonb not null default '{}',
 unique(thread_id,npc_id), check(left_at is null or left_at>=joined_at)
);
create table public.npc_chat_turns (
 id uuid primary key default gen_random_uuid(), thread_id uuid not null references public.npc_chat_threads(id) on delete cascade,
 sequence_number integer not null check(sequence_number>0), speaker_npc_id uuid references public.npc_profiles(id) on delete set null,
 speaker_player_id uuid, utterance_text text not null, intent_key text, emotion_key text,
 context_snapshot jsonb not null default '{}', created_at timestamptz not null default now(),
 memory_candidates jsonb not null default '[]', unique(thread_id,sequence_number),
 check(speaker_npc_id is not null or speaker_player_id is not null)
);
create table public.npc_phone_sessions (
 id uuid primary key default gen_random_uuid(), caller_npc_id uuid not null references public.npc_profiles(id) on delete cascade,
 callee_npc_id uuid references public.npc_profiles(id) on delete set null, callee_player_id uuid,
 call_type text not null default 'voice' check(call_type in ('voice','video','voicemail')),
 call_status text not null default 'ringing' check(call_status in ('ringing','connected','missed','declined','ended','failed')),
 started_at timestamptz not null default now(), connected_at timestamptz, ended_at timestamptz,
 thread_id uuid references public.npc_chat_threads(id) on delete set null, call_metadata jsonb not null default '{}',
 check(callee_npc_id is not null or callee_player_id is not null),
 check(ended_at is null or connected_at is null or ended_at>=connected_at)
);
create table public.npc_inventory_items (
 id uuid primary key default gen_random_uuid(), npc_id uuid not null references public.npc_profiles(id) on delete cascade,
 item_key text not null, item_name text not null, item_category text not null,
 quantity integer not null default 1 check(quantity>0), condition_score numeric(5,2) not null default 100 check(condition_score between 0 and 100),
 carry_state text not null default 'carried' check(carry_state in ('carried','worn','handheld','in_bag','in_vehicle','stored_at_home','stored_elsewhere','consumed','lost')),
 container_key text, hand_slot text, acquired_at timestamptz not null default now(), acquired_from text,
 item_metadata jsonb not null default '{}', updated_at timestamptz not null default now()
);
create table public.npc_shopping_transactions (
 id uuid primary key default gen_random_uuid(), npc_id uuid not null references public.npc_profiles(id) on delete cascade,
 business_id uuid references public.businesses(id) on delete set null, venue_id uuid references public.venues(id) on delete set null,
 transaction_key text not null unique,
 transaction_status text not null default 'completed' check(transaction_status in ('basket','completed','cancelled','returned')),
 payment_method text, total_amount numeric(14,2) not null default 0 check(total_amount>=0),
 purchased_at timestamptz not null default now(), carried_bag_count integer not null default 0 check(carried_bag_count>=0),
 transaction_metadata jsonb not null default '{}'
);
create table public.npc_shopping_transaction_items (
 id uuid primary key default gen_random_uuid(), transaction_id uuid not null references public.npc_shopping_transactions(id) on delete cascade,
 item_key text not null, item_name text not null, quantity integer not null check(quantity>0),
 unit_price numeric(14,2) not null check(unit_price>=0), item_metadata jsonb not null default '{}'
);

create table public.transit_agencies (
 id uuid primary key default gen_random_uuid(), city_id uuid not null references public.cities(id) on delete cascade,
 agency_key text not null, agency_name text not null, mode text not null check(mode in ('bus','rail','streetcar','water_taxi','shuttle')),
 agency_metadata jsonb not null default '{}', unique(city_id,agency_key)
);
create table public.transit_routes (
 id uuid primary key default gen_random_uuid(), agency_id uuid not null references public.transit_agencies(id) on delete cascade,
 route_key text not null, route_name text not null, mode text not null check(mode in ('bus','rail','streetcar','water_taxi','shuttle')),
 direction_label text, route_shape jsonb not null default '{}',
 service_days smallint[] not null default array[1,2,3,4,5,6,7]::smallint[],
 route_status text not null default 'planned' check(route_status in ('planned','active','suspended','retired')),
 route_metadata jsonb not null default '{}', unique(agency_id,route_key),
 check(service_days <@ array[1,2,3,4,5,6,7]::smallint[])
);
create table public.transit_stops (
 id uuid primary key default gen_random_uuid(), agency_id uuid not null references public.transit_agencies(id) on delete cascade,
 stop_key text not null, stop_name text not null, location_key text not null,
 latitude numeric(10,7), longitude numeric(10,7), accessibility_features jsonb not null default '{}',
 stop_metadata jsonb not null default '{}', unique(agency_id,stop_key),
 check((latitude is null and longitude is null) or (latitude between -90 and 90 and longitude between -180 and 180))
);
create table public.transit_route_stops (
 id uuid primary key default gen_random_uuid(), route_id uuid not null references public.transit_routes(id) on delete cascade,
 stop_id uuid not null references public.transit_stops(id) on delete cascade, stop_sequence integer not null check(stop_sequence>=0),
 direction_key text not null default 'default', pickup_allowed boolean not null default true, dropoff_allowed boolean not null default true,
 unique(route_id,direction_key,stop_sequence), unique(route_id,direction_key,stop_id)
);
create table public.transit_trips (
 id uuid primary key default gen_random_uuid(), route_id uuid not null references public.transit_routes(id) on delete cascade,
 trip_key text not null unique, service_date date, direction_key text not null default 'default',
 scheduled_start timestamptz, scheduled_end timestamptz,
 service_status text not null default 'scheduled' check(service_status in ('scheduled','boarding','in_service','delayed','cancelled','completed')),
 vehicle_key text, trip_metadata jsonb not null default '{}'
);
create table public.transit_stop_times (
 id uuid primary key default gen_random_uuid(), trip_id uuid not null references public.transit_trips(id) on delete cascade,
 route_stop_id uuid not null references public.transit_route_stops(id) on delete cascade,
 scheduled_arrival timestamptz not null, scheduled_departure timestamptz not null,
 estimated_arrival timestamptz, estimated_departure timestamptz, actual_arrival timestamptz, actual_departure timestamptz,
 stop_status text not null default 'scheduled' check(stop_status in ('scheduled','approaching','boarding','departed','skipped','cancelled')),
 unique(trip_id,route_stop_id), check(scheduled_departure>=scheduled_arrival),
 check(estimated_departure is null or estimated_arrival is null or estimated_departure>=estimated_arrival),
 check(actual_departure is null or actual_arrival is null or actual_departure>=actual_arrival)
);
create table public.transit_service_alerts (
 id uuid primary key default gen_random_uuid(), agency_id uuid references public.transit_agencies(id) on delete cascade,
 route_id uuid references public.transit_routes(id) on delete cascade, stop_id uuid references public.transit_stops(id) on delete cascade,
 alert_key text not null unique, severity text not null default 'info' check(severity in ('info','minor','major','critical')),
 alert_type text not null check(alert_type in ('delay','detour','cancellation','station_closure','stop_closure','accessibility_issue','overcrowding','weather','security','other')),
 headline text not null, details text, starts_at timestamptz not null, ends_at timestamptz,
 source_type text not null default 'simulation' check(source_type in ('simulation','operator_feed','manual')),
 source_reference text, alert_metadata jsonb not null default '{}', check(ends_at is null or ends_at>=starts_at)
);
create table public.transit_vehicle_positions (
 id uuid primary key default gen_random_uuid(), trip_id uuid references public.transit_trips(id) on delete cascade,
 vehicle_key text not null, location_key text, latitude numeric(10,7), longitude numeric(10,7),
 heading_degrees numeric(6,2), speed_kph numeric(7,2), next_stop_id uuid references public.transit_stops(id) on delete set null,
 observed_at timestamptz not null, position_source text not null default 'simulation' check(position_source in ('simulation','operator_feed','manual')),
 position_metadata jsonb not null default '{}',
 check(latitude is null or latitude between -90 and 90), check(longitude is null or longitude between -180 and 180),
 check(heading_degrees is null or heading_degrees between 0 and 360), check(speed_kph is null or speed_kph>=0)
);
create table public.rail_crossings (
 id uuid primary key default gen_random_uuid(), city_id uuid not null references public.cities(id) on delete cascade,
 crossing_key text not null unique, crossing_name text not null, road_location_key text not null, rail_location_key text not null,
 warning_lead_seconds integer not null default 30 check(warning_lead_seconds>=0), crossing_metadata jsonb not null default '{}'
);
create table public.rail_crossing_events (
 id uuid primary key default gen_random_uuid(), crossing_id uuid not null references public.rail_crossings(id) on delete cascade,
 transit_trip_id uuid references public.transit_trips(id) on delete set null,
 event_status text not null default 'approaching' check(event_status in ('approaching','gates_lowering','blocked','train_passing','clearing','open','cancelled')),
 estimated_train_arrival timestamptz, train_entered_at timestamptz, train_cleared_at timestamptz,
 gates_lowered_at timestamptz, gates_raised_at timestamptz,
 event_source text not null default 'simulation' check(event_source in ('simulation','operator_feed','manual')),
 event_metadata jsonb not null default '{}',
 check(train_cleared_at is null or train_entered_at is null or train_cleared_at>=train_entered_at),
 check(gates_raised_at is null or gates_lowered_at is null or gates_raised_at>=gates_lowered_at)
);
create table public.road_incidents (
 id uuid primary key default gen_random_uuid(), city_id uuid not null references public.cities(id) on delete cascade,
 incident_key text not null unique, incident_type text not null check(incident_type in ('collision','construction','lane_closure','traffic_jam','flooding','weather_hazard','street_event','police_activity','other')),
 severity text not null default 'minor' check(severity in ('minor','moderate','major','critical')), location_key text not null,
 affected_route_keys text[] not null default '{}', starts_at timestamptz not null, ends_at timestamptz,
 incident_status text not null default 'active' check(incident_status in ('planned','active','cleared','cancelled')),
 incident_metadata jsonb not null default '{}', check(ends_at is null or ends_at>=starts_at)
);
create table public.npc_ride_requests (
 id uuid primary key default gen_random_uuid(), npc_id uuid not null references public.npc_profiles(id) on delete cascade,
 pickup_location_key text not null, destination_location_key text not null,
 ride_provider text not null default 'city_cab' check(ride_provider in ('city_cab','rideshare','npc_driver','friend_or_family')),
 request_status text not null default 'requested' check(request_status in ('requested','matched','driver_arriving','picked_up','in_transit','completed','cancelled','no_driver')),
 requested_at timestamptz not null default now(), matched_at timestamptz, pickup_at timestamptz, completed_at timestamptz,
 assigned_vehicle_id uuid references public.vehicles(id) on delete set null,
 estimated_pickup_at timestamptz, estimated_arrival_at timestamptz, fare_estimate numeric(12,2), ride_metadata jsonb not null default '{}',
 check(estimated_arrival_at is null or estimated_pickup_at is null or estimated_arrival_at>=estimated_pickup_at)
);

-- Query indexes and FK coverage.
create index npc_social_groups_city_idx on public.npc_social_groups(city_id);
create index npc_social_group_members_npc_idx on public.npc_social_group_members(npc_id,membership_status);
create index npc_social_interactions_pair_time_idx on public.npc_social_interactions(initiator_npc_id,target_npc_id,started_at desc);
create index npc_chat_participants_npc_idx on public.npc_chat_participants(npc_id);
create index npc_chat_turns_thread_sequence_idx on public.npc_chat_turns(thread_id,sequence_number);
create index npc_phone_sessions_caller_time_idx on public.npc_phone_sessions(caller_npc_id,started_at desc);
create index npc_inventory_items_npc_state_idx on public.npc_inventory_items(npc_id,carry_state);
create index npc_shopping_transactions_npc_time_idx on public.npc_shopping_transactions(npc_id,purchased_at desc);
create index transit_routes_agency_status_idx on public.transit_routes(agency_id,route_status);
create index transit_route_stops_route_sequence_idx on public.transit_route_stops(route_id,direction_key,stop_sequence);
create index transit_trips_route_service_idx on public.transit_trips(route_id,service_date,service_status);
create index transit_stop_times_trip_arrival_idx on public.transit_stop_times(trip_id,scheduled_arrival);
create index transit_stop_times_estimated_arrival_idx on public.transit_stop_times(estimated_arrival) where stop_status not in ('departed','skipped','cancelled');
create index transit_alerts_active_window_idx on public.transit_service_alerts(starts_at,ends_at,severity);
create index transit_positions_vehicle_observed_idx on public.transit_vehicle_positions(vehicle_key,observed_at desc);
create index rail_crossing_events_status_idx on public.rail_crossing_events(crossing_id,event_status);
create index road_incidents_active_window_idx on public.road_incidents(starts_at,ends_at,incident_status);
create index npc_ride_requests_status_idx on public.npc_ride_requests(request_status,requested_at);
create index npc_chat_turns_speaker_npc_idx on public.npc_chat_turns(speaker_npc_id);
create index npc_phone_sessions_callee_npc_idx on public.npc_phone_sessions(callee_npc_id);
create index npc_phone_sessions_thread_idx on public.npc_phone_sessions(thread_id);
create index npc_ride_requests_vehicle_idx on public.npc_ride_requests(assigned_vehicle_id);
create index npc_ride_requests_npc_idx on public.npc_ride_requests(npc_id);
create index npc_shopping_items_transaction_idx on public.npc_shopping_transaction_items(transaction_id);
create index npc_shopping_transactions_business_idx on public.npc_shopping_transactions(business_id);
create index npc_shopping_transactions_venue_idx on public.npc_shopping_transactions(venue_id);
create index npc_social_interactions_city_idx on public.npc_social_interactions(city_id);
create index npc_social_interactions_target_idx on public.npc_social_interactions(target_npc_id);
create index rail_crossing_events_trip_idx on public.rail_crossing_events(transit_trip_id);
create index rail_crossings_city_idx on public.rail_crossings(city_id);
create index road_incidents_city_idx on public.road_incidents(city_id);
create index transit_route_stops_stop_idx on public.transit_route_stops(stop_id);
create index transit_alerts_agency_idx on public.transit_service_alerts(agency_id);
create index transit_alerts_route_idx on public.transit_service_alerts(route_id);
create index transit_alerts_stop_idx on public.transit_service_alerts(stop_id);
create index transit_stop_times_route_stop_idx on public.transit_stop_times(route_stop_id);
create index transit_positions_next_stop_idx on public.transit_vehicle_positions(next_stop_id);
create index transit_positions_trip_idx on public.transit_vehicle_positions(trip_id);

-- RLS and service-role-only permissions for all new tables.
do $$
declare t text;
begin
 foreach t in array array[
 'npc_personality_profiles','npc_need_states','npc_lifestyle_preferences','npc_social_groups','npc_social_group_members',
 'npc_social_interactions','npc_chat_threads','npc_chat_participants','npc_chat_turns','npc_phone_sessions',
 'npc_inventory_items','npc_shopping_transactions','npc_shopping_transaction_items','transit_agencies','transit_routes',
 'transit_stops','transit_route_stops','transit_trips','transit_stop_times','transit_service_alerts',
 'transit_vehicle_positions','rail_crossings','rail_crossing_events','road_incidents','npc_ride_requests'
 ] loop
  execute format('alter table public.%I enable row level security',t);
  execute format('revoke all on public.%I from anon, authenticated',t);
  execute format('grant all on public.%I to service_role',t);
 end loop;
end $$;
