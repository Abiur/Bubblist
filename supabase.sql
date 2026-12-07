-- Bubblist database setup. Paste this whole file into Supabase > SQL Editor > New query, then press Run.
-- Safe to run once. It creates two tables, locks them so each person only sees their own rows,
-- and adds three helper functions (new-user profile, delete my account, count my invited friends).

-- 1. People who signed up (you see these in Table Editor > profiles)
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  email text,
  marketing_opt_in boolean not null default false,
  referred_by text,
  consent_at timestamptz,
  created_at timestamptz not null default now()
);

-- 2. Each person's tasks (one row per person)
create table if not exists public.user_state (
  user_id uuid primary key references auth.users(id) on delete cascade,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

-- 3. Privacy: a signed-in person can only touch their own rows
alter table public.profiles enable row level security;
alter table public.user_state enable row level security;

drop policy if exists "profiles read own" on public.profiles;
create policy "profiles read own" on public.profiles for select using (auth.uid() = id);

drop policy if exists "profiles update own" on public.profiles;
create policy "profiles update own" on public.profiles for update using (auth.uid() = id);

drop policy if exists "state all own" on public.user_state;
create policy "state all own" on public.user_state for all
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- 4. When someone signs up, copy their details into profiles
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, email, full_name, marketing_opt_in, referred_by, consent_at)
  values (
    new.id,
    new.email,
    coalesce(new.raw_user_meta_data->>'full_name', ''),
    coalesce((new.raw_user_meta_data->>'marketing_opt_in')::boolean, false),
    nullif(new.raw_user_meta_data->>'referred_by', ''),
    nullif(new.raw_user_meta_data->>'consent_at', '')::timestamptz
  );
  return new;
end $$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- 5. "Delete my account" button in the app
create or replace function public.delete_my_account()
returns void language plpgsql security definer set search_path = public, auth as $$
begin
  delete from auth.users where id = auth.uid();
end $$;
revoke all on function public.delete_my_account() from public, anon;
grant execute on function public.delete_my_account() to authenticated;

-- 6. "Friends who joined" counter in the app
create or replace function public.my_referral_count()
returns int language sql security definer set search_path = public stable as $$
  select count(*)::int from public.profiles
  where referred_by = left(replace(auth.uid()::text, '-', ''), 8);
$$;
revoke all on function public.my_referral_count() from public, anon;
grant execute on function public.my_referral_count() to authenticated;

-- ---------------------------------------------------------------------------
-- Handy queries for you (run any time in the SQL Editor):
--   How many people signed up:     select count(*) from public.profiles;
--   Latest 20 sign-ups:            select full_name, email, created_at from public.profiles order by created_at desc limit 20;
--   Who agreed to tips by email:   select full_name, email from public.profiles where marketing_opt_in;
--   Sign-ups per day:              select created_at::date d, count(*) from public.profiles group by 1 order by 1 desc;
--   Who invited the most:          select referred_by, count(*) from public.profiles where referred_by is not null group by 1 order by 2 desc;
-- After any query, the Results panel has a "Download CSV" button.
-- ---------------------------------------------------------------------------
