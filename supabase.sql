-- 在 Supabase 的 SQL Editor 里整段粘贴运行一次。
-- 运行前，把下面 YOUR_EMAIL@example.com 换成你自己布置礼物用的那个账号邮箱。

-- 谁可以布置礼物
create table if not exists public.admins (email text primary key);
insert into public.admins values ('YOUR_EMAIL@example.com') on conflict do nothing;

create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.admins where email = auth.jwt() ->> 'email')
$$;

-- 树的设置（标题、开始日期、每天几点、共几份、两个人的名字）
create table if not exists public.settings (
  id   int primary key default 1 check (id = 1),
  data jsonb not null default '{}'
);
insert into public.settings (id, data) values
  (1, '{"title":"给你的圣诞树","sub":"","start":"2026-12-06","time":"17:00","tzo":540,"count":17,"people":["我","你"],"places":["seoul","la"]}')
on conflict do nothing;

-- 每天的礼物：没到 unlock_at，对方读不到这一行
create table if not exists public.gifts (
  day       int primary key check (day between 1 and 19),
  photo     text not null default '',
  caption   text not null default '' check (char_length(caption) <= 300),
  unlock_at timestamptz not null
);

-- 树上的卡片
create table if not exists public.notes (
  day text not null check (day ~ '^\d{4}-\d{2}-\d{2}$'),
  who text not null check (char_length(who) between 1 and 12),
  t   text not null check (char_length(t) between 1 and 200),
  at  timestamptz not null default now(),
  primary key (day, who)
);

alter table public.admins   enable row level security;
alter table public.settings enable row level security;
alter table public.gifts    enable row level security;
alter table public.notes    enable row level security;

create policy settings_read  on public.settings for select to authenticated using (true);
create policy settings_write on public.settings for all    to authenticated using (public.is_admin()) with check (public.is_admin());

create policy gifts_read  on public.gifts for select to authenticated using (unlock_at <= now() or public.is_admin());
create policy gifts_write on public.gifts for all    to authenticated using (public.is_admin()) with check (public.is_admin());

create policy notes_read on public.notes for select to authenticated using (true);
create policy notes_add  on public.notes for insert to authenticated with check (true);
create policy notes_edit on public.notes for update to authenticated using (true) with check (true);
create policy notes_del  on public.notes for delete to authenticated using (true);

-- 照片：不公开的存储桶，解锁前对方拿不到
insert into storage.buckets (id, name, public) values ('gifts', 'gifts', false) on conflict do nothing;

create policy gift_photos_read on storage.objects for select to authenticated using (
  bucket_id = 'gifts' and (
    public.is_admin()
    or exists (select 1 from public.gifts g where g.photo = storage.objects.name and g.unlock_at <= now())
  )
);
create policy gift_photos_add  on storage.objects for insert to authenticated with check (bucket_id = 'gifts' and public.is_admin());
create policy gift_photos_edit on storage.objects for update to authenticated using (bucket_id = 'gifts' and public.is_admin());
create policy gift_photos_del  on storage.objects for delete to authenticated using (bucket_id = 'gifts' and public.is_admin());
