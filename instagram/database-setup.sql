-- Run in Supabase SQL Editor after creating two distinct, verified Auth users.
-- Replace the two placeholder UUIDs below with actual Auth user UUIDs.
-- The placeholders deliberately cause this transaction to fail until replaced.
begin;
create table public.voluntary_location_shares (
 id uuid primary key default gen_random_uuid(),
 sender_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 recipient_id uuid not null default 'REPLACE_RECIPIENT_UUID'::uuid references auth.users(id) on delete cascade,
 city text not null check (char_length(city)<=120),
 region text not null check (char_length(region)<=120),
 country text not null check (char_length(country)<=120),
 latitude numeric(3,1) not null check (latitude between -90 and 90),
 longitude numeric(4,1) not null check (longitude between -180 and 180),
 provider text not null check (provider in ('GeoJS','ipapi.co')),
 shared_at timestamptz not null default now(),
 consent_version text not null check (consent_version='direct-v1'),
 check(sender_id<>recipient_id)
);
alter table public.voluntary_location_shares enable row level security;
revoke all on public.voluntary_location_shares from public, anon, authenticated;
grant select,delete on public.voluntary_location_shares to authenticated;
grant insert (city,region,country,latitude,longitude,provider,consent_version) on public.voluntary_location_shares to authenticated;
create policy sender_can_share on public.voluntary_location_shares for insert to authenticated with check (
 sender_id=(select auth.uid()) and sender_id='REPLACE_SENDER_UUID'::uuid and recipient_id='REPLACE_RECIPIENT_UUID'::uuid
);
create policy parties_can_read on public.voluntary_location_shares for select to authenticated using ((select auth.uid()) in (sender_id,recipient_id));
create policy parties_can_delete on public.voluntary_location_shares for delete to authenticated using ((select auth.uid()) in (sender_id,recipient_id));
commit;
-- Disable public sign-ups in Auth settings. Both users should use their own credentials.
-- Do not commit actual account UUIDs or credentials to GitHub.