-- Усиление защиты tutor_data. Безопасно запускать повторно.
-- Supabase -> SQL Editor -> New query -> Run

-- 1) Анонимная роль вообще не должна иметь прав на таблицу с данными репетитора
revoke all on public.tutor_data from anon;
-- 2) Вошедшему пользователю нужны только 4 обычные операции (без TRUNCATE и т.п.)
revoke all on public.tutor_data from authenticated;
grant select, insert, update, delete on public.tutor_data to authenticated;

-- 3) Политики только для вошедших и с кэшируемым auth.uid()
drop policy if exists "own select" on public.tutor_data;
drop policy if exists "own insert" on public.tutor_data;
drop policy if exists "own update" on public.tutor_data;
drop policy if exists "own delete" on public.tutor_data;

create policy "own select" on public.tutor_data for select to authenticated
  using ((select auth.uid()) = user_id);
create policy "own insert" on public.tutor_data for insert to authenticated
  with check ((select auth.uid()) = user_id);
create policy "own update" on public.tutor_data for update to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "own delete" on public.tutor_data for delete to authenticated
  using ((select auth.uid()) = user_id);
