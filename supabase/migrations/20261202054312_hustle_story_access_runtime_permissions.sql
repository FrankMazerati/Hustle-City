
grant usage on schema private to service_role;
grant execute on function private.hustle_eval_story_condition(uuid,jsonb) to service_role;
create or replace function private.hustle_eval_story_condition(p_player uuid,p_condition jsonb) returns boolean language plpgsql stable security definer set search_path='' as $$
declare kind text; child jsonb; min_value numeric; city uuid;
begin
 if p_condition is null or p_condition='{}'::jsonb then return true; end if;
 if jsonb_typeof(p_condition)<>'object' then return false; end if;
 if p_condition ? 'all' then
  if jsonb_typeof(p_condition->'all')<>'array' then return false; end if;
  for child in select value from jsonb_array_elements(p_condition->'all') loop if not private.hustle_eval_story_condition(p_player,child) then return false; end if; end loop;
  return true;
 end if;
 if p_condition ? 'any' then
  if jsonb_typeof(p_condition->'any')<>'array' then return false; end if;
  for child in select value from jsonb_array_elements(p_condition->'any') loop if private.hustle_eval_story_condition(p_player,child) then return true; end if; end loop;
  return false;
 end if;
 if p_condition ? 'not' then return not private.hustle_eval_story_condition(p_player,p_condition->'not'); end if;
 kind:=p_condition->>'type';
 case kind
  when 'mission_completed' then return exists(select 1 from public.mission_instances m where m.player_id=p_player and m.mission_key=p_condition->>'mission_key' and m.mission_status='completed');
  when 'discovery_exists' then return exists(select 1 from public.player_discoveries d join public.knowledge_claims k on k.id=d.claim_id where d.player_id=p_player and k.claim_key=p_condition->>'claim_key');
  when 'decision_equals' then return exists(select 1 from public.player_decisions d where d.player_id=p_player and d.decision_key=p_condition->>'decision_key' and d.choice_key=p_condition->>'choice_key');
  when 'npc_trust_at_least' then
   if coalesce(p_condition->>'minimum','') !~ '^-?[0-9]+(\.[0-9]+)?$' then return false; end if;
   min_value:=(p_condition->>'minimum')::numeric;
   return exists(select 1 from public.npc_profiles n join public.npc_relationships r on r.source_npc_id=n.id where n.npc_key=p_condition->>'npc_key' and r.target_player_id=p_player and r.relationship_status='active' and r.trust_score>=min_value);
  when 'world_event_active' then return exists(select 1 from public.world_events e where e.event_key=p_condition->>'event_key' and e.event_status='active');
  when 'city_unlocked' then
   select id into city from public.cities where slug=p_condition->>'city_slug';
   if city is null then return false; end if;
   return exists(select 1 from public.player_city_unlocks u where u.player_id=p_player and u.city_id=city);
  else return false;
 end case;
end $$;
revoke all on function private.hustle_eval_story_condition(uuid,jsonb) from public,anon,authenticated;
grant execute on function private.hustle_eval_story_condition(uuid,jsonb) to service_role;
