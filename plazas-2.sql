-- Plazas, segunda parte: último uso y plazas que caducan.
-- Se puede ejecutar antes o después de publicar la web 1.1.0 (la web funciona con y sin esto).
--
-- Qué cambia:
--   · Cada plaza guarda cuándo se usó por última vez (last_seen).
--   · Si la sala está llena y entra un dispositivo nuevo, antes de rechazarlo se liberan
--     las plazas que llevan más de 30 días sin usarse. Nadie pierde la plaza si no hace falta.

alter table public.miembro add column if not exists last_seen timestamptz;
update public.miembro set last_seen = joined_at where last_seen is null;
alter table public.miembro alter column last_seen set default now();
alter table public.miembro alter column last_seen set not null;

-- La web lo llama al entrar y de vez en cuando: marca "usado ahora" y actualiza el nombre
-- del dispositivo. Solo toca la fila del propio dispositivo (la de las cabeceras).
create or replace function public.miembro_visto(etiqueta text default null) returns void
language sql security definer set search_path = public as $$
  update public.miembro
     set last_seen = now(),
         label = coalesce(left(nullif(etiqueta, ''), 40), label)
   where room = coalesce(current_setting('request.headers', true)::json->>'x-room', '')
     and device = coalesce(current_setting('request.headers', true)::json->>'x-device', '');
$$;
revoke all on function public.miembro_visto(text) from public;
grant execute on function public.miembro_visto(text) to anon;

-- Límite de 3, ahora liberando primero las plazas olvidadas.
create or replace function public.miembro_limite() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  perform pg_advisory_xact_lock(hashtext('miembro:' || new.room));
  if exists (select 1 from public.miembro where room = new.room and device = new.device) then
    return new;
  end if;
  if (select count(*) from public.miembro where room = new.room) >= 3 then
    delete from public.miembro
     where room = new.room and last_seen < now() - interval '30 days';
  end if;
  if (select count(*) from public.miembro where room = new.room) >= 3 then
    raise exception 'sala_llena' using hint = 'La sala ya tiene 3 dispositivos';
  end if;
  return new;
end $$;
