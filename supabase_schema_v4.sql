-- Ensure items columns & owner write access for Beko's Pastry v4
alter table public.items add column if not exists description text;
alter table public.items add column if not exists category_name text;
alter table public.items add column if not exists type text default 'finished_good';
alter table public.items add column if not exists unit text default 'piece';
alter table public.items add column if not exists buying_cost numeric default 0;
alter table public.items add column if not exists selling_price numeric default 0;
alter table public.items add column if not exists reorder_point numeric default 0;
alter table public.items add column if not exists image_url text;
alter table public.items add column if not exists is_active boolean default true;

create or replace view public.public_menu as
select id, name, category_name, description, selling_price, image_url, is_active
from public.items
where is_active = true and coalesce(selling_price, 0) > 0;

grant select on public.public_menu to anon, authenticated;
notify pgrst, 'reload schema';
