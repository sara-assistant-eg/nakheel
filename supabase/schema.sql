-- نخيل — schema 0.4.0: profiles / palms / orders / diagnoses with row level security.
-- Every table is owned by auth.users(id); a row is visible only to its owner.

create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  name text not null default '',
  phone text,
  job text,
  address text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.palms (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  name text not null,
  planted_on date,
  notes text,
  created_at timestamptz not null default now()
);
create index if not exists palms_user_idx on public.palms (user_id);

create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  title text not null,
  total numeric(10, 2) not null default 0,
  address text,
  slot text,
  status text not null default 'new',
  created_at timestamptz not null default now()
);
create index if not exists orders_user_idx on public.orders (user_id);

create table if not exists public.diagnoses (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  palm_id uuid references public.palms (id) on delete set null,
  disease_name text not null,
  severity text,
  confidence numeric(4, 3),
  engine_label text,
  local_only boolean not null default true,
  image_path text,
  plan jsonb,
  created_at timestamptz not null default now()
);
create index if not exists diagnoses_user_idx on public.diagnoses (user_id);

-- RLS on, one policy per operation per table, always keyed on auth.uid().
alter table public.profiles enable row level security;
alter table public.palms enable row level security;
alter table public.orders enable row level security;
alter table public.diagnoses enable row level security;

drop policy if exists profiles_select_own on public.profiles;
drop policy if exists profiles_insert_own on public.profiles;
drop policy if exists profiles_update_own on public.profiles;
create policy profiles_select_own on public.profiles for select using (auth.uid() = id);
create policy profiles_insert_own on public.profiles for insert with check (auth.uid() = id);
create policy profiles_update_own on public.profiles for update using (auth.uid() = id) with check (auth.uid() = id);

drop policy if exists palms_select_own on public.palms;
drop policy if exists palms_insert_own on public.palms;
drop policy if exists palms_update_own on public.palms;
drop policy if exists palms_delete_own on public.palms;
create policy palms_select_own on public.palms for select using (auth.uid() = user_id);
create policy palms_insert_own on public.palms for insert with check (auth.uid() = user_id);
create policy palms_update_own on public.palms for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy palms_delete_own on public.palms for delete using (auth.uid() = user_id);

drop policy if exists orders_select_own on public.orders;
drop policy if exists orders_insert_own on public.orders;
drop policy if exists orders_update_own on public.orders;
drop policy if exists orders_delete_own on public.orders;
create policy orders_select_own on public.orders for select using (auth.uid() = user_id);
create policy orders_insert_own on public.orders for insert with check (auth.uid() = user_id);
create policy orders_update_own on public.orders for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy orders_delete_own on public.orders for delete using (auth.uid() = user_id);

drop policy if exists diagnoses_select_own on public.diagnoses;
drop policy if exists diagnoses_insert_own on public.diagnoses;
drop policy if exists diagnoses_update_own on public.diagnoses;
drop policy if exists diagnoses_delete_own on public.diagnoses;
create policy diagnoses_select_own on public.diagnoses for select using (auth.uid() = user_id);
create policy diagnoses_insert_own on public.diagnoses for insert with check (auth.uid() = user_id);
create policy diagnoses_update_own on public.diagnoses for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy diagnoses_delete_own on public.diagnoses for delete using (auth.uid() = user_id);

-- A profile row appears by itself when someone signs up.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, name, phone, job, address)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'name', ''),
    new.raw_user_meta_data ->> 'phone',
    new.raw_user_meta_data ->> 'job',
    new.raw_user_meta_data ->> 'address'
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Only signed-in users reach these tables through the API.
grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on public.profiles, public.palms, public.orders, public.diagnoses to authenticated;
