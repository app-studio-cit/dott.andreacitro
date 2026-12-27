-- Aggiornamento 2: promemoria senza allegato, "aggiornato al", incassi confermati, gestione spettacolo.
alter table public.f24 alter column file_path drop not null;
alter table public.f24 alter column importo drop not null;
alter table public.salvadanaio
  add column if not exists aggiornato_al date,
  add column if not exists confermato1 numeric,
  add column if not exists confermato2 numeric;
alter table public.salvadanaio drop constraint if exists salvadanaio_gestione_check;

create or replace function public.conferma_incasso(p1 numeric, p2 numeric)
returns void language plpgsql security definer set search_path = ''
as $$
begin
  update public.salvadanaio set confermato1 = p1, confermato2 = p2
   where cliente_id = auth.uid() and origine = 'studio'
     and coalesce(p1,0) between 0 and coalesce(incassi1,0)
     and coalesce(p2,0) between 0 and coalesce(incassi2,0);
  if not found then raise exception 'Importi non validi'; end if;
end $$;
revoke execute on function public.conferma_incasso(numeric, numeric) from public, anon;
grant execute on function public.conferma_incasso(numeric, numeric) to authenticated;
