# Beko's Pastry — 3-Role PWA Bundle

Files included:
- `index.html`: Portal landing page linking to Customer Menu, Staff Portal, and Owner Console.
- `menu.html`: Public customer menu (`public_menu`) + offline-queued custom cake order requests (`cake_orders`).
- `staff.html`: Staff workspace (POS, cake order status updates, kitchen usage/waste).
- `owner.html`: Owner console (KPIs, catalog & category management, `menu-images` photo uploads, buying, CSV/JSON exports).
- `supabase_schema.sql`: Role helpers, `public_menu` view, and RLS policies.

## Deploy on GitHub Pages
1. Extract the ZIP into the root of `Bekos-pastry-` on `main`.
2. Run `supabase_schema.sql` in the Supabase SQL Editor.
3. Assign `owner` and `staff` rows in `public.user_roles`.
4. Confirm GitHub Pages is serving `main` from `/ (root)`.
