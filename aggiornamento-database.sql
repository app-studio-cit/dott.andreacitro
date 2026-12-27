-- Aggiornamento 2: promemoria senza allegato, "aggiornato al", incassi confermati, gestione spettacolo.
alter table public.f24 alter column file_path drop not null;
alter table public.f24 alter column importo drop not null;
alter table public.salvadanaio
  add column if not exists aggiornato_al date,
  add column if not exists confermato1 numeric,
  add column if not exists confermato2 numeric;
alter table public.salvadanaio drop constraint if exists salvadanaio_gestione_check;

alter table public.salvadanaio add column if not exists anno int not null default 2026;
do $$ declare c record; begin
  for c in select conname from pg_constraint k where conrelid='public.salvadanaio'::regclass and contype in ('p','u')
    and (select array_agg(attname::text order by attname::text) from pg_attribute where attrelid=k.conrelid and attnum=any(k.conkey)) = array['cliente_id','origine']
  loop execute format('alter table public.salvadanaio drop constraint %I', c.conname); end loop;
end $$;
create unique index if not exists salvadanaio_anno_uq on public.salvadanaio(cliente_id,origine,anno);

create table if not exists public.parametri_inps(anno int primary key, sep numeric, art numeric, com numeric,
  art_fisso numeric, com_fisso numeric, minimale numeric, soglia numeric, massimale numeric);
alter table public.parametri_inps enable row level security;
drop policy if exists leggi on public.parametri_inps;
create policy leggi on public.parametri_inps for select to authenticated using (true);
drop policy if exists scrivi on public.parametri_inps;
create policy scrivi on public.parametri_inps for all to authenticated using (public.is_studio()) with check (public.is_studio());
grant select, insert, update on public.parametri_inps to authenticated;
insert into public.parametri_inps values (2026,26.07,24,24.48,4521.36,4611.64,18808,56224,122295) on conflict do nothing;

drop function if exists public.conferma_incasso(numeric, numeric);
create or replace function public.conferma_incasso(p_anno int, p_n int, p_importo numeric)
returns void language plpgsql security definer set search_path = ''
as $$
begin
  update public.salvadanaio set
    confermato1 = case when p_n=1 then p_importo else confermato1 end,
    confermato2 = case when p_n=2 then p_importo else confermato2 end
   where cliente_id = auth.uid() and origine = 'studio' and anno = p_anno and p_n in (1,2)
     and p_importo between 0 and coalesce(case when p_n=1 then incassi1 else incassi2 end,0);
  if not found then raise exception 'Importo non valido'; end if;
end $$;
revoke execute on function public.conferma_incasso(int, int, numeric) from public, anon;
grant execute on function public.conferma_incasso(int, int, numeric) to authenticated;

alter table public.salvadanaio add column if not exists riduzione numeric not null default 0;
alter table public.salvadanaio add column if not exists seconda boolean;
alter table public.f24 add column if not exists tipo text;
