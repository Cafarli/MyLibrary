-- Kitabxanam: Supabase təhlükəsizlik siyasətləri
-- Bu skript mövcud cədvəlləri saxlayır, siyasətləri yeniləyir və covers bucket-ini PRIVATE edir.

create table if not exists public.books (
  id text primary key,
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  data jsonb not null,
  updated_at timestamptz not null default now()
);

create table if not exists public.settings (
  user_id uuid primary key default auth.uid() references auth.users on delete cascade,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.books enable row level security;
alter table public.books force row level security;
alter table public.settings enable row level security;
alter table public.settings force row level security;

revoke all on table public.books from anon, public;
revoke all on table public.settings from anon, public;
grant select, insert, update, delete on table public.books to authenticated;
grant select, insert, update, delete on table public.settings to authenticated;

drop policy if exists "own books" on public.books;
create policy "own books" on public.books
  for all to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "own settings" on public.settings;
create policy "own settings" on public.settings
  for all to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- Şəkillər artıq public URL ilə açılmır. Sayt giriş etmiş istifadəçi üçün
-- qısaömürlü signed URL yaradır. Köhnə şəkillərin obyektləri saxlanılır.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('covers', 'covers', false, 10485760, array['image/jpeg','image/png','image/webp','image/gif'])
on conflict (id) do update
set public = false,
    file_size_limit = 10485760,
    allowed_mime_types = array['image/jpeg','image/png','image/webp','image/gif'];

drop policy if exists "upload own covers" on storage.objects;
drop policy if exists "update own covers" on storage.objects;
drop policy if exists "delete own covers" on storage.objects;
drop policy if exists "read own covers" on storage.objects;

create policy "read own covers" on storage.objects
  for select to authenticated
  using (bucket_id = 'covers' and (storage.foldername(name))[1] = auth.uid()::text);

create policy "upload own covers" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'covers' and (storage.foldername(name))[1] = auth.uid()::text);

create policy "update own covers" on storage.objects
  for update to authenticated
  using (bucket_id = 'covers' and (storage.foldername(name))[1] = auth.uid()::text)
  with check (bucket_id = 'covers' and (storage.foldername(name))[1] = auth.uid()::text);

create policy "delete own covers" on storage.objects
  for delete to authenticated
  using (bucket_id = 'covers' and (storage.foldername(name))[1] = auth.uid()::text);
