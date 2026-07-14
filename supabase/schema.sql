-- ─────────────────────────────────────────────────────────────────────────────
-- TraceIt — Supabase Schema (snake_case, corrected)
-- Run this in your Supabase SQL Editor to set up all tables.
-- Drop existing tables first if re-creating.
-- ─────────────────────────────────────────────────────────────────────────────

-- Drop tables in reverse dependency order
drop table if exists found_items cascade;
drop table if exists lost_items cascade;
drop table if exists profiles cascade;

-- ─────────────────────────────────────────────────────────────────────────────
-- PROFILES
-- ─────────────────────────────────────────────────────────────────────────────
create table profiles (
  id          uuid primary key references auth.users(id) on delete cascade,
  name        text not null default '',
  email       text not null default '',
  year        text not null default '',
  branch      text not null default '',
  role        text not null default 'student',
  created_at  timestamptz not null default now()
);

-- Allow users to read/write only their own profile
alter table profiles enable row level security;

create policy "Users can view own profile"
  on profiles for select
  using (auth.uid() = id);

create policy "Users can insert own profile"
  on profiles for insert
  with check (auth.uid() = id);

create policy "Users can update own profile"
  on profiles for update
  using (auth.uid() = id);

-- ─────────────────────────────────────────────────────────────────────────────
-- LOST ITEMS
-- ─────────────────────────────────────────────────────────────────────────────
create table lost_items (
  id                       uuid primary key default gen_random_uuid(),
  title                    text not null,
  description              text not null default '',
  category                 text not null,
  location                 text not null,
  date_lost                timestamptz not null,
  reporter_name            text not null default '',
  reporter_avatar          text not null default '?',
  reporter_id              uuid references auth.users(id) on delete set null,
  reporter_role            text not null default 'student',
  contact_email            text,
  reward                   text,
  image_url                text,
  lost_status              text not null default 'active',     -- active | matched | resolved
  matched_found_item_id    uuid,
  matched_found_item_title text,
  matched_at               timestamptz,
  match_confirmed_by_owner boolean not null default false,
  resolved_at              timestamptz,
  created_at               timestamptz not null default now(),
  updated_at               timestamptz not null default now()
);

alter table lost_items enable row level security;

create policy "Anyone can view lost items"
  on lost_items for select
  using (true);

create policy "Authenticated users can insert lost items"
  on lost_items for insert
  with check (auth.uid() is not null);

create policy "Reporter can update own lost item"
  on lost_items for update
  using (auth.uid() = reporter_id);

-- ─────────────────────────────────────────────────────────────────────────────
-- FOUND ITEMS
-- ─────────────────────────────────────────────────────────────────────────────
create table found_items (
  id                      uuid primary key default gen_random_uuid(),
  title                   text not null,
  description             text not null default '',
  category                text not null,
  location                text not null,
  date                    timestamptz not null,
  reporter_name           text not null default '',
  reporter_avatar         text not null default '?',
  reporter_id             uuid references auth.users(id) on delete set null,
  reporter_role           text not null default 'student',
  contact_email           text,
  handover_location       text,
  image_url               text,
  status                  text not null default 'available',   -- available | claimed | returned
  submit_to_authority     boolean not null default false,
  target_authority_id     text,
  target_authority_name   text,
  current_holder          text,
  current_holder_role     text,
  authority_accepted_at   timestamptz,
  verification_question   text,
  verification_answer     text,
  claim_status            text not null default 'unclaimed',   -- unclaimed | pending_verification | verified | handed_over
  claimant_id             uuid references auth.users(id) on delete set null,
  claimant_name           text,
  is_identity_revealed    boolean not null default false,
  handover_confirmed_at   timestamptz,
  created_at              timestamptz not null default now(),
  updated_at              timestamptz not null default now()
);

alter table found_items enable row level security;

create policy "Anyone can view found items"
  on found_items for select
  using (true);

create policy "Authenticated users can insert found items"
  on found_items for insert
  with check (auth.uid() is not null);

create policy "Reporter can update own found item"
  on found_items for update
  using (auth.uid() = reporter_id);

-- ─────────────────────────────────────────────────────────────────────────────
-- STORAGE (item-images bucket)
-- Run separately in the Supabase Storage section or uncomment below:
-- ─────────────────────────────────────────────────────────────────────────────
-- insert into storage.buckets (id, name, public) values ('item-images', 'item-images', true);
-- 
-- create policy "Public image read"
--   on storage.objects for select
--   using (bucket_id = 'item-images');
-- 
-- create policy "Authenticated image upload"
--   on storage.objects for insert
--   with check (bucket_id = 'item-images' and auth.uid() is not null);
