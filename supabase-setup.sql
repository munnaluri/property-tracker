
-- PROPERTY TRACKER: run this in Supabase SQL Editor.

create table if not exists public.properties (
 id uuid primary key default gen_random_uuid(),
 title text not null,
 unit_number text not null default '',
 location text not null,
 type text default 'Apartment',
 status text default 'Available',
 area numeric default 0,
 rate numeric default 0,
 description text default '',
 photos text[] default '{}',
 owner_name text default '',
 owner_phone text default '',
 created_at timestamptz default now()
);

-- Add unit_number to databases created with the older setup.
alter table public.properties
 add column if not exists unit_number text not null default '';

create table if not exists public.buyers (
 id uuid primary key default gen_random_uuid(),
 property_id uuid references public.properties(id) on delete set null,
 property_title text,
 name text not null,
 phone text not null,
 email text default '',
 message text default '',
 status text default 'New',
 created_at timestamptz default now()
);

create table if not exists public.reminders (
 id uuid primary key default gen_random_uuid(),
 title text not null,
 due_at timestamptz not null,
 notes text default '',
 property_id uuid references public.properties(id) on delete set null,
 done boolean default false,
 created_at timestamptz default now()
);

alter table public.properties enable row level security;
alter table public.buyers enable row level security;
alter table public.reminders enable row level security;

create policy "Public can view properties"
 on public.properties for select using (true);

create policy "Admins manage properties"
 on public.properties for all to authenticated
 using ((auth.jwt()->'app_metadata'->>'role') = 'admin')
 with check ((auth.jwt()->'app_metadata'->>'role') = 'admin');

create policy "Anyone can submit buyer enquiry"
 on public.buyers for insert with check (true);

create policy "Admins read and manage buyers"
 on public.buyers for all to authenticated
 using ((auth.jwt()->'app_metadata'->>'role') = 'admin')
 with check ((auth.jwt()->'app_metadata'->>'role') = 'admin');

create policy "Admins manage reminders"
 on public.reminders for all to authenticated
 using ((auth.jwt()->'app_metadata'->>'role') = 'admin')
 with check ((auth.jwt()->'app_metadata'->>'role') = 'admin');

insert into storage.buckets (id,name,public)
values ('property-photos','property-photos',true)
on conflict (id) do nothing;

create policy "Public can view property photos"
 on storage.objects for select
 using (bucket_id='property-photos');

create policy "Admins upload property photos"
 on storage.objects for insert to authenticated
 with check (
  bucket_id='property-photos'
  and (auth.jwt()->'app_metadata'->>'role')='admin'
 );

create policy "Admins update property photos"
 on storage.objects for update to authenticated
 using (
  bucket_id='property-photos'
  and (auth.jwt()->'app_metadata'->>'role')='admin'
 );

create policy "Admins delete property photos"
 on storage.objects for delete to authenticated
 using (
  bucket_id='property-photos'
  and (auth.jwt()->'app_metadata'->>'role')='admin'
 );

-- Create the admin in Supabase Authentication > Users,
-- then assign app_metadata role=admin using a trusted
-- server/admin process.
-- Never expose the service_role key in this website.
