-- =====================================================================
--  MEMBRES EURD PK18 - Installation de la base de données
--  À coller dans Supabase > SQL Editor > New query > Run
-- =====================================================================

-- 1) Tables ------------------------------------------------------------
create table if not exists public.profiles (
  id          uuid primary key references auth.users(id) on delete cascade,
  identifiant text unique not null,
  nom_complet text not null,
  role        text not null default 'responsable' check (role in ('admin','responsable')),
  voit_tout   boolean not null default false,
  created_at  timestamptz not null default now()
);

create table if not exists public.sector_assignments (
  user_id uuid not null references public.profiles(id) on delete cascade,
  secteur text not null,
  primary key (user_id, secteur)
);

create table if not exists public.members (
  id           uuid primary key default gen_random_uuid(),
  nom          text not null,
  prenoms      text not null,
  telephone    text not null,
  quartier     text not null,
  adresse      text not null,
  secteur      text not null,
  date_arrivee date not null,
  photo_path   text,
  created_by   uuid references auth.users(id),
  created_at   timestamptz not null default now()
);
create index if not exists members_secteur_idx on public.members(secteur);

-- 2) Fonctions utilitaires (évitent les boucles de sécurité) -------------
create or replace function public.is_admin() returns boolean
language sql security definer set search_path = public stable as $$
  select exists (select 1 from public.profiles where id = auth.uid() and role = 'admin');
$$;

create or replace function public.voit_tout() returns boolean
language sql security definer set search_path = public stable as $$
  select coalesce((select voit_tout from public.profiles where id = auth.uid()), false);
$$;

create or replace function public.my_secteurs() returns setof text
language sql security definer set search_path = public stable as $$
  select secteur from public.sector_assignments where user_id = auth.uid();
$$;

-- 3) Sécurité par ligne (RLS) ------------------------------------------
alter table public.profiles           enable row level security;
alter table public.sector_assignments enable row level security;
alter table public.members            enable row level security;

-- profiles
create policy profiles_select on public.profiles for select to authenticated
  using (id = auth.uid() or public.is_admin());
create policy profiles_admin_write on public.profiles for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- sector_assignments
create policy assign_select on public.sector_assignments for select to authenticated
  using (user_id = auth.uid() or public.is_admin());
create policy assign_admin_write on public.sector_assignments for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- members : un responsable voit/modifie ses secteurs ; l'admin voit tout ;
-- "voit_tout" donne la lecture seule sur les autres secteurs.
create policy members_select on public.members for select to authenticated
  using (public.is_admin() or public.voit_tout() or secteur in (select public.my_secteurs()));
create policy members_insert on public.members for insert to authenticated
  with check (public.is_admin() or secteur in (select public.my_secteurs()));
create policy members_update on public.members for update to authenticated
  using (public.is_admin() or secteur in (select public.my_secteurs()))
  with check (public.is_admin() or secteur in (select public.my_secteurs()));
create policy members_delete on public.members for delete to authenticated
  using (public.is_admin());

-- 4) Stockage des photos (bucket privé) --------------------------------
insert into storage.buckets (id, name, public) values ('photos', 'photos', false)
on conflict (id) do nothing;

create policy photos_select on storage.objects for select to authenticated
  using (bucket_id = 'photos');
create policy photos_insert on storage.objects for insert to authenticated
  with check (bucket_id = 'photos');
create policy photos_delete on storage.objects for delete to authenticated
  using (bucket_id = 'photos' and public.is_admin());

-- 5) PREMIER ADMINISTRATEUR ---------------------------------------------
-- a) Supabase > Authentication > Users > Add user > Create new user
--    Email : admin@eurd-pk18.app   Mot de passe : (le vôtre)
--    Cochez "Auto Confirm User".
-- b) Puis exécutez ce bloc (seul) :
--
-- insert into public.profiles (id, identifiant, nom_complet, role)
-- select id, 'admin', 'Administrateur', 'admin'
-- from auth.users where email = 'admin@eurd-pk18.app';
