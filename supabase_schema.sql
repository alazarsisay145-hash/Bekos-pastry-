-- Beko's Pastry Supabase Production Schema & RLS
create table if not exists public.user_roles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null check (role in ('owner','manager','staff'))
);

create or replace function public.current_role()
returns text language sql stable security definer set search_path = public as $$
  select role from public.user_roles where user_id = auth.uid() limit 1;
$$;

create or replace function public.is_owner()
returns boolean language sql stable security definer set search_path = public as $$
  select coalesce(public.current_role() = 'owner', false);
$$;

create or replace function public.is_staff_or_owner()
returns boolean language sql stable security definer set search_path = public as $$
  select coalesce(public.current_role() in ('owner','manager','staff'), false);
$$;

alter table public.items add column if not exists category_name text;
alter table public.items add column if not exists image_url text;

create or replace view public.public_menu as
select id, name, category_name, description, selling_price, image_url, is_active
from public.items
where is_active = true and coalesce(selling_price, 0) > 0;

grant select on public.public_menu to anon, authenticated;

alter table public.user_roles enable row level security;
alter table public.items enable row level security;
alter table public.sales enable row level security;
alter table public.purchases enable row level security;
alter table public.stock_movements enable row level security;
alter table public.cake_orders enable row level security;

drop policy if exists "roles_self_read" on public.user_roles;
create policy "roles_self_read" on public.user_roles
  for select to authenticated using (user_id = auth.uid());
grant select on public.user_roles to authenticated;

drop policy if exists "items_staff_read" on public.items;
create policy "items_staff_read" on public.items
  for select to authenticated using (public.is_staff_or_owner());

drop policy if exists "items_owner_write" on public.items;
create policy "items_owner_write" on public.items
  for all to authenticated using (public.is_owner()) with check (public.is_owner());

drop policy if exists "sales_staff_rw" on public.sales;
create policy "sales_staff_rw" on public.sales
  for all to authenticated using (public.is_staff_or_owner()) with check (public.is_staff_or_owner());

drop policy if exists "purchases_owner_rw" on public.purchases;
create policy "purchases_owner_rw" on public.purchases
  for all to authenticated using (public.is_owner()) with check (public.is_owner());

drop policy if exists "movements_staff_rw" on public.stock_movements;
create policy "movements_staff_rw" on public.stock_movements
  for all to authenticated using (public.is_staff_or_owner()) with check (public.is_staff_or_owner());

drop policy if exists "orders_public_insert" on public.cake_orders;
create policy "orders_public_insert" on public.cake_orders
  for insert to anon, authenticated with check (status = 'pending');

drop policy if exists "orders_staff_read_update" on public.cake_orders;
create policy "orders_staff_read_update" on public.cake_orders
  for select to authenticated using (public.is_staff_or_owner());

drop policy if exists "orders_staff_update" on public.cake_orders;
create policy "orders_staff_update" on public.cake_orders
  for update to authenticated using (public.is_staff_or_owner()) with check (public.is_staff_or_owner());
