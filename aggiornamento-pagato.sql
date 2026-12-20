-- Aggiornamento 1: data di pagamento e possibilita' per il cliente di segnare l'F24 come pagato.
alter table public.f24 add column if not exists data_pagamento date;

-- Il cliente puo' cambiare SOLO lo stato di pagamento dei propri F24, tramite questa funzione.
create or replace function public.segna_pagato(p_id uuid, p_pagato boolean, p_data date)
returns void language plpgsql security definer set search_path = ''
as $$
begin
  if p_pagato and p_data is not null and p_data > current_date then
    raise exception 'La data di pagamento non puo'' essere futura';
  end if;
  update public.f24
     set pagato = p_pagato,
         data_pagamento = case when p_pagato then coalesce(p_data, current_date) else null end
   where id = p_id and (cliente_id = auth.uid() or public.is_studio());
  if not found then raise exception 'F24 non trovato'; end if;
end $$;
revoke execute on function public.segna_pagato(uuid, boolean, date) from public, anon;
grant execute on function public.segna_pagato(uuid, boolean, date) to authenticated;
