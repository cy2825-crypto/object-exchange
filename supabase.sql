
create extension if not exists pgcrypto;
create table if not exists public.rooms (id uuid primary key default gen_random_uuid(), code text unique not null, title text default 'Object Exchange', phase text default 'upload' check(phase in ('upload','responses','wall')), created_at timestamptz default now());
create table if not exists public.participants (id uuid primary key default gen_random_uuid(), room_id uuid references public.rooms on delete cascade, display_name text not null, browser_token text not null, created_at timestamptz default now(), unique(room_id,browser_token));
create table if not exists public.submissions (id uuid primary key default gen_random_uuid(), room_id uuid references public.rooms on delete cascade, participant_id uuid references public.participants on delete cascade, image_path text not null, created_at timestamptz default now(), unique(room_id,participant_id));
create table if not exists public.assignments (id uuid primary key default gen_random_uuid(), room_id uuid references public.rooms on delete cascade, recipient_id uuid references public.participants on delete cascade, submission_id uuid references public.submissions on delete cascade, created_at timestamptz default now(), unique(room_id,recipient_id), unique(room_id,submission_id));
create table if not exists public.responses (id uuid primary key default gen_random_uuid(), room_id uuid references public.rooms on delete cascade, participant_id uuid references public.participants on delete cascade, entry_one text not null, entry_two text not null, entry_three text not null, created_at timestamptz default now(), unique(room_id,participant_id));
alter table public.rooms enable row level security;
alter table public.participants enable row level security;
alter table public.submissions enable row level security;
alter table public.assignments enable row level security;
alter table public.responses enable row level security;
create policy "public mvp rooms" on public.rooms for all to anon,authenticated using(true) with check(true);
create policy "public mvp participants" on public.participants for all to anon,authenticated using(true) with check(true);
create policy "public mvp submissions" on public.submissions for all to anon,authenticated using(true) with check(true);
create policy "public mvp assignments" on public.assignments for all to anon,authenticated using(true) with check(true);
create policy "public mvp responses" on public.responses for all to anon,authenticated using(true) with check(true);
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values('object-images','object-images',true,10485760,array['image/jpeg','image/png','image/webp','image/gif']) on conflict(id) do update set public=true;
create policy "public image uploads" on storage.objects for insert to anon,authenticated with check(bucket_id='object-images');
create policy "public image reads" on storage.objects for select to anon,authenticated using(bucket_id='object-images');

-- Add the app tables to Supabase Realtime so other browsers see changes.
do $$ begin alter publication supabase_realtime add table public.participants; exception when others then null; end $$;
do $$ begin alter publication supabase_realtime add table public.submissions; exception when others then null; end $$;
do $$ begin alter publication supabase_realtime add table public.assignments; exception when others then null; end $$;
do $$ begin alter publication supabase_realtime add table public.responses; exception when others then null; end $$;
do $$ begin alter publication supabase_realtime add table public.rooms; exception when others then null; end $$;
