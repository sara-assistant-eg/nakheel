-- Columns the app needs to mirror its on-device records into the database.
-- The device generates the ids; the database keeps its own uuid primary key
-- and a per-user local_id so a re-sync is idempotent.

alter table public.orders
  add column if not exists local_id text,
  add column if not exists kind text not null default 'order',
  add column if not exists lines jsonb;

alter table public.palms
  add column if not exists local_id text,
  add column if not exists variety text,
  add column if not exists plot text,
  add column if not exists health int not null default 100;

alter table public.diagnoses
  add column if not exists local_id text,
  add column if not exists palm_local_id text,
  add column if not exists at timestamptz not null default now();

create unique index if not exists orders_user_local_idx on public.orders (user_id, local_id);
create unique index if not exists palms_user_local_idx on public.palms (user_id, local_id);
create unique index if not exists diagnoses_user_local_idx on public.diagnoses (user_id, local_id);
