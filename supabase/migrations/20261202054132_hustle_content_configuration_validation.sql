create or replace function public.hustle_validate_mission_definition() returns trigger language plpgsql security invoker set search_path='' as $$
declare total_count integer; right_count integer; middle_count integer; wrong_count integer; card_num integer;
begin
 if new.is_available then
  select count(*),count(*) filter(where result_band='right'),count(*) filter(where result_band='middle'),count(*) filter(where result_band='wrong') into total_count,right_count,middle_count,wrong_count from public.mission_card_options where mission_key=new.mission_key and card_number=1 and is_enabled;
  if total_count<>6 or right_count<>2 or middle_count<>2 or wrong_count<>2 then raise exception 'mission_card_one_requires_two_options_per_result_band'; end if;
  for card_num in 2..6 loop if not exists(select 1 from public.mission_card_options where mission_key=new.mission_key and card_number=card_num and is_enabled) then raise exception 'mission_requires_options_for_cards_2_through_6'; end if; end loop;
 end if;
 return new;
end $$;
drop trigger if exists hustle_validate_mission_before_available on public.mission_definitions;
create trigger hustle_validate_mission_before_available before insert or update of is_available on public.mission_definitions for each row execute function public.hustle_validate_mission_definition();
create or replace function public.hustle_validate_pack_purchase_rule() returns trigger language plpgsql security invoker set search_path='' as $$
begin
 if new.is_enabled then
  if not exists(select 1 from public.card_packs where id=new.card_pack_id and is_available) then raise exception 'pack_must_be_available_before_enabling_purchase'; end if;
  if not exists(select 1 from public.card_pack_contents where card_pack_id=new.card_pack_id and is_enabled) then raise exception 'pack_requires_at_least_one_enabled_card'; end if;
 end if;
 return new;
end $$;
drop trigger if exists hustle_validate_pack_purchase_rule on public.card_pack_purchase_rules;
create trigger hustle_validate_pack_purchase_rule before insert or update on public.card_pack_purchase_rules for each row execute function public.hustle_validate_pack_purchase_rule();
create or replace function public.hustle_validate_collection_claim_rule() returns trigger language plpgsql security invoker set search_path='' as $$
begin
 if new.is_enabled then
  if (select count(*) from public.collectible_cards where collection_name=new.collection_name)<new.required_card_count then raise exception 'collection_has_fewer_cards_than_claim_requirement'; end if;
  if new.asset_type='property' and not exists(select 1 from public.properties where id=new.asset_id) then raise exception 'claim_property_asset_not_found'; end if;
  if new.asset_type='business' and not exists(select 1 from public.businesses where id=new.asset_id) then raise exception 'claim_business_asset_not_found'; end if;
  if new.asset_type='vehicle' and not exists(select 1 from public.vehicles where id=new.asset_id) then raise exception 'claim_vehicle_asset_not_found'; end if;
 end if;
 return new;
end $$;
drop trigger if exists hustle_validate_collection_claim_rule on public.collection_claim_rules;
create trigger hustle_validate_collection_claim_rule before insert or update on public.collection_claim_rules for each row execute function public.hustle_validate_collection_claim_rule();
revoke all on function public.hustle_validate_mission_definition() from public,anon,authenticated,service_role;
revoke all on function public.hustle_validate_pack_purchase_rule() from public,anon,authenticated,service_role;
revoke all on function public.hustle_validate_collection_claim_rule() from public,anon,authenticated,service_role;
