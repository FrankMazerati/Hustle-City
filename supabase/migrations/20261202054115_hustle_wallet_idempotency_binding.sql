create or replace function public.hustle_wallet_apply_delta(p_player_id uuid,p_currency_code text,p_amount_delta bigint,p_transaction_type text,p_idempotency_key text,p_source_reference text default null,p_metadata jsonb default '{}'::jsonb) returns jsonb language plpgsql security invoker set search_path='' as $$
declare w uuid; tx uuid; owner_id uuid; bal bigint; prior_type text; prior_meta jsonb;
begin
 if p_player_id is null or p_amount_delta=0 or length(coalesce(p_idempotency_key,''))<8 then raise exception 'invalid_wallet_request' using errcode='22023'; end if;
 if p_currency_code not in ('HUSTLE_MONEY','POKER_CHIPS','WINGS','DIAMONDS') then raise exception 'invalid_currency' using errcode='22023'; end if;
 select id into w from public.wallet_accounts where player_id=p_player_id and currency_code=p_currency_code for update;
 if w is null then insert into public.wallet_accounts(player_id,currency_code) values(p_player_id,p_currency_code) on conflict(player_id,currency_code) where player_id is not null do update set currency_code=excluded.currency_code returning id into w; end if;
 select wt.id,(wt.metadata->>'player_id')::uuid,wt.transaction_type,wt.metadata into tx,owner_id,prior_type,prior_meta from public.wallet_transactions wt where wt.idempotency_key=p_idempotency_key;
 if tx is not null then
  if owner_id is distinct from p_player_id or prior_type is distinct from p_transaction_type or prior_meta->>'currency_code' is distinct from p_currency_code or (prior_meta->>'amount_delta')::bigint is distinct from p_amount_delta then raise exception 'idempotency_key_conflict' using errcode='23505'; end if;
  select coalesce(sum(we.amount_delta),0)::bigint into bal from public.wallet_entries we where we.wallet_account_id=w;
  return jsonb_build_object('transaction_id',tx,'balance',bal,'replayed',true);
 end if;
 select coalesce(sum(we.amount_delta),0)::bigint into bal from public.wallet_entries we where we.wallet_account_id=w;
 if bal+p_amount_delta<0 then raise exception 'insufficient_funds' using errcode='P0001'; end if;
 insert into public.wallet_transactions(idempotency_key,transaction_type,transaction_status,source_reference,metadata) values(p_idempotency_key,p_transaction_type,'posted',p_source_reference,coalesce(p_metadata,'{}'::jsonb)||jsonb_build_object('player_id',p_player_id,'currency_code',p_currency_code,'amount_delta',p_amount_delta)) returning id into tx;
 insert into public.wallet_entries(transaction_id,wallet_account_id,amount_delta) values(tx,w,p_amount_delta);
 return jsonb_build_object('transaction_id',tx,'balance',bal+p_amount_delta,'replayed',false);
end $$;
revoke all on function public.hustle_wallet_apply_delta(uuid,text,bigint,text,text,text,jsonb) from public,anon,authenticated;
grant execute on function public.hustle_wallet_apply_delta(uuid,text,bigint,text,text,text,jsonb) to service_role;
