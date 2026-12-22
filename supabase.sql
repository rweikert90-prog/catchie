-- Catchie: Tabellen und Zugriffsregeln für Anmeldung & Freunde
-- Einmal im Supabase SQL Editor einfügen und auf "Run" klicken.

create table if not exists public.profiles (
  id uuid primary key references auth.users on delete cascade,
  username text unique not null check (username ~ '^[a-z0-9_]{3,20}$'),
  display_name text,
  created_at timestamptz default now()
);

create table if not exists public.friendships (
  id bigint generated always as identity primary key,
  requester uuid not null references public.profiles on delete cascade,
  addressee uuid not null references public.profiles on delete cascade,
  status text not null default 'pending' check (status in ('pending','accepted')),
  created_at timestamptz default now(),
  unique (requester, addressee),
  check (requester <> addressee)
);

-- Geteilte Fänge: bewusst ohne Standort
create table if not exists public.shared_catches (
  id text primary key,
  user_id uuid not null default auth.uid() references public.profiles on delete cascade,
  ts timestamptz not null,
  species text not null,
  sub text,
  length_cm int,
  weight_kg numeric,
  lures text[],
  released boolean,
  pressure numeric,
  trend text,
  temp numeric,
  wind numeric,
  bite int,
  photo_path text,
  created_at timestamptz default now()
);

create table if not exists public.reactions (
  catch_id text references public.shared_catches on delete cascade,
  user_id uuid default auth.uid() references public.profiles on delete cascade,
  kind text default 'petri',
  primary key (catch_id, user_id)
);

alter table public.profiles enable row level security;
alter table public.friendships enable row level security;
alter table public.shared_catches enable row level security;
alter table public.reactions enable row level security;

create or replace function public.are_friends(a uuid, b uuid) returns boolean
language sql security definer stable set search_path = public as $$
  select exists (select 1 from friendships where status = 'accepted'
    and ((requester = a and addressee = b) or (requester = b and addressee = a)));
$$;

-- Profile: angemeldete Nutzer dürfen Benutzernamen finden; jeder bearbeitet nur sein eigenes
create policy "profiles_read" on public.profiles for select to authenticated using (true);
create policy "profiles_insert_own" on public.profiles for insert to authenticated with check (id = auth.uid());
create policy "profiles_update_own" on public.profiles for update to authenticated using (id = auth.uid());

-- Freundschaften: nur Beteiligte sehen sie; nur der Empfänger bestätigt
create policy "friend_read" on public.friendships for select to authenticated using (auth.uid() in (requester, addressee));
create policy "friend_request" on public.friendships for insert to authenticated with check (requester = auth.uid() and status = 'pending');
create policy "friend_accept" on public.friendships for update to authenticated using (addressee = auth.uid()) with check (status = 'accepted');
-- Zugriff ausdrücklich freigeben: nur für Angemeldete (neue Supabase-Projekte geben Tabellen nicht mehr automatisch frei)
revoke all on public.profiles, public.friendships, public.shared_catches, public.reactions from anon, authenticated;
grant select, insert, update on public.profiles to authenticated;
grant select, insert, delete on public.friendships to authenticated;
grant select, insert, update, delete on public.shared_catches to authenticated;
grant select, insert, delete on public.reactions to authenticated;
revoke execute on function public.are_friends(uuid, uuid) from public, anon;
grant execute on function public.are_friends(uuid, uuid) to authenticated;

-- Beim Bestätigen darf nur der Status geändert werden, nie die beteiligten Personen
grant update (status) on public.friendships to authenticated;
create policy "friend_delete" on public.friendships for delete to authenticated using (auth.uid() in (requester, addressee));

-- Geteilte Fänge: eigene + die von bestätigten Freunden
create policy "catch_read" on public.shared_catches for select to authenticated using (user_id = auth.uid() or public.are_friends(auth.uid(), user_id));
create policy "catch_insert" on public.shared_catches for insert to authenticated with check (user_id = auth.uid());
create policy "catch_update" on public.shared_catches for update to authenticated using (user_id = auth.uid());
create policy "catch_delete" on public.shared_catches for delete to authenticated using (user_id = auth.uid());

-- Petri Heil
create policy "react_read" on public.reactions for select to authenticated using (
  exists (select 1 from public.shared_catches c where c.id = catch_id and (c.user_id = auth.uid() or public.are_friends(auth.uid(), c.user_id))));
create policy "react_insert" on public.reactions for insert to authenticated with check (user_id = auth.uid());
create policy "react_delete" on public.reactions for delete to authenticated using (user_id = auth.uid());

-- Fotos: privater Speicher, Ordner je Nutzer; Freunde dürfen lesen
insert into storage.buckets (id, name, public) values ('photos', 'photos', false) on conflict (id) do nothing;
create policy "photo_insert_own" on storage.objects for insert to authenticated with check (bucket_id = 'photos' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "photo_update_own" on storage.objects for update to authenticated using (bucket_id = 'photos' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "photo_delete_own" on storage.objects for delete to authenticated using (bucket_id = 'photos' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "photo_read_friends" on storage.objects for select to authenticated using (
  bucket_id = 'photos' and ((storage.foldername(name))[1] = auth.uid()::text
  or public.are_friends(auth.uid(), ((storage.foldername(name))[1])::uuid)));
