-- =====================================================================
--  12/15 촬영 마스터플랜 · Supabase 설정
--  Supabase 대시보드 → SQL Editor → New query 에 전체를 붙여넣고 Run.
--  여러 번 실행해도 괜찮아요.
-- =====================================================================

-- ▼▼▼ 1) 팀 코드: 아래 '여기에-팀-코드' 를 팀원끼리 쓸 코드로 바꾸세요 ▼▼▼
create table if not exists public.team_settings (
  id int primary key default 1 check (id = 1),
  team_code text not null
);
alter table public.team_settings enable row level security;  -- 정책이 없으니 아무도 직접 못 읽어요
insert into public.team_settings (id, team_code)
values (1, '여기에-팀-코드')
on conflict (id) do update set team_code = excluded.team_code;
-- ▲▲▲ 팀 코드를 바꾸고 싶으면 이 줄만 고쳐서 다시 Run ▲▲▲


-- 2) 팀원 명단 (팀 코드를 입력한 기기만 등록됨)
create table if not exists public.members (
  uid uuid primary key references auth.users(id) on delete cascade,
  name text not null,
  joined_at timestamptz not null default now()
);
alter table public.members enable row level security;

create or replace function public.is_member()
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.members where uid = auth.uid());
$$;

create or replace function public.join_team(p_code text, p_name text)
returns boolean language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is null then return false; end if;
  if coalesce(trim(p_name), '') = '' then return false; end if;
  if not exists (select 1 from public.team_settings where team_code = p_code) then
    return false;
  end if;
  insert into public.members (uid, name) values (auth.uid(), left(trim(p_name), 20))
  on conflict (uid) do update set name = excluded.name;
  return true;
end $$;

create or replace function public.my_name()
returns text language sql stable security definer set search_path = public as $$
  select name from public.members where uid = auth.uid();
$$;


-- 3) 데이터 테이블
create table if not exists public.events (
  id uuid primary key default gen_random_uuid(),
  s int not null check (s between 1 and 31),
  e int not null check (e between 1 and 31 and e >= s),
  t text not null check (char_length(t) between 1 and 40),
  m text not null default '' check (char_length(m) <= 200),
  c text not null default 'etc' check (c in ('art','dir','meet','shoot','prod','etc')),
  by_name text,
  created_at timestamptz not null default now()
);

create table if not exists public.checks (
  id text primary key,
  done boolean not null default false,
  by_name text,
  updated_at timestamptz not null default now()
);
alter table public.checks drop constraint if exists checks_id_check;
alter table public.checks add constraint checks_id_check
  check (id ~ '^(c[0-9]+-[0-9]+|t-[0-9a-f-]{36})$');

-- 스태프가 직접 추가하는 체크리스트 항목
create table if not exists public.tasks (
  id uuid primary key default gen_random_uuid(),
  card int not null check (card between 0 and 99),
  text text not null check (char_length(text) between 1 and 80),
  by_name text,
  created_at timestamptz not null default now()
);

create table if not exists public.files (
  id uuid primary key default gen_random_uuid(),
  path text not null unique,
  name text not null,
  type text not null default '',
  size bigint not null default 0,
  cat text not null default 'etc' check (cat in ('sheet','board','script','art','prod','etc')),
  by_name text,
  created_at timestamptz not null default now()
);

-- 가편집본 (유튜브 링크)
create table if not exists public.videos (
  id uuid primary key default gen_random_uuid(),
  yid text not null check (yid ~ '^[A-Za-z0-9_-]{11}$'),
  title text not null default '' check (char_length(title) <= 40),
  memo text not null default '' check (char_length(memo) <= 300),
  by_name text,
  created_at timestamptz not null default now()
);
alter table public.videos enable row level security;
drop policy if exists "team only" on public.videos;
create policy "team only" on public.videos for all to authenticated using (public.is_member()) with check (public.is_member());
do $$ begin alter publication supabase_realtime add table public.videos; exception when duplicate_object then null; end $$;

alter table public.events enable row level security;
alter table public.checks enable row level security;
alter table public.files  enable row level security;
alter table public.tasks  enable row level security;

drop policy if exists "team only" on public.tasks;
create policy "team only" on public.tasks for all to authenticated using (public.is_member()) with check (public.is_member());
drop policy if exists "team only" on public.events;
drop policy if exists "team only" on public.checks;
drop policy if exists "team only" on public.files;
create policy "team only" on public.events for all to authenticated using (public.is_member()) with check (public.is_member());
create policy "team only" on public.checks for all to authenticated using (public.is_member()) with check (public.is_member());
create policy "team only" on public.files  for all to authenticated using (public.is_member()) with check (public.is_member());


-- 4) 실시간 반영 (누가 바꾸면 모두의 화면이 바로 바뀜)
do $$ begin alter publication supabase_realtime add table public.events; exception when duplicate_object then null; end $$;
do $$ begin alter publication supabase_realtime add table public.checks; exception when duplicate_object then null; end $$;
do $$ begin alter publication supabase_realtime add table public.files;  exception when duplicate_object then null; end $$;
do $$ begin alter publication supabase_realtime add table public.tasks;  exception when duplicate_object then null; end $$;


-- 5) 파일 저장소 (비공개 버킷, 파일당 최대 50MB)
insert into storage.buckets (id, name, public, file_size_limit)
values ('files', 'files', false, 52428800)
on conflict (id) do nothing;

drop policy if exists "team read files"   on storage.objects;
drop policy if exists "team upload files" on storage.objects;
drop policy if exists "team delete files" on storage.objects;
create policy "team read files"   on storage.objects for select to authenticated using (bucket_id = 'files' and public.is_member());
create policy "team upload files" on storage.objects for insert to authenticated with check (bucket_id = 'files' and public.is_member());
create policy "team delete files" on storage.objects for delete to authenticated using (bucket_id = 'files' and public.is_member());
