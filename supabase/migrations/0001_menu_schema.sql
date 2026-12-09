-- Menu + live-status schema for the Clay Bento redesign.
-- Order tables (orders, order_items) are owned by issue B2 — not created here.

create table if not exists categories (
  id          bigint generated always as identity primary key,
  name        text not null,
  sort_order  int not null default 0
);

create table if not exists items (
  id            bigint generated always as identity primary key,
  category_id   bigint not null references categories(id) on delete cascade,
  name          text not null,
  description   text,
  base_price    numeric(10,2) not null,
  clay_color    text not null,
  sort_order    int not null default 0
);

create index if not exists items_category_id_idx on items(category_id);

create table if not exists sizes (
  code        text primary key,
  label       text not null,
  price_delta numeric(10,2) not null default 0
);

create table if not exists extras (
  code        text primary key,
  label       text not null,
  price_delta numeric(10,2) not null default 0
);

create table if not exists live_status (
  key         text primary key,
  label       text not null,
  value       text not null,
  icon        text,
  updated_at  timestamptz not null default now()
);
