create index if not exists world_runtime_jobs_scope_id_idx on public.world_runtime_jobs(scope_id);
create schema if not exists private;
revoke all on schema private from public,anon;
grant usage on schema private to authenticated;
create or replace function private.hustle_is_conversation_member(p_conversation_id uuid)
returns boolean language sql stable security definer set search_path='' as $$
 select exists(select 1 from public.conversation_participants cp where cp.conversation_id=p_conversation_id and cp.player_id=(select auth.uid()) and cp.left_at is null);
$$;
revoke all on function private.hustle_is_conversation_member(uuid) from public,anon;
grant execute on function private.hustle_is_conversation_member(uuid) to authenticated;
drop policy if exists social_conversations_select_member on public.social_conversations;
create policy social_conversations_select_member on public.social_conversations for select to authenticated using(private.hustle_is_conversation_member(id));
drop policy if exists conversation_participants_select_member on public.conversation_participants;
create policy conversation_participants_select_member on public.conversation_participants for select to authenticated using(private.hustle_is_conversation_member(conversation_id));
drop policy if exists messages_select_member on public.messages;
create policy messages_select_member on public.messages for select to authenticated using(private.hustle_is_conversation_member(conversation_id));
