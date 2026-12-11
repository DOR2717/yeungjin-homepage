-- 영진전문대학교 홈페이지 Supabase 스키마
-- 로그인(아이디/비밀번호)은 Supabase Auth(auth.users)를 사용합니다. 비밀번호는 별도 테이블에 저장하지 않습니다.

-- ===== 1. 회원 프로필 =====
create table if not exists public.profiles (
  id         uuid primary key references auth.users(id) on delete cascade,
  username   text unique not null,
  created_at timestamptz default now()
);
alter table public.profiles enable row level security;
create policy "own profile read"   on public.profiles for select using (auth.uid() = id);
create policy "own profile update" on public.profiles for update using (auth.uid() = id);
create policy "profiles read all members" on public.profiles for select to authenticated using (true);
grant select on public.profiles to authenticated;

-- 가입 시 이메일 앞부분을 username 으로 자동 생성
create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, username) values (new.id, split_part(new.email,'@',1)) on conflict do nothing;
  return new;
end $$;
create trigger on_auth_user_created after insert on auth.users
for each row execute function public.handle_new_user();

-- ===== 2. 게시판 =====
create table public.boards (
  id   text primary key,
  name text not null,
  sort int  not null default 0
);
insert into public.boards (id, name, sort) values ('notice','공지',1), ('free','자유게시판',2);

create table public.posts (
  id         bigint generated always as identity primary key,
  board      text not null references public.boards(id),
  user_id    uuid not null references auth.users(id) on delete cascade default auth.uid(),
  title      text not null,
  content    text not null,
  views      integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index on public.posts (board, created_at desc);

create table public.comments (
  id         bigint generated always as identity primary key,
  post_id    bigint not null references public.posts(id) on delete cascade,
  user_id    uuid not null references auth.users(id) on delete cascade default auth.uid(),
  content    text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- ===== 3. 보안(RLS): 로그인 회원만 읽기/쓰기, 수정·삭제는 본인만 =====
alter table public.boards   enable row level security;
alter table public.posts    enable row level security;
alter table public.comments enable row level security;

create policy "boards read"   on public.boards   for select to authenticated using (true);
create policy "posts read"    on public.posts    for select to authenticated using (true);
create policy "comments read" on public.comments for select to authenticated using (true);
create policy "posts insert"    on public.posts    for insert to authenticated with check (user_id = auth.uid());
create policy "comments insert" on public.comments for insert to authenticated with check (user_id = auth.uid());
create policy "posts update"    on public.posts    for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "comments update" on public.comments for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "posts delete"    on public.posts    for delete to authenticated using (user_id = auth.uid());
create policy "comments delete" on public.comments for delete to authenticated using (user_id = auth.uid());

grant select on public.boards to authenticated;
grant select, insert, update, delete on public.posts, public.comments to authenticated;

-- ===== 4. 조회수 증가 함수 =====
create or replace function public.increment_views(pid bigint) returns void
language sql security definer set search_path = public as
$$ update public.posts set views = views + 1 where id = pid; $$;
revoke all on function public.increment_views(bigint) from public, anon;
grant execute on function public.increment_views(bigint) to authenticated;
