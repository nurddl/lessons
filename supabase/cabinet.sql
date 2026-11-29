-- Кабинет родителя: выполните в Supabase -> SQL Editor -> New query -> Run
-- (сначала выполните hardening.sql, порядок не принципиален)
-- Снимок данных одного ученика, доступный по секретной ссылке без входа.
create table if not exists public.cabinets (
  token      text primary key check (length(token) >= 24),
  user_id    uuid not null references auth.users(id) on delete cascade,
  student_id text not null,
  data       jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.cabinets enable row level security;

-- Анонимная роль не имеет прямого доступа к таблице вообще
revoke all on public.cabinets from anon;
revoke all on public.cabinets from authenticated;
grant select, insert, update, delete on public.cabinets to authenticated;

-- Репетитор управляет только своими ссылками
drop policy if exists "cab own all" on public.cabinets;
create policy "cab own all" on public.cabinets for all to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);

-- Единственный путь для родителя: функция, которая отдаёт ОДНУ запись по точному токену.
-- SECURITY DEFINER здесь намеренный: без него анониму пришлось бы открывать таблицу целиком.
create or replace function public.get_cabinet(p_token text)
returns jsonb
language sql
security definer
set search_path = ''
stable
as $$
  select c.data from public.cabinets c
  where c.token = p_token and length(p_token) >= 24
$$;

revoke all on function public.get_cabinet(text) from public;
grant execute on function public.get_cabinet(text) to anon, authenticated;
