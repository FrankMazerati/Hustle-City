-- Hustle City core schema draft.
-- Review only: do not apply until the correct Supabase project is confirmed
-- and the creator approves the schema. Generate the real migration with the
-- Supabase CLI so migration history is tracked correctly.
--
-- RLS is enabled on every application table. No broad client policies are
-- created here; access remains deny-by-default pending policy design.

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text unique,
  display_name text,
  avatar_asset_id text,
  bio text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.cities (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  name text not null,
  theme_key text,
  description text,
  is_available boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.player_characters (
  id uuid primary key default gen_random_uuid(),
  player_id uuid not null references public.profiles(id) on delete cascade,
  city_id uuid references public.cities(id) on delete set null,
  character_name text,
  appearance jsonb not null default '{}'::jsonb,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists player_characters_player_idx on public.player_characters(player_id);

create table if not exists public.player_city_unlocks (
  player_id uuid not null references public.profiles(id) on delete cascade,
  city_id uuid not null references public.cities(id) on delete cascade,
  unlocked_at timestamptz not null default now(),
  unlock_source text,
  primary key (player_id, city_id)
);

create table if not exists public.player_home_cities (
  player_id uuid primary key references public.profiles(id) on delete cascade,
  city_id uuid not null references public.cities(id) on delete restrict,
  selected_at timestamptz not null default now()
);

create table if not exists public.districts (
  id uuid primary key default gen_random_uuid(),
  city_id uuid not null references public.cities(id) on delete cascade,
  slug text not null,
  name text not null,
  district_order integer,
  map_metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  unique (city_id, slug),
  unique (city_id, district_order)
);

create table if not exists public.neighborhoods (
  id uuid primary key default gen_random_uuid(),
  city_id uuid not null references public.cities(id) on delete cascade,
  district_id uuid references public.districts(id) on delete set null,
  slug text not null,
  name text not null,
  master_grid_x integer check (master_grid_x between 1 and 7),
  master_grid_y integer check (master_grid_y between 1 and 7),
  boundary_metadata jsonb not null default '{}'::jsonb,
  expansion_status text not null default 'planned'
    check (expansion_status in ('planned','available','claimed','active','full','archived')),
  created_at timestamptz not null default now(),
  unique (city_id, slug)
);

-- Ownership and residency are deliberately different tables.
create table if not exists public.neighborhood_ownership (
  id uuid primary key default gen_random_uuid(),
  neighborhood_id uuid not null unique references public.neighborhoods(id) on delete cascade,
  owner_player_id uuid not null references public.profiles(id) on delete restrict,
  founder_player_id uuid not null references public.profiles(id) on delete restrict,
  claimed_at timestamptz not null default now(),
  ownership_status text not null default 'active'
    check (ownership_status in ('active','transferred','relinquished','suspended'))
);
create index if not exists neighborhood_ownership_owner_idx on public.neighborhood_ownership(owner_player_id);

create table if not exists public.neighborhood_residencies (
  id uuid primary key default gen_random_uuid(),
  neighborhood_id uuid not null references public.neighborhoods(id) on delete cascade,
  player_id uuid not null references public.profiles(id) on delete cascade,
  residency_status text not null default 'resident'
    check (residency_status in ('resident','visitor','former_resident')),
  started_at timestamptz not null default now(),
  ended_at timestamptz,
  unique (neighborhood_id, player_id),
  check (ended_at is null or ended_at >= started_at)
);

create table if not exists public.city_blocks (
  id uuid primary key default gen_random_uuid(),
  neighborhood_id uuid not null references public.neighborhoods(id) on delete cascade,
  grid_x integer not null check (grid_x between 1 and 5),
  grid_y integer not null check (grid_y between 1 and 5),
  block_name text,
  world_metadata jsonb not null default '{}'::jsonb,
  activation_status text not null default 'planned'
    check (activation_status in ('planned','ambient','interactive','under_construction','archived')),
  unique (neighborhood_id, grid_x, grid_y)
);

create table if not exists public.crews (
  id uuid primary key default gen_random_uuid(),
  city_id uuid references public.cities(id) on delete set null,
  name text not null,
  slug text not null unique,
  description text,
  founded_by_player_id uuid references public.profiles(id) on delete set null,
  headquarters_neighborhood_id uuid references public.neighborhoods(id) on delete set null,
  crew_status text not null default 'active'
    check (crew_status in ('active','inactive','disbanded')),
  created_at timestamptz not null default now()
);

create table if not exists public.crew_memberships (
  id uuid primary key default gen_random_uuid(),
  crew_id uuid not null references public.crews(id) on delete cascade,
  player_id uuid not null references public.profiles(id) on delete cascade,
  membership_status text not null default 'active'
    check (membership_status in ('invited','active','paused','left','removed')),
  joined_at timestamptz,
  ended_at timestamptz,
  unique (crew_id, player_id),
  check (ended_at is null or joined_at is null or ended_at >= joined_at)
);

create table if not exists public.crew_leadership (
  id uuid primary key default gen_random_uuid(),
  crew_id uuid not null references public.crews(id) on delete cascade,
  player_id uuid not null references public.profiles(id) on delete restrict,
  leadership_role text not null,
  appointed_at timestamptz not null default now(),
  ended_at timestamptz,
  check (ended_at is null or ended_at >= appointed_at)
);
create index if not exists crew_leadership_active_idx on public.crew_leadership(crew_id, player_id) where ended_at is null;

create table if not exists public.properties (
  id uuid primary key default gen_random_uuid(),
  city_id uuid not null references public.cities(id) on delete cascade,
  neighborhood_id uuid references public.neighborhoods(id) on delete set null,
  city_block_id uuid references public.city_blocks(id) on delete set null,
  name text not null,
  property_type text not null,
  property_status text not null default 'available'
    check (property_status in ('planned','available','owned','leased','inactive')),
  world_asset_key text,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table if not exists public.property_ownership (
  id uuid primary key default gen_random_uuid(),
  property_id uuid not null references public.properties(id) on delete cascade,
  player_id uuid not null references public.profiles(id) on delete restrict,
  ownership_share numeric(5,2) not null default 100 check (ownership_share > 0 and ownership_share <= 100),
  acquired_at timestamptz not null default now(),
  released_at timestamptz,
  check (released_at is null or released_at >= acquired_at)
);

create table if not exists public.businesses (
  id uuid primary key default gen_random_uuid(),
  city_id uuid not null references public.cities(id) on delete cascade,
  property_id uuid references public.properties(id) on delete set null,
  name text not null,
  business_type text not null,
  business_status text not null default 'planned'
    check (business_status in ('planned','open','closed','suspended')),
  operating_data jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table if not exists public.business_ownership (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses(id) on delete cascade,
  player_id uuid not null references public.profiles(id) on delete restrict,
  ownership_share numeric(5,2) not null default 100 check (ownership_share > 0 and ownership_share <= 100),
  acquired_at timestamptz not null default now(),
  released_at timestamptz,
  check (released_at is null or released_at >= acquired_at)
);

-- Three distinct currencies. The ledger, not a client-supplied balance, is authoritative.
create table if not exists public.wallet_accounts (
  id uuid primary key default gen_random_uuid(),
  player_id uuid references public.profiles(id) on delete cascade,
  crew_id uuid references public.crews(id) on delete cascade,
  currency_code text not null check (currency_code in ('HUSTLE_MONEY','POKER_CHIPS','WINGS','DIAMONDS')),
  created_at timestamptz not null default now(),
  check ((player_id is not null and crew_id is null) or (player_id is null and crew_id is not null))
);
create unique index if not exists wallet_accounts_player_currency_uq on public.wallet_accounts(player_id, currency_code) where player_id is not null;
create unique index if not exists wallet_accounts_crew_currency_uq on public.wallet_accounts(crew_id, currency_code) where crew_id is not null;

create table if not exists public.wallet_transactions (
  id uuid primary key default gen_random_uuid(),
  idempotency_key text not null unique,
  transaction_type text not null,
  transaction_status text not null default 'posted'
    check (transaction_status in ('pending','posted','reversed','rejected')),
  source_reference text,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table if not exists public.wallet_entries (
  id uuid primary key default gen_random_uuid(),
  transaction_id uuid not null references public.wallet_transactions(id) on delete restrict,
  wallet_account_id uuid not null references public.wallet_accounts(id) on delete restrict,
  amount_delta bigint not null check (amount_delta <> 0),
  created_at timestamptz not null default now()
);
create index if not exists wallet_entries_account_created_idx on public.wallet_entries(wallet_account_id, created_at desc);

create table if not exists public.inventory_items (
  id uuid primary key default gen_random_uuid(),
  item_key text not null unique,
  display_name text not null,
  item_category text not null,
  item_metadata jsonb not null default '{}'::jsonb,
  is_tradeable boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.player_inventory (
  id uuid primary key default gen_random_uuid(),
  player_id uuid not null references public.profiles(id) on delete cascade,
  item_id uuid not null references public.inventory_items(id) on delete restrict,
  quantity integer not null default 1 check (quantity > 0),
  acquired_at timestamptz not null default now(),
  unique (player_id, item_id)
);

create table if not exists public.collectible_cards (
  id uuid primary key default gen_random_uuid(),
  card_key text not null unique,
  collection_name text,
  display_name text not null,
  rarity text,
  card_metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table if not exists public.player_cards (
  id uuid primary key default gen_random_uuid(),
  player_id uuid not null references public.profiles(id) on delete cascade,
  card_id uuid not null references public.collectible_cards(id) on delete restrict,
  quantity integer not null default 1 check (quantity > 0),
  acquired_at timestamptz not null default now(),
  unique (player_id, card_id)
);

create table if not exists public.card_packs (
  id uuid primary key default gen_random_uuid(),
  pack_key text not null unique,
  display_name text not null,
  collection_name text,
  pack_metadata jsonb not null default '{}'::jsonb,
  is_available boolean not null default false
);

create table if not exists public.venues (
  id uuid primary key default gen_random_uuid(),
  city_id uuid not null references public.cities(id) on delete cascade,
  neighborhood_id uuid references public.neighborhoods(id) on delete set null,
  property_id uuid references public.properties(id) on delete set null,
  venue_key text not null unique,
  name text not null,
  venue_type text not null,
  venue_status text not null default 'planned'
    check (venue_status in ('planned','open','closed','maintenance')),
  capacity integer check (capacity is null or capacity >= 0),
  venue_metadata jsonb not null default '{}'::jsonb
);

-- The location's five collectible pack slots are represented as slots 1 through 5.
create table if not exists public.card_pack_placements (
  id uuid primary key default gen_random_uuid(),
  venue_id uuid not null references public.venues(id) on delete cascade,
  card_pack_id uuid not null references public.card_packs(id) on delete restrict,
  pack_slot smallint not null check (pack_slot between 1 and 5),
  is_active boolean not null default true,
  unique (venue_id, pack_slot),
  unique (venue_id, card_pack_id)
);

create table if not exists public.venue_presence (
  id uuid primary key default gen_random_uuid(),
  venue_id uuid not null references public.venues(id) on delete cascade,
  player_id uuid not null references public.profiles(id) on delete cascade,
  entered_at timestamptz not null default now(),
  exited_at timestamptz,
  presence_state text not null default 'present' check (presence_state in ('present','away','exited')),
  check (exited_at is null or exited_at >= entered_at)
);
create index if not exists venue_presence_active_idx on public.venue_presence(venue_id, player_id) where exited_at is null;

create table if not exists public.venue_tables (
  id uuid primary key default gen_random_uuid(),
  venue_id uuid not null references public.venues(id) on delete cascade,
  table_key text not null,
  activity_type text not null,
  seat_capacity smallint not null check (seat_capacity > 0),
  table_status text not null default 'available' check (table_status in ('available','in_use','disabled')),
  unique (venue_id, table_key)
);

create table if not exists public.table_seats (
  id uuid primary key default gen_random_uuid(),
  venue_table_id uuid not null references public.venue_tables(id) on delete cascade,
  seat_number smallint not null check (seat_number > 0),
  player_id uuid references public.profiles(id) on delete set null,
  seat_status text not null default 'available' check (seat_status in ('available','reserved','occupied','blocked')),
  occupied_at timestamptz,
  unique (venue_table_id, seat_number)
);

create table if not exists public.social_conversations (
  id uuid primary key default gen_random_uuid(),
  conversation_type text not null check (conversation_type in ('private','group','crew','nearby','table')),
  created_by_player_id uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now()
);

create table if not exists public.conversation_participants (
  conversation_id uuid not null references public.social_conversations(id) on delete cascade,
  player_id uuid not null references public.profiles(id) on delete cascade,
  joined_at timestamptz not null default now(),
  left_at timestamptz,
  primary key (conversation_id, player_id)
);

create table if not exists public.messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.social_conversations(id) on delete cascade,
  sender_player_id uuid not null references public.profiles(id) on delete restrict,
  message_body text not null,
  created_at timestamptz not null default now(),
  edited_at timestamptz,
  deleted_at timestamptz
);
create index if not exists messages_conversation_created_idx on public.messages(conversation_id, created_at desc);

create table if not exists public.contact_exchange_requests (
  id uuid primary key default gen_random_uuid(),
  requester_player_id uuid not null references public.profiles(id) on delete cascade,
  recipient_player_id uuid not null references public.profiles(id) on delete cascade,
  request_status text not null default 'pending' check (request_status in ('pending','accepted','declined','cancelled')),
  created_at timestamptz not null default now(),
  responded_at timestamptz,
  check (requester_player_id <> recipient_player_id)
);

create table if not exists public.city_events (
  id uuid primary key default gen_random_uuid(),
  city_id uuid not null references public.cities(id) on delete cascade,
  venue_id uuid references public.venues(id) on delete set null,
  event_key text not null unique,
  name text not null,
  event_type text not null,
  event_status text not null default 'scheduled' check (event_status in ('draft','scheduled','live','completed','cancelled')),
  starts_at timestamptz,
  ends_at timestamptz,
  event_metadata jsonb not null default '{}'::jsonb,
  check (ends_at is null or starts_at is null or ends_at >= starts_at)
);

create table if not exists public.event_participants (
  event_id uuid not null references public.city_events(id) on delete cascade,
  player_id uuid not null references public.profiles(id) on delete cascade,
  participation_status text not null default 'joined' check (participation_status in ('interested','joined','watching','left')),
  joined_at timestamptz not null default now(),
  primary key (event_id, player_id)
);

create table if not exists public.vehicles (
  id uuid primary key default gen_random_uuid(),
  city_id uuid not null references public.cities(id) on delete cascade,
  vehicle_key text not null unique,
  display_name text not null,
  vehicle_type text not null,
  capacity smallint check (capacity is null or capacity >= 0),
  vehicle_metadata jsonb not null default '{}'::jsonb
);

create table if not exists public.vehicle_ownership (
  id uuid primary key default gen_random_uuid(),
  vehicle_id uuid not null references public.vehicles(id) on delete cascade,
  player_id uuid not null references public.profiles(id) on delete restrict,
  acquired_at timestamptz not null default now(),
  released_at timestamptz
);

create table if not exists public.travel_trips (
  id uuid primary key default gen_random_uuid(),
  city_id uuid not null references public.cities(id) on delete cascade,
  requested_by_player_id uuid not null references public.profiles(id) on delete restrict,
  vehicle_id uuid references public.vehicles(id) on delete set null,
  origin_key text not null,
  destination_key text not null,
  travel_mode text not null,
  trip_status text not null default 'requested'
    check (trip_status in ('requested','validated','boarding','in_progress','arrived','cancelled','recovered')),
  requested_at timestamptz not null default now(),
  completed_at timestamptz,
  trip_metadata jsonb not null default '{}'::jsonb,
  check (origin_key <> destination_key)
);

-- RLS is on for all public application tables. Table-specific policies are
-- intentionally deferred until the trusted server boundary is designed.
alter table public.profiles enable row level security;
alter table public.cities enable row level security;
alter table public.player_characters enable row level security;
alter table public.player_city_unlocks enable row level security;
alter table public.player_home_cities enable row level security;
alter table public.districts enable row level security;
alter table public.neighborhoods enable row level security;
alter table public.neighborhood_ownership enable row level security;
alter table public.neighborhood_residencies enable row level security;
alter table public.city_blocks enable row level security;
alter table public.crews enable row level security;
alter table public.crew_memberships enable row level security;
alter table public.crew_leadership enable row level security;
alter table public.properties enable row level security;
alter table public.property_ownership enable row level security;
alter table public.businesses enable row level security;
alter table public.business_ownership enable row level security;
alter table public.wallet_accounts enable row level security;
alter table public.wallet_transactions enable row level security;
alter table public.wallet_entries enable row level security;
alter table public.inventory_items enable row level security;
alter table public.player_inventory enable row level security;
alter table public.collectible_cards enable row level security;
alter table public.player_cards enable row level security;
alter table public.card_packs enable row level security;
alter table public.venues enable row level security;
alter table public.card_pack_placements enable row level security;
alter table public.venue_presence enable row level security;
alter table public.venue_tables enable row level security;
alter table public.table_seats enable row level security;
alter table public.social_conversations enable row level security;
alter table public.conversation_participants enable row level security;
alter table public.messages enable row level security;
alter table public.contact_exchange_requests enable row level security;
alter table public.city_events enable row level security;
alter table public.event_participants enable row level security;
alter table public.vehicles enable row level security;
alter table public.vehicle_ownership enable row level security;
alter table public.travel_trips enable row level security;


-- ---------------------------------------------------------------------------
-- World Intelligence foundation: persistent world, NPC memory, provenance,
-- player-specific discovery, choices, story continuity and mission outcomes.
-- All records are scoped and provenance-aware; NPC belief is not canonical truth.
-- ---------------------------------------------------------------------------

create table public.world_scopes (
  id uuid primary key default gen_random_uuid(),
  parent_scope_id uuid references public.world_scopes(id) on delete set null,
  scope_type text not null check (scope_type in ('world','city','district','location','character','story_arc','mission','player')),
  scope_key text not null unique,
  display_name text not null,
  scope_metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table public.npc_profiles (
  id uuid primary key default gen_random_uuid(),
  npc_key text not null unique,
  city_id uuid references public.cities(id) on delete set null,
  district_id uuid references public.districts(id) on delete set null,
  world_scope_id uuid references public.world_scopes(id) on delete set null,
  display_name text not null,
  occupation text,
  narrative_role text,
  character_status text not null default 'active' check (character_status in ('active','inactive','missing','deceased','unknown')),
  canonical_truth jsonb not null default '{}'::jsonb,
  public_profile jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index npc_profiles_city_district_idx on public.npc_profiles(city_id,district_id);

create table public.evidence_sources (
  id uuid primary key default gen_random_uuid(),
  source_key text unique,
  source_type text not null check (source_type in ('firsthand','document','recording','physical_evidence','public_report','rumor','inference','system_event','player_observation','other')),
  source_scope_id uuid references public.world_scopes(id) on delete set null,
  origin_entity_type text,
  origin_entity_id uuid,
  reliability numeric(5,4) check (reliability is null or reliability between 0 and 1),
  provenance jsonb not null default '{}'::jsonb,
  source_metadata jsonb not null default '{}'::jsonb,
  observed_at timestamptz,
  created_at timestamptz not null default now()
);

create table public.npc_memory_records (
  id uuid primary key default gen_random_uuid(),
  npc_id uuid not null references public.npc_profiles(id) on delete cascade,
  memory_key text,
  memory_type text not null check (memory_type in ('event','person','relationship','fact','rumor','instruction','experience','goal','secret','other')),
  memory_content jsonb not null,
  source_evidence_id uuid references public.evidence_sources(id) on delete set null,
  scope_id uuid references public.world_scopes(id) on delete set null,
  confidence numeric(5,4) not null default 0.5 check (confidence between 0 and 1),
  memory_visibility text not null default 'private' check (memory_visibility in ('private','shareable','public','restricted')),
  learned_at timestamptz not null default now(),
  expires_at timestamptz,
  created_at timestamptz not null default now()
);
create index npc_memory_npc_learned_idx on public.npc_memory_records(npc_id,learned_at desc);
create index npc_memory_scope_idx on public.npc_memory_records(scope_id);

create table public.npc_relationships (
  id uuid primary key default gen_random_uuid(),
  source_npc_id uuid not null references public.npc_profiles(id) on delete cascade,
  target_npc_id uuid references public.npc_profiles(id) on delete cascade,
  target_player_id uuid references public.profiles(id) on delete cascade,
  relationship_type text not null,
  relationship_status text not null default 'active' check (relationship_status in ('active','strained','inactive','ended','unknown')),
  trust_score numeric(6,2) not null default 0,
  respect_score numeric(6,2) not null default 0,
  familiarity_score numeric(6,2) not null default 0,
  relationship_metadata jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  check ((target_npc_id is not null and target_player_id is null) or (target_npc_id is null and target_player_id is not null)),
  check (target_npc_id is null or target_npc_id <> source_npc_id)
);
create unique index npc_relationship_npc_pair_uq on public.npc_relationships(source_npc_id,target_npc_id) where target_npc_id is not null;
create unique index npc_relationship_player_pair_uq on public.npc_relationships(source_npc_id,target_player_id) where target_player_id is not null;

create table public.knowledge_claims (
  id uuid primary key default gen_random_uuid(),
  claim_key text not null unique,
  subject_type text not null,
  subject_key text not null,
  claim_text text not null,
  claim_status text not null default 'unverified' check (claim_status in ('unverified','supported','verified','disputed','false','unknown','superseded')),
  canonical_truth_status text not null default 'not_established' check (canonical_truth_status in ('not_established','canonical','non_canonical')),
  scope_id uuid references public.world_scopes(id) on delete set null,
  asserted_by_npc_id uuid references public.npc_profiles(id) on delete set null,
  confidence numeric(5,4) check (confidence is null or confidence between 0 and 1),
  claim_metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index knowledge_claims_subject_idx on public.knowledge_claims(subject_type,subject_key);

create table public.knowledge_claim_evidence (
  claim_id uuid not null references public.knowledge_claims(id) on delete cascade,
  evidence_source_id uuid not null references public.evidence_sources(id) on delete cascade,
  support_type text not null check (support_type in ('supports','contradicts','contextualizes','derived_from')),
  notes text,
  created_at timestamptz not null default now(),
  primary key (claim_id,evidence_source_id,support_type)
);

create table public.player_discoveries (
  id uuid primary key default gen_random_uuid(),
  player_id uuid not null references public.profiles(id) on delete cascade,
  claim_id uuid not null references public.knowledge_claims(id) on delete cascade,
  discovery_status text not null default 'unreviewed' check (discovery_status in ('unreviewed','accepted','questioned','rejected','resolved')),
  player_confidence numeric(5,4) check (player_confidence is null or player_confidence between 0 and 1),
  discovery_context jsonb not null default '{}'::jsonb,
  first_discovered_at timestamptz not null default now(),
  last_updated_at timestamptz not null default now(),
  unique(player_id,claim_id)
);
create index player_discoveries_player_idx on public.player_discoveries(player_id,first_discovered_at desc);

create table public.player_decisions (
  id uuid primary key default gen_random_uuid(),
  player_id uuid not null references public.profiles(id) on delete cascade,
  scope_id uuid references public.world_scopes(id) on delete set null,
  decision_key text not null,
  choice_key text not null,
  idempotency_key text not null unique,
  decision_context jsonb not null default '{}'::jsonb,
  resulting_state jsonb not null default '{}'::jsonb,
  decided_at timestamptz not null default now()
);
create index player_decisions_player_scope_idx on public.player_decisions(player_id,scope_id,decided_at desc);

create table public.world_events (
  id uuid primary key default gen_random_uuid(),
  event_key text not null unique,
  city_id uuid references public.cities(id) on delete set null,
  district_id uuid references public.districts(id) on delete set null,
  scope_id uuid references public.world_scopes(id) on delete set null,
  event_type text not null,
  event_status text not null default 'scheduled' check (event_status in ('draft','scheduled','active','completed','cancelled','archived')),
  canonical_event boolean not null default false,
  starts_at timestamptz,
  ends_at timestamptz,
  event_payload jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  check (ends_at is null or starts_at is null or ends_at >= starts_at)
);
create index world_events_city_time_idx on public.world_events(city_id,starts_at);

create table public.world_event_scopes (
  event_id uuid not null references public.world_events(id) on delete cascade,
  scope_id uuid not null references public.world_scopes(id) on delete cascade,
  relationship text not null default 'involves',
  primary key(event_id,scope_id)
);

create table public.story_arcs (
  id uuid primary key default gen_random_uuid(),
  arc_key text not null unique,
  city_id uuid references public.cities(id) on delete set null,
  title text not null,
  arc_status text not null default 'planned' check (arc_status in ('planned','active','paused','completed','archived')),
  reveal_boundary jsonb not null default '{}'::jsonb,
  continuity_metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.story_nodes (
  id uuid primary key default gen_random_uuid(),
  story_arc_id uuid not null references public.story_arcs(id) on delete cascade,
  node_key text not null,
  node_type text not null check (node_type in ('clue','encounter','mission','decision','reveal','event','conversation','location_unlock','other')),
  node_status text not null default 'planned' check (node_status in ('planned','available','active','completed','hidden','disabled')),
  prerequisites jsonb not null default '{}'::jsonb,
  access_conditions jsonb not null default '{}'::jsonb,
  node_payload jsonb not null default '{}'::jsonb,
  unique(story_arc_id,node_key)
);

create table public.npc_encounters (
  id uuid primary key default gen_random_uuid(),
  player_id uuid not null references public.profiles(id) on delete cascade,
  npc_id uuid not null references public.npc_profiles(id) on delete cascade,
  world_event_id uuid references public.world_events(id) on delete set null,
  story_node_id uuid references public.story_nodes(id) on delete set null,
  encounter_type text not null,
  encounter_context jsonb not null default '{}'::jsonb,
  encounter_outcome jsonb not null default '{}'::jsonb,
  encountered_at timestamptz not null default now()
);
create index npc_encounters_player_time_idx on public.npc_encounters(player_id,encountered_at desc);
create index npc_encounters_npc_time_idx on public.npc_encounters(npc_id,encountered_at desc);

create table public.mission_instances (
  id uuid primary key default gen_random_uuid(),
  player_id uuid not null references public.profiles(id) on delete cascade,
  city_id uuid references public.cities(id) on delete set null,
  district_id uuid references public.districts(id) on delete set null,
  mission_key text not null,
  mission_status text not null default 'available' check (mission_status in ('available','active','completed','failed','abandoned','locked')),
  current_card smallint not null default 1 check (current_card between 1 and 6),
  score_total integer not null default 0 check (score_total >= 0),
  mission_state jsonb not null default '{}'::jsonb,
  started_at timestamptz,
  completed_at timestamptz,
  created_at timestamptz not null default now()
);
create index mission_instances_player_idx on public.mission_instances(player_id,created_at desc);

create table public.mission_card_results (
  id uuid primary key default gen_random_uuid(),
  mission_instance_id uuid not null references public.mission_instances(id) on delete cascade,
  card_number smallint not null check (card_number between 1 and 6),
  choice_key text not null,
  result_band text not null check (result_band in ('wrong','middle','right')),
  points smallint not null check (points in (0,50,100)),
  result_metadata jsonb not null default '{}'::jsonb,
  resolved_at timestamptz not null default now(),
  unique(mission_instance_id,card_number)
);

create table public.player_blocks (
  blocker_player_id uuid not null references public.profiles(id) on delete cascade,
  blocked_player_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key(blocker_player_id,blocked_player_id),
  check(blocker_player_id <> blocked_player_id)
);

create table public.moderation_reports (
  id uuid primary key default gen_random_uuid(),
  reporter_player_id uuid references public.profiles(id) on delete set null,
  reported_player_id uuid references public.profiles(id) on delete set null,
  report_category text not null,
  report_status text not null default 'open' check (report_status in ('open','reviewing','actioned','dismissed','closed')),
  report_details jsonb not null default '{}'::jsonb,
  reviewed_by text,
  created_at timestamptz not null default now(),
  reviewed_at timestamptz
);

-- RLS for the added World Intelligence and safety tables.
alter table public.world_scopes enable row level security;
alter table public.npc_profiles enable row level security;
alter table public.evidence_sources enable row level security;
alter table public.npc_memory_records enable row level security;
alter table public.npc_relationships enable row level security;
alter table public.knowledge_claims enable row level security;
alter table public.knowledge_claim_evidence enable row level security;
alter table public.player_discoveries enable row level security;
alter table public.player_decisions enable row level security;
alter table public.world_events enable row level security;
alter table public.world_event_scopes enable row level security;
alter table public.story_arcs enable row level security;
alter table public.story_nodes enable row level security;
alter table public.npc_encounters enable row level security;
alter table public.mission_instances enable row level security;
alter table public.mission_card_results enable row level security;
alter table public.player_blocks enable row level security;
alter table public.moderation_reports enable row level security;

-- Server-only bootstrap: no anon/authenticated table grants or client policies.
-- The trusted game backend uses service_role; never ship that key to clients.
revoke all privileges on all tables in schema public from anon, authenticated;
grant all privileges on all tables in schema public to service_role;

-- Schema version marker for deployment verification and future upgrades.
create table public.hustle_city_schema_versions (
  version_key text primary key,
  description text not null,
  applied_at timestamptz not null default now()
);
alter table public.hustle_city_schema_versions enable row level security;
revoke all privileges on public.hustle_city_schema_versions from anon, authenticated;
grant all privileges on public.hustle_city_schema_versions to service_role;
insert into public.hustle_city_schema_versions(version_key,description)
values ('20261201_foundation_v1','Core game schema and World Intelligence foundation');

-- Seed only approved canonical Hustle City identity and twelve districts.
insert into public.cities(slug,name,theme_key,description,is_available)
values ('hustle-city','Hustle City','hustle_city','The flagship living city of Hustle City.',true)
on conflict (slug) do update set name=excluded.name, theme_key=excluded.theme_key, is_available=true;

insert into public.districts(city_id,slug,name,district_order)
select c.id,v.slug,v.name,v.sort_order
from public.cities c
cross join (values
 ('entertainment','Entertainment',1),
 ('downtown','Downtown',2),
 ('hustle','Hustle',3),
 ('trappa','Trappa',4),
 ('transportation','Transportation',5),
 ('swagger','Swagger',6),
 ('diamond','Diamond',7),
 ('medical','Medical',8),
 ('after-hours','After Hours',9),
 ('industrial','Industrial',10),
 ('information','Information',11),
 ('twelve','TWELVE',12)
) as v(slug,name,sort_order)
where c.slug='hustle-city'
on conflict (city_id,slug) do update set name=excluded.name,district_order=excluded.district_order;

-- Create canonical scope records without assuming names or details for NPCs,
-- neighborhoods, buildings, or unresolved story reveals.
insert into public.world_scopes(scope_type,scope_key,display_name)
values ('world','hustle-city-world','Hustle City World')
on conflict (scope_key) do nothing;

insert into public.world_scopes(parent_scope_id,scope_type,scope_key,display_name)
select ws.id,'city','city:hustle-city','Hustle City'
from public.world_scopes ws where ws.scope_key='hustle-city-world'
on conflict (scope_key) do nothing;

insert into public.world_scopes(parent_scope_id,scope_type,scope_key,display_name)
select city_scope.id,'district','district:'||d.slug,d.name
from public.districts d
join public.cities c on c.id=d.city_id and c.slug='hustle-city'
join public.world_scopes city_scope on city_scope.scope_key='city:hustle-city'
on conflict (scope_key) do nothing;
