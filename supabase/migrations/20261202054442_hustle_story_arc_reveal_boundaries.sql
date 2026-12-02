create or replace function public.hustle_get_available_story_nodes(p_player uuid) returns jsonb language plpgsql security invoker set search_path='' as $$
declare n record; result jsonb:='[]'::jsonb;
begin
 if p_player is null then raise exception 'player_required'; end if;
 for n in select sn.id,sn.story_arc_id,sa.arc_key,sa.reveal_boundary,sn.node_key,sn.node_type,sn.node_payload,sn.access_conditions from public.story_nodes sn join public.story_arcs sa on sa.id=sn.story_arc_id where sa.arc_status='active' and sn.node_status in ('available','active') order by sa.arc_key,sn.node_key loop
  if private.hustle_eval_story_condition(p_player,n.reveal_boundary->'access_conditions') and private.hustle_eval_story_condition(p_player,n.access_conditions) then
   insert into public.player_story_node_access(player_id,story_node_id,access_snapshot) values(p_player,n.id,jsonb_build_object('arc_key',n.arc_key,'node_key',n.node_key)) on conflict(player_id,story_node_id) do update set last_evaluated_at=now();
   result:=result||jsonb_build_array(jsonb_build_object('story_arc',n.arc_key,'node_key',n.node_key,'node_type',n.node_type,'content',n.node_payload));
  end if;
 end loop;
 return result;
end $$;
revoke all on function public.hustle_get_available_story_nodes(uuid) from public,anon,authenticated;
grant execute on function public.hustle_get_available_story_nodes(uuid) to service_role;
