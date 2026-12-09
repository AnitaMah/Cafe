-- B2: orders + order_items schema.
-- Depends on categories/items/sizes/extras created by B1's migration (not duplicated here).

create table if not exists orders (
  id uuid primary key default gen_random_uuid(),
  order_code text not null unique,
  status text not null default 'placed',
  subtotal numeric(10, 2) not null,
  created_at timestamptz not null default now(),
  ready_by timestamptz not null
);

create table if not exists order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references orders(id) on delete cascade,
  item_id uuid not null references items(id),
  size_code text not null references sizes(code),
  extras text[] not null default '{}',
  qty int not null check (qty >= 1),
  unit_price numeric(10, 2) not null,
  line_total numeric(10, 2) not null
);

create index if not exists order_items_order_id_idx on order_items(order_id);
