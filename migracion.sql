-- Abecedario de citas: v2 (roscos + modo letras)
-- Ejecutar UNA VEZ en Supabase > SQL Editor, ANTES de subir la nueva index.html.
-- No toca la tabla antigua "cita": queda como copia de seguridad.
-- Los datos antiguos se copian solos la primera vez que alguien abre la app nueva.

create table if not exists public.entrada (
  id          uuid primary key,
  room        text not null,
  rosco       int,                                   -- null = cita suelta (modo letras)
  letter      int  not null check (letter between 0 and 26),
  idea        text,
  done_at     date,
  note        text,
  photo       text,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

-- Una letra solo puede hacerse una vez por rosco (las citas sueltas no tienen limite).
create unique index if not exists entrada_rosco_letra
  on public.entrada (room, rosco, letter) where rosco is not null;
create index if not exists entrada_room on public.entrada (room);

create table if not exists public.ajustes (
  room        text primary key,
  data        jsonb not null default '{}'::jsonb,    -- nombres de roscos e ideas por letra
  updated_at  timestamptz not null default now()
);

alter table public.entrada enable row level security;
alter table public.ajustes enable row level security;

-- Misma idea que la tabla antigua: cada sala solo ve y escribe lo suyo,
-- identificada por la cabecera x-room que manda la app.
-- Es la misma politica que ya tiene la tabla "cita" (revisada), solo para el rol anon.
drop policy if exists sala_entrada on public.entrada;
create policy sala_entrada on public.entrada
  for all to anon
  using      (room = coalesce(current_setting('request.headers', true)::json->>'x-room', ''))
  with check (room = coalesce(current_setting('request.headers', true)::json->>'x-room', ''));

drop policy if exists sala_ajustes on public.ajustes;
create policy sala_ajustes on public.ajustes
  for all to anon
  using      (room = coalesce(current_setting('request.headers', true)::json->>'x-room', ''))
  with check (room = coalesce(current_setting('request.headers', true)::json->>'x-room', ''));

grant select, insert, update, delete on public.entrada to anon;
grant select, insert, update, delete on public.ajustes to anon;
