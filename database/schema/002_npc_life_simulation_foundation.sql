-- Hustle City NPC Life Simulation Foundation v1
-- Additive schema: extends npc_profiles without changing existing identity or memory tables.

create table public.npc_households (
  id uuid primary key default gen_random_uuid(),
  city_id uuid not null references public.cities(id) on delete cascade,
  household_key text not null unique,
  household_name text,
  home_property_id uuid references public.properties(id) on delete set null,
  home_neighborhood_id uuid references public.neighborhoods(id) on delete set null,
  home_location_key text not null,
  household_type text not null default 'family' check (household_type in ('single_person','family','roommates','multi_generational','shared','other')),
  household_metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.npc_household_members (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.npc_households(id) on delete cascade,
  npc_id uuid not null references public.npc_profiles(id) on delete cascade,
  household_role text not null default 'member',
  is_primary_guardian boolean not null default false,
  is_dependent boolean not null default false,
  member_status text not null default 'active' check (member_status in ('active','temporarily_away','moved_out','deceased')),
  joined_at timestamptz not null default now(),
  left_at timestamptz,
  member_metadata jsonb not null default '{}'::jsonb,
  unique (household_id, npc_id),
  unique (npc_id),
  check (left_at is null or left_at >= joined_at)
);

create table public.npc_schedule_templates (
  id uuid primary key default gen_random_uuid(),
  npc_id uuid not null references public.npc_profiles(id) on delete cascade,
  template_key text not null,
  template_name text not null,
  timezone_name text not null default 'America/Chicago',
  template_type text not null default 'weekly' check (template_type in ('weekly','school_term','holiday','seasonal','temporary','custom')),
  effective_from date,
  effective_until date,
  is_default boolean not null default false,
  is_active boolean not null default true,
  template_metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (npc_id, template_key),
  check (effective_until is null or effective_from is null or effective_until >= effective_from)
);

create table public.npc_schedule_entries (
  id uuid primary key default gen_random_uuid(),
  template_id uuid not null references public.npc_schedule_templates(id) on delete cascade,
  entry_key text not null,
  activity_type text not null check (activity_type in ('sleep','home','school','after_school','work','commute','meal','recreation','shopping','social','appointment','family','event','other')),
  activity_label text not null,
  recurrence_days smallint[] not null default array[1,2,3,4,5]::smallint[],
  start_time time not null,
  end_time time not null,
  priority smallint not null default 50 check (priority between 0 and 100),
  destination_key text not null,
  destination_property_id uuid references public.properties(id) on delete set null,
  destination_business_id uuid references public.businesses(id) on delete set null,
  destination_venue_id uuid references public.venues(id) on delete set null,
  travel_buffer_minutes integer not null default 15 check (travel_buffer_minutes between 0 and 360),
  requires_supervision boolean not null default false,
  entry_metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (template_id, entry_key),
  check (cardinality(recurrence_days) > 0),
  check (recurrence_days <@ array[0,1,2,3,4,5,6]::smallint[]),
  check (start_time <> end_time)
);

create table public.npc_employment_assignments (
  id uuid primary key default gen_random_uuid(),
  npc_id uuid not null references public.npc_profiles(id) on delete cascade,
  business_id uuid references public.businesses(id) on delete set null,
  workplace_property_id uuid references public.properties(id) on delete set null,
  employer_name text,
  job_title text not null,
  department text,
  employment_type text not null default 'full_time' check (employment_type in ('full_time','part_time','contract','temporary','seasonal','self_employed','gig','volunteer')),
  work_days smallint[] not null default array[1,2,3,4,5]::smallint[],
  shift_start time,
  shift_end time,
  break_rules jsonb not null default '{}'::jsonb,
  employment_status text not null default 'active' check (employment_status in ('active','leave','suspended','ended')),
  is_primary boolean not null default true,
  starts_on date,
  ends_on date,
  assignment_metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (cardinality(work_days) > 0),
  check (work_days <@ array[0,1,2,3,4,5,6]::smallint[]),
  check (shift_start is null or shift_end is null or shift_start <> shift_end),
  check (ends_on is null or starts_on is null or ends_on >= starts_on)
);

create table public.npc_education_enrollments (
  id uuid primary key default gen_random_uuid(),
  npc_id uuid not null references public.npc_profiles(id) on delete cascade,
  school_business_id uuid references public.businesses(id) on delete set null,
  school_property_id uuid references public.properties(id) on delete set null,
  school_key text not null,
  school_name text not null,
  school_type text not null check (school_type in ('daycare','preschool','elementary','middle','high_school','college','university','trade_school','after_school_program','other')),
  grade_level text,
  school_days smallint[] not null default array[1,2,3,4,5]::smallint[],
  school_start time,
  school_end time,
  after_school_plan text,
  enrollment_status text not null default 'enrolled' check (enrollment_status in ('enrolled','on_break','graduated','transferred','withdrawn')),
  starts_on date,
  ends_on date,
  enrollment_metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (cardinality(school_days) > 0),
  check (school_days <@ array[0,1,2,3,4,5,6]::smallint[]),
  check (school_start is null or school_end is null or school_start <> school_end),
  check (ends_on is null or starts_on is null or ends_on >= starts_on)
);

create table public.npc_mobility_profiles (
  npc_id uuid primary key references public.npc_profiles(id) on delete cascade,
  primary_mode text not null default 'walk' check (primary_mode in ('walk','bicycle','personal_vehicle','hcta_bus','him_rail','taxi_rideshare','passenger_ride','watercraft','mixed')),
  fallback_modes text[] not null default array['walk']::text[],
  vehicle_id uuid references public.vehicles(id) on delete set null,
  has_drivers_license boolean not null default false,
  can_drive boolean not null default false,
  transit_access jsonb not null default '{}'::jsonb,
  mobility_limits jsonb not null default '{}'::jsonb,
  preference_metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (fallback_modes <@ array['walk','bicycle','personal_vehicle','hcta_bus','him_rail','taxi_rideshare','passenger_ride','watercraft']::text[]),
  check (not can_drive or has_drivers_license)
);

create table public.npc_route_plans (
  id uuid primary key default gen_random_uuid(),
  npc_id uuid not null references public.npc_profiles(id) on delete cascade,
  schedule_entry_id uuid references public.npc_schedule_entries(id) on delete set null,
  route_key text,
  trip_purpose text not null,
  origin_key text not null,
  destination_key text not null,
  travel_mode text not null check (travel_mode in ('walk','bicycle','personal_vehicle','hcta_bus','him_rail','taxi_rideshare','passenger_ride','watercraft')),
  route_status text not null default 'planned' check (route_status in ('planned','boarding','in_transit','arrived','delayed','cancelled','failed')),
  planned_departure_at timestamptz,
  planned_arrival_at timestamptz,
  actual_departure_at timestamptz,
  actual_arrival_at timestamptz,
  estimated_duration_minutes integer check (estimated_duration_minutes is null or estimated_duration_minutes >= 0),
  route_geometry jsonb not null default '{}'::jsonb,
  route_metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (planned_arrival_at is null or planned_departure_at is null or planned_arrival_at >= planned_departure_at),
  check (actual_arrival_at is null or actual_departure_at is null or actual_arrival_at >= actual_departure_at)
);

create table public.npc_route_stops (
  id uuid primary key default gen_random_uuid(),
  route_plan_id uuid not null references public.npc_route_plans(id) on delete cascade,
  stop_order integer not null check (stop_order >= 0),
  stop_key text not null,
  stop_type text not null default 'waypoint' check (stop_type in ('origin','waypoint','transfer','pickup','dropoff','destination')),
  location_key text not null,
  arrival_at timestamptz,
  departure_at timestamptz,
  stop_metadata jsonb not null default '{}'::jsonb,
  unique (route_plan_id, stop_order),
  check (departure_at is null or arrival_at is null or departure_at >= arrival_at)
);

create table public.npc_activity_states (
  npc_id uuid primary key references public.npc_profiles(id) on delete cascade,
  activity_state text not null default 'uninitialized' check (activity_state in ('uninitialized','at_home','working','at_school','recreation','shopping','socializing','sleeping','traveling','waiting','in_event','unavailable','needs_recovery')),
  current_location_key text,
  current_schedule_entry_id uuid references public.npc_schedule_entries(id) on delete set null,
  current_route_plan_id uuid references public.npc_route_plans(id) on delete set null,
  state_started_at timestamptz not null default now(),
  last_validated_at timestamptz,
  state_metadata jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

create table public.npc_schedule_exceptions (
  id uuid primary key default gen_random_uuid(),
  npc_id uuid not null references public.npc_profiles(id) on delete cascade,
  exception_type text not null check (exception_type in ('holiday','school_closure','work_shift_change','sick_day','emergency','weather','transit_delay','road_closure','family_event','appointment','player_interaction','other')),
  starts_at timestamptz not null,
  ends_at timestamptz,
  override_activity text,
  override_location_key text,
  priority smallint not null default 75 check (priority between 0 and 100),
  resolution_status text not null default 'active' check (resolution_status in ('active','resolved','cancelled','expired')),
  exception_metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  check (ends_at is null or ends_at >= starts_at)
);

create table public.npc_simulation_profiles (
  npc_id uuid primary key references public.npc_profiles(id) on delete cascade,
  simulation_tier text not null default 'scheduled' check (simulation_tier in ('full','scheduled','background')),
  routine_enabled boolean not null default true,
  route_validation_enabled boolean not null default true,
  simulation_interval_seconds integer not null default 60 check (simulation_interval_seconds between 1 and 86400),
  next_simulation_at timestamptz,
  simulation_metadata jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

create index npc_households_city_idx on public.npc_households(city_id);
create index npc_household_members_household_idx on public.npc_household_members(household_id);
create index npc_schedule_templates_npc_active_idx on public.npc_schedule_templates(npc_id, is_active);
create index npc_schedule_entries_template_time_idx on public.npc_schedule_entries(template_id, start_time);
create index npc_employment_npc_status_idx on public.npc_employment_assignments(npc_id, employment_status);
create index npc_employment_business_idx on public.npc_employment_assignments(business_id);
create index npc_education_npc_status_idx on public.npc_education_enrollments(npc_id, enrollment_status);
create index npc_route_plans_npc_status_idx on public.npc_route_plans(npc_id, route_status);
create index npc_route_plans_departure_idx on public.npc_route_plans(planned_departure_at) where route_status in ('planned','boarding','in_transit','delayed');
create index npc_route_stops_plan_order_idx on public.npc_route_stops(route_plan_id, stop_order);
create index npc_activity_states_location_idx on public.npc_activity_states(current_location_key);
create index npc_activity_states_state_idx on public.npc_activity_states(activity_state);
create index npc_schedule_exceptions_npc_window_idx on public.npc_schedule_exceptions(npc_id, starts_at, ends_at);
create index npc_simulation_profiles_next_idx on public.npc_simulation_profiles(next_simulation_at) where routine_enabled;

alter table public.npc_households enable row level security;
alter table public.npc_household_members enable row level security;
alter table public.npc_schedule_templates enable row level security;
alter table public.npc_schedule_entries enable row level security;
alter table public.npc_employment_assignments enable row level security;
alter table public.npc_education_enrollments enable row level security;
alter table public.npc_mobility_profiles enable row level security;
alter table public.npc_route_plans enable row level security;
alter table public.npc_route_stops enable row level security;
alter table public.npc_activity_states enable row level security;
alter table public.npc_schedule_exceptions enable row level security;
alter table public.npc_simulation_profiles enable row level security;

revoke all on public.npc_households, public.npc_household_members, public.npc_schedule_templates,
  public.npc_schedule_entries, public.npc_employment_assignments, public.npc_education_enrollments,
  public.npc_mobility_profiles, public.npc_route_plans, public.npc_route_stops,
  public.npc_activity_states, public.npc_schedule_exceptions, public.npc_simulation_profiles
from anon, authenticated;

grant all on public.npc_households, public.npc_household_members, public.npc_schedule_templates,
  public.npc_schedule_entries, public.npc_employment_assignments, public.npc_education_enrollments,
  public.npc_mobility_profiles, public.npc_route_plans, public.npc_route_stops,
  public.npc_activity_states, public.npc_schedule_exceptions, public.npc_simulation_profiles
to service_role;

 
-- Integrity and foreign-key index follow-up (applied as npc_life_simulation_integrity_indexes_v1).
alter table public.npc_household_members
  drop constraint if exists npc_household_members_npc_id_key;

create unique index npc_household_members_one_active_idx
  on public.npc_household_members(npc_id)
  where member_status in ('active','temporarily_away');

create unique index npc_schedule_templates_one_default_active_idx
  on public.npc_schedule_templates(npc_id)
  where is_default and is_active;

create unique index npc_employment_one_primary_active_idx
  on public.npc_employment_assignments(npc_id)
  where is_primary and employment_status = 'active';

create index npc_activity_states_current_route_idx on public.npc_activity_states(current_route_plan_id);
create index npc_activity_states_current_schedule_idx on public.npc_activity_states(current_schedule_entry_id);
create index npc_education_school_business_idx on public.npc_education_enrollments(school_business_id);
create index npc_education_school_property_idx on public.npc_education_enrollments(school_property_id);
create index npc_employment_workplace_property_idx on public.npc_employment_assignments(workplace_property_id);
create index npc_households_home_neighborhood_idx on public.npc_households(home_neighborhood_id);
create index npc_households_home_property_idx on public.npc_households(home_property_id);
create index npc_mobility_vehicle_idx on public.npc_mobility_profiles(vehicle_id);
create index npc_route_plans_schedule_entry_idx on public.npc_route_plans(schedule_entry_id);
create index npc_schedule_entries_destination_business_idx on public.npc_schedule_entries(destination_business_id);
create index npc_schedule_entries_destination_property_idx on public.npc_schedule_entries(destination_property_id);
create index npc_schedule_entries_destination_venue_idx on public.npc_schedule_entries(destination_venue_id);
