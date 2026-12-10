-- Repair the story-availability RPC after deployment.
-- The public RPC runs as service_role and invokes this private helper.
-- Keep the helper inaccessible to browser roles.
revoke all on function private.hustle_eval_story_condition(uuid,jsonb) from public, anon, authenticated;
grant execute on function private.hustle_eval_story_condition(uuid,jsonb) to service_role;
