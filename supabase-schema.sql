-- شغّل هذا الملف مرة واحدة في Supabase > SQL Editor.
-- أنشئ مستخدم الإدارة بنفسك من Authentication > Users > Add user.
-- عطّل التسجيل العام (Allow new users to sign up) من إعدادات Authentication.

create extension if not exists pgcrypto;

create table if not exists public.procedures (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text not null default '',
  event_date date,
  image_urls text[] not null default '{}',
  image_paths text[] not null default '{}',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.gallery_images (
  id uuid primary key default gen_random_uuid(),
  image_url text not null,
  image_path text not null,
  created_at timestamptz not null default now()
);

alter table public.procedures enable row level security;
alter table public.gallery_images enable row level security;

drop policy if exists "Public can read procedures" on public.procedures;
create policy "Public can read procedures" on public.procedures for select using (true);
drop policy if exists "Authenticated admins can insert procedures" on public.procedures;
create policy "Authenticated admins can insert procedures" on public.procedures for insert to authenticated with check (true);
drop policy if exists "Authenticated admins can update procedures" on public.procedures;
create policy "Authenticated admins can update procedures" on public.procedures for update to authenticated using (true) with check (true);
drop policy if exists "Authenticated admins can delete procedures" on public.procedures;
create policy "Authenticated admins can delete procedures" on public.procedures for delete to authenticated using (true);

drop policy if exists "Public can read gallery" on public.gallery_images;
create policy "Public can read gallery" on public.gallery_images for select using (true);
drop policy if exists "Authenticated admins can insert gallery" on public.gallery_images;
create policy "Authenticated admins can insert gallery" on public.gallery_images for insert to authenticated with check (true);
drop policy if exists "Authenticated admins can delete gallery" on public.gallery_images;
create policy "Authenticated admins can delete gallery" on public.gallery_images for delete to authenticated using (true);

-- أنشئ Storage bucket باسم site-media واجعله Public.
insert into storage.buckets (id, name, public)
values ('site-media', 'site-media', true)
on conflict (id) do update set public = true;

drop policy if exists "Public can view site media" on storage.objects;
create policy "Public can view site media" on storage.objects for select using (bucket_id = 'site-media');
drop policy if exists "Authenticated admins can upload site media" on storage.objects;
create policy "Authenticated admins can upload site media" on storage.objects for insert to authenticated with check (bucket_id = 'site-media');
drop policy if exists "Authenticated admins can update site media" on storage.objects;
create policy "Authenticated admins can update site media" on storage.objects for update to authenticated using (bucket_id = 'site-media') with check (bucket_id = 'site-media');
drop policy if exists "Authenticated admins can delete site media" on storage.objects;
create policy "Authenticated admins can delete site media" on storage.objects for delete to authenticated using (bucket_id = 'site-media');
