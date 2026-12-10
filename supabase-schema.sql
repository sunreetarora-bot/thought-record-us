-- Thought Record (US test): run this once in a NEW Supabase project → SQL Editor.
-- Every table has Row Level Security, so each signed-in user can only touch their own rows.
-- Entries are stored only as ciphertext in records.data; the server never sees the text.

-- 1) Wrapped encryption keys (one row per user)
create table if not exists public.keys (
  user_id     uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  salt        text not null,
  wrapped_pw  text not null,
  rsalt       text not null,
  wrapped_rec text not null,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

-- 2) Encrypted records. The plain columns exist only for the app's old-format migration and stay null.
create table if not exists public.records (
  user_id    uuid not null default auth.uid() references auth.users (id) on delete cascade,
  id         text not null check (char_length(id) between 4 and 64),
  data       text,
  "when"     text,
  situation  text,
  thought    text,
  emotions   jsonb,
  behavior   text,
  created_at timestamptz not null default now(),
  primary key (user_id, id)
);

-- 3) Activity: one row per user per day they saved something. Date and source only, never content.
create table if not exists public.activity (
  user_id    uuid not null default auth.uid() references auth.users (id) on delete cascade,
  day        date not null,
  src        text check (src is null or src ~ '^[A-Za-z0-9_-]{1,40}$'),
  created_at timestamptz not null default now(),
  primary key (user_id, day)
);

alter table public.keys     enable row level security;
alter table public.records  enable row level security;
alter table public.activity enable row level security;

-- keys: full access to own row
create policy "own keys select" on public.keys for select to authenticated using (user_id = (select auth.uid()));
create policy "own keys insert" on public.keys for insert to authenticated with check (user_id = (select auth.uid()));
create policy "own keys update" on public.keys for update to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "own keys delete" on public.keys for delete to authenticated using (user_id = (select auth.uid()));

-- records: full access to own rows
create policy "own records select" on public.records for select to authenticated using (user_id = (select auth.uid()));
create policy "own records insert" on public.records for insert to authenticated with check (user_id = (select auth.uid()));
create policy "own records update" on public.records for update to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "own records delete" on public.records for delete to authenticated using (user_id = (select auth.uid()));

-- activity: users can add and see only their own days (Postgres needs the select policy for "on conflict do nothing")
create policy "own activity insert" on public.activity for insert to authenticated with check (user_id = (select auth.uid()));
create policy "own activity select" on public.activity for select to authenticated using (user_id = (select auth.uid()));

-- Anonymous visitors get nothing
revoke all on public.keys, public.records, public.activity from anon;


-- ===================== RETENTION REPORT (run in SQL Editor) =====================
-- Day 0 = the first day a user saved anything. Counts only dates, never content.
-- Change 'reddit_ad' or remove the src filter to see all sources.
--
-- with first as (
--   select user_id, min(day) as d0, (array_agg(src order by day))[1] as src
--   from public.activity group by user_id
-- ),
-- a as (
--   select a.user_id, f.src, a.day - f.d0 as n
--   from public.activity a join first f using (user_id)
-- ),
-- per_user as (
--   select user_id, src,
--          bool_or(n = 1)               as d1,
--          bool_or(n between 6 and 8)   as d7,
--          count(*) filter (where n between 0 and 6) as days_in_week1
--   from a group by user_id, src
-- )
-- select coalesce(src, '(none)') as src,
--        count(*)                                  as activated_users,
--        count(*) filter (where d1)                as d1_return,
--        count(*) filter (where d7)                as d7_return,
--        count(*) filter (where days_in_week1 >= 2) as repeat_2plus_days,
--        count(*) filter (where days_in_week1 >= 3) as repeat_3plus_days
-- from per_user
-- group by src
-- order by activated_users desc;
--
-- Signups (including people who never saved an entry):
-- select count(*) from auth.users where created_at > now() - interval '30 days';
