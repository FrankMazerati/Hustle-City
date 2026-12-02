
-- Add covering indexes for every foreign key in the Hustle City application schema.
-- Existing indexes whose leading columns already cover the FK are preserved.
do $$
declare
  fk record;
  cols text;
  idx_name text;
begin
  for fk in
    select c.oid as constraint_oid,
           n.nspname as schema_name,
           t.relname as table_name,
           array_agg(a.attname order by k.ord) as column_names
    from pg_constraint c
    join pg_class t on t.oid=c.conrelid
    join pg_namespace n on n.oid=t.relnamespace
    cross join lateral unnest(c.conkey) with ordinality as k(attnum,ord)
    join pg_attribute a on a.attrelid=t.oid and a.attnum=k.attnum
    where c.contype='f' and n.nspname='public'
    group by c.oid,n.nspname,t.relname
  loop
    if not exists (
      select 1
      from pg_index i
      join pg_class it on it.oid=i.indexrelid
      where i.indrelid=(select conrelid from pg_constraint where oid=fk.constraint_oid)
        and i.indisvalid
        and (
          select array_agg(att.attname order by key.ord)
          from unnest(i.indkey) with ordinality as key(attnum,ord)
          join pg_attribute att on att.attrelid=i.indrelid and att.attnum=key.attnum
          where key.ord <= cardinality(fk.column_names)
        ) = fk.column_names
    ) then
      cols := array_to_string(fk.column_names, ',');
      idx_name := left('ix_'||fk.table_name||'_'||array_to_string(fk.column_names,'_')||'_fk',63);
      execute format('create index if not exists %I on %I.%I (%s)',
                     idx_name,fk.schema_name,fk.table_name,
                     (select string_agg(format('%I',v),',') from unnest(fk.column_names) as v));
    end if;
  end loop;
end $$;
