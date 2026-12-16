-- Árbol de regalos · base de datos en Supabase
-- Pégalo completo en Supabase > SQL Editor > New query y presiona Run.
-- Las tablas quedan cerradas: nadie las lee ni escribe directo.
-- Todo pasa por estas funciones, que revisan límites y la clave del dueño.

create extension if not exists pgcrypto with schema extensions;

create table if not exists public.trees (
  id          text primary key,
  owner_name  text not null check (char_length(owner_name) between 1 and 30),
  design      jsonb not null check (octet_length(design::text) <= 4000),
  key_hash    text not null,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

create table if not exists public.gifts (
  id          uuid primary key default gen_random_uuid(),
  tree_id     text not null references public.trees(id) on delete cascade,
  from_name   text check (char_length(from_name) <= 40),
  message     text not null check (char_length(btrim(message)) between 1 and 1000),
  design      jsonb not null check (octet_length(design::text) <= 500),
  created_at  timestamptz not null default now()
);

create index if not exists gifts_tree_idx on public.gifts (tree_id, created_at);

alter table public.trees enable row level security;
alter table public.gifts enable row level security;
revoke all on public.trees, public.gifts from anon, authenticated;

-- Crear árbol: guarda solo la huella (sha256) de la clave del dueño.
create or replace function public.create_tree(p_name text, p_design jsonb, p_key text)
returns text language plpgsql security definer
set search_path = public, extensions as $$
declare v_id text;
begin
  if char_length(coalesce(p_key, '')) < 24 then raise exception 'clave inválida'; end if;
  loop
    v_id := encode(gen_random_bytes(5), 'hex');
    exit when not exists (select 1 from trees where id = v_id);
  end loop;
  insert into trees (id, owner_name, design, key_hash)
  values (v_id, btrim(p_name), p_design, encode(digest(p_key, 'sha256'), 'hex'));
  return v_id;
end $$;

-- Redecorar: solo con la clave del dueño.
create or replace function public.update_tree(p_id text, p_key text, p_name text, p_design jsonb)
returns boolean language plpgsql security definer
set search_path = public, extensions as $$
begin
  update trees set owner_name = btrim(p_name), design = p_design, updated_at = now()
  where id = p_id and key_hash = encode(digest(p_key, 'sha256'), 'hex');
  return found;
end $$;

-- Ver un árbol: cualquiera ve el árbol y las cajas, nunca los mensajes ni quién los mandó.
create or replace function public.get_tree(p_id text)
returns json language sql security definer stable
set search_path = public as $$
  select json_build_object(
    'name', t.owner_name,
    'design', t.design,
    'gifts', coalesce((
      select json_agg(json_build_object('id', g.id, 'design', g.design, 'at', g.created_at) order by g.created_at)
      from gifts g where g.tree_id = t.id), '[]'::json))
  from trees t where t.id = p_id
$$;

-- Dejar un regalo: mensaje de 1 a 1000 caracteres, hasta 1000 regalos por árbol.
create or replace function public.add_gift(p_tree text, p_from text, p_message text, p_design jsonb)
returns uuid language plpgsql security definer
set search_path = public as $$
declare v uuid;
begin
  if not exists (select 1 from trees where id = p_tree) then raise exception 'árbol no encontrado'; end if;
  if (select count(*) from gifts where tree_id = p_tree) >= 1000 then raise exception 'este árbol ya está lleno'; end if;
  insert into gifts (tree_id, from_name, message, design)
  values (p_tree, nullif(btrim(p_from), ''), p_message, p_design)
  returning id into v;
  return v;
end $$;

-- Abrir regalos: solo el dueño. Con clave equivocada responde null.
create or replace function public.get_gifts(p_id text, p_key text)
returns json language plpgsql security definer stable
set search_path = public, extensions as $$
begin
  if not exists (select 1 from trees where id = p_id and key_hash = encode(digest(p_key, 'sha256'), 'hex')) then
    return null;
  end if;
  return coalesce((
    select json_agg(json_build_object('id', g.id, 'from', g.from_name, 'message', g.message,
                                      'design', g.design, 'at', g.created_at) order by g.created_at)
    from gifts g where g.tree_id = p_id), '[]'::json);
end $$;

grant execute on function public.create_tree(text, jsonb, text)        to anon;
grant execute on function public.update_tree(text, text, text, jsonb)  to anon;
grant execute on function public.get_tree(text)                        to anon;
grant execute on function public.add_gift(text, text, text, jsonb)     to anon;
grant execute on function public.get_gifts(text, text)                 to anon;
