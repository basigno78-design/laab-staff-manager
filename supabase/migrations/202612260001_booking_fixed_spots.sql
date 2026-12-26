create table if not exists public.booking_fixed_spots (
  id uuid primary key default gen_random_uuid(),
  studio_id uuid not null references public.studios(id) on delete cascade,
  booking_center_id uuid not null references public.booking_centers(id) on delete cascade,
  month_key date not null,
  weekday text not null check (weekday in ('Lunedì','Martedì','Mercoledì','Giovedì','Venerdì','Sabato')),
  time_slot text not null,
  client_name text not null,
  notes text not null default '',
  sort_order integer not null default 0,
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint booking_fixed_spots_month_start check (extract(day from month_key) = 1)
);

create index if not exists booking_fixed_spots_month_center_idx
  on public.booking_fixed_spots (studio_id, booking_center_id, month_key, sort_order);

alter table public.booking_fixed_spots enable row level security;

drop policy if exists "booking fixed spots studio read" on public.booking_fixed_spots;
create policy "booking fixed spots studio read"
  on public.booking_fixed_spots for select to authenticated
  using (exists (
    select 1 from public.profiles p
    where p.auth_user_id = auth.uid()
      and p.studio_id = booking_fixed_spots.studio_id
      and p.is_active = true
  ));

drop policy if exists "booking fixed spots admin insert" on public.booking_fixed_spots;
create policy "booking fixed spots admin insert"
  on public.booking_fixed_spots for insert to authenticated
  with check (exists (
    select 1 from public.profiles p
    where p.auth_user_id = auth.uid()
      and p.studio_id = booking_fixed_spots.studio_id
      and p.role = 'admin'
      and p.is_active = true
  ));

drop policy if exists "booking fixed spots admin update" on public.booking_fixed_spots;
create policy "booking fixed spots admin update"
  on public.booking_fixed_spots for update to authenticated
  using (exists (
    select 1 from public.profiles p
    where p.auth_user_id = auth.uid()
      and p.studio_id = booking_fixed_spots.studio_id
      and p.role = 'admin'
      and p.is_active = true
  ))
  with check (exists (
    select 1 from public.profiles p
    where p.auth_user_id = auth.uid()
      and p.studio_id = booking_fixed_spots.studio_id
      and p.role = 'admin'
      and p.is_active = true
  ));

drop policy if exists "booking fixed spots admin delete" on public.booking_fixed_spots;
create policy "booking fixed spots admin delete"
  on public.booking_fixed_spots for delete to authenticated
  using (exists (
    select 1 from public.profiles p
    where p.auth_user_id = auth.uid()
      and p.studio_id = booking_fixed_spots.studio_id
      and p.role = 'admin'
      and p.is_active = true
  ));
