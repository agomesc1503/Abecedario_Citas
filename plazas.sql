-- Plazas por sala: máximo 3 dispositivos. Solo un dispositivo con plaza puede leer o escribir la sala.
-- Ejecutar DESPUÉS de publicar la versión de la web que envía la cabecera x-device.

create table if not exists public.miembro (
  room      text not null,
  device    text not null check (length(device) between 20 and 64),
  label     text not null default '' check (length(label) <= 40),
  joined_at timestamptz not null default now(),
  primary key (room, device)
);
alter table public.miembro enable row level security;

-- ¿La petición viene de un dispositivo con plaza en esta sala?
create or replace function public.sala_ok(r text) returns boolean
language sql stable security definer set search_path = public as $$
  select r = coalesce(current_setting('request.headers', true)::json->>'x-room', '')
     and exists (select 1 from public.miembro m
                 where m.room = r
                   and m.device = coalesce(current_setting('request.headers', true)::json->>'x-device', ''));
$$;
revoke all on function public.sala_ok(text) from public;
grant execute on function public.sala_ok(text) to anon;

-- Máximo 3 por sala. Si el dispositivo ya está, no cuenta como nuevo.
create or replace function public.miembro_limite() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  perform pg_advisory_xact_lock(hashtext('miembro:' || new.room));
  if exists (select 1 from public.miembro where room = new.room and device = new.device) then
    return new;
  end if;
  if (select count(*) from public.miembro where room = new.room) >= 3 then
    raise exception 'sala_llena' using hint = 'La sala ya tiene 3 dispositivos';
  end if;
  return new;
end $$;
drop trigger if exists miembro_limite on public.miembro;
create trigger miembro_limite before insert on public.miembro
  for each row execute function public.miembro_limite();

-- Entrar: solo puedes darte de alta a ti mismo, en la sala de la cabecera.
drop policy if exists miembro_entrar on public.miembro;
create policy miembro_entrar on public.miembro for insert to anon
  with check (room = coalesce(current_setting('request.headers', true)::json->>'x-room', '')
          and device = coalesce(current_setting('request.headers', true)::json->>'x-device', ''));
-- Ver y liberar plazas: solo quien ya tiene plaza. Cada uno ve además su propia fila
-- (lo exige el insert con on_conflict de la web).
drop policy if exists miembro_ver on public.miembro;
create policy miembro_ver on public.miembro for select to anon using (
  public.sala_ok(room)
  or (room = coalesce(current_setting('request.headers', true)::json->>'x-room', '')
      and device = coalesce(current_setting('request.headers', true)::json->>'x-device', '')));
drop policy if exists miembro_liberar on public.miembro;
create policy miembro_liberar on public.miembro for delete to anon using (public.sala_ok(room));
grant select, insert, delete on public.miembro to anon;

-- Los datos de la sala, solo para dispositivos con plaza.
drop policy if exists sala_entrada on public.entrada;
create policy sala_entrada on public.entrada for all to anon
  using (public.sala_ok(room)) with check (public.sala_ok(room));
drop policy if exists sala_ajustes on public.ajustes;
create policy sala_ajustes on public.ajustes for all to anon
  using (public.sala_ok(room)) with check (public.sala_ok(room));
drop policy if exists sala on public.cita;
create policy sala on public.cita for all to anon
  using (public.sala_ok(room)) with check (public.sala_ok(room));
drop policy if exists "fotos de la sala" on storage.objects;
create policy "fotos de la sala" on storage.objects for all to anon
  using (bucket_id = 'fotos' and public.sala_ok((storage.foldername(name))[1]))
  with check (bucket_id = 'fotos' and public.sala_ok((storage.foldername(name))[1]));
