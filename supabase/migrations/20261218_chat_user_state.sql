-- Chat LAAB: stato personale di lettura e archivio chat per utente.
-- Non cancella mai message_threads o messages condivisi.
create table if not exists public.chat_user_state (
  profile_id uuid not null references public.profiles(id) on delete cascade,
  thread_id uuid not null references public.message_threads(id) on delete cascade,
  last_read_at timestamptz,
  hidden_at timestamptz,
  updated_at timestamptz not null default now(),
  primary key (profile_id, thread_id)
);

alter table public.chat_user_state enable row level security;

drop policy if exists "chat state read own studio profile" on public.chat_user_state;
create policy "chat state read own studio profile"
on public.chat_user_state for select to authenticated
using (exists (
  select 1 from public.profiles p
  join public.message_threads t on t.id = chat_user_state.thread_id and t.studio_id = p.studio_id
  where p.id = chat_user_state.profile_id and p.auth_user_id = auth.uid() and p.is_active = true
));

drop policy if exists "chat state insert own studio profile" on public.chat_user_state;
create policy "chat state insert own studio profile"
on public.chat_user_state for insert to authenticated
with check (exists (
  select 1 from public.profiles p
  join public.message_threads t on t.id = chat_user_state.thread_id and t.studio_id = p.studio_id
  where p.id = chat_user_state.profile_id and p.auth_user_id = auth.uid() and p.is_active = true
));

drop policy if exists "chat state update own studio profile" on public.chat_user_state;
create policy "chat state update own studio profile"
on public.chat_user_state for update to authenticated
using (exists (
  select 1 from public.profiles p
  join public.message_threads t on t.id = chat_user_state.thread_id and t.studio_id = p.studio_id
  where p.id = chat_user_state.profile_id and p.auth_user_id = auth.uid() and p.is_active = true
))
with check (exists (
  select 1 from public.profiles p
  join public.message_threads t on t.id = chat_user_state.thread_id and t.studio_id = p.studio_id
  where p.id = chat_user_state.profile_id and p.auth_user_id = auth.uid() and p.is_active = true
));

create index if not exists chat_user_state_thread_idx on public.chat_user_state(thread_id);
