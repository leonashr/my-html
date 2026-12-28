-- Run in a NEW private Supabase project. No location data is stored in GitHub.
begin;
create table public.location_share_pairs (
 sender_id uuid not null references auth.users(id) on delete cascade,
 recipient_id uuid not null references auth.users(id) on delete cascade,
 recipient_label text not null check (char_length(recipient_label) between 1 and 120),
 primary key(sender_id, recipient_id),
 check(sender_id <> recipient_id)
);
create table public.location_shares (
 id uuid primary key default gen_random_uuid(),
 sender_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 recipient_id uuid not null references auth.users(id) on delete cascade,
 city text not null check(char_length(city)<=120),
 region text not null check(char_length(region)<=120),
 country text not null check(char_length(country)<=120),
 latitude numeric(4,1) not null check(latitude between -90 and 90),
 longitude numeric(4,1) not null check(longitude between -180 and 180),
 created_at timestamptz not null default now()
);
create index location_shares_recipient_idx on public.location_shares(recipient_id,created_at desc);
alter table public.location_share_pairs enable row level security;
alter table public.location_shares enable row level security;
revoke all on public.location_share_pairs,public.location_shares from anon,authenticated;
grant select on public.location_share_pairs to authenticated;
grant select,delete on public.location_shares to authenticated;
grant insert(recipient_id,city,region,country,latitude,longitude) on public.location_shares to authenticated;
create policy "participants can read pairing" on public.location_share_pairs for select to authenticated using (auth.uid()=sender_id or auth.uid()=recipient_id);
create policy "sender can explicitly share to paired recipient" on public.location_shares for insert to authenticated with check (sender_id=auth.uid() and exists(select 1 from public.location_share_pairs p where p.sender_id=auth.uid() and p.recipient_id=location_shares.recipient_id));
create policy "participants can read their shared rows" on public.location_shares for select to authenticated using(auth.uid()=sender_id or auth.uid()=recipient_id);
create policy "participants can delete shared rows" on public.location_shares for delete to authenticated using(auth.uid()=sender_id or auth.uid()=recipient_id);
commit;
-- Create/invite two users in Authentication. Only with their agreement, add a pairing in SQL editor:
-- insert into public.location_share_pairs(sender_id,recipient_id,recipient_label)
-- values ('SENDER-USER-UUID','RECIPIENT-USER-UUID','Recipient real name');
-- Revoke future sharing by deleting the pairing; remove past shares separately if requested.
