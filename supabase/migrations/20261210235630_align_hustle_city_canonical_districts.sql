-- Preserve existing district UUIDs while aligning seeded names/slugs with creator-approved canon.
-- Current canonical set replaces Financial with Information and Police with TWELVE.
do $$
declare
  v_city_id uuid;
begin
  select id into v_city_id from public.cities where slug='hustle-city';
  if v_city_id is null then
    raise exception 'hustle_city_not_seeded';
  end if;

  if exists(select 1 from public.districts where city_id=v_city_id and slug in ('information','twelve')) then
    raise exception 'canonical_district_slug_already_exists; review before applying';
  end if;

  -- Temporarily free the existing Industrial order so the two records can be reordered safely.
  update public.districts
    set district_order=0
    where city_id=v_city_id and slug='industrial';

  update public.districts
    set slug='information', name='Information', district_order=11
    where city_id=v_city_id and slug='financial';

  update public.districts
    set district_order=10
    where city_id=v_city_id and slug='industrial';

  update public.districts
    set slug='twelve', name='TWELVE', district_order=12
    where city_id=v_city_id and slug='police';

  update public.world_scopes
    set scope_key='district:information', display_name='Information'
    where scope_key='district:financial';

  update public.world_scopes
    set scope_key='district:twelve', display_name='TWELVE'
    where scope_key='district:police';

  insert into public.world_scopes(parent_scope_id,scope_type,scope_key,display_name)
  select city_scope.id,'district','district:information','Information'
  from public.world_scopes city_scope
  where city_scope.scope_key='city:hustle-city'
  on conflict(scope_key) do update set display_name=excluded.display_name;

  insert into public.world_scopes(parent_scope_id,scope_type,scope_key,display_name)
  select city_scope.id,'district','district:twelve','TWELVE'
  from public.world_scopes city_scope
  where city_scope.scope_key='city:hustle-city'
  on conflict(scope_key) do update set display_name=excluded.display_name;
end $$;
