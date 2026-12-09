-- Public read access to menu/live-status tables for the anon client.
-- RLS defaults to deny, so no INSERT/UPDATE/DELETE policy for `anon` is
-- intentionally absent — writes happen only via the Dashboard, migrations,
-- or (for live_status) a staff-only update path added later.

alter table categories  enable row level security;
alter table items       enable row level security;
alter table sizes       enable row level security;
alter table extras      enable row level security;
alter table live_status enable row level security;

create policy "categories are publicly readable"
  on categories for select
  to anon
  using (true);

create policy "items are publicly readable"
  on items for select
  to anon
  using (true);

create policy "sizes are publicly readable"
  on sizes for select
  to anon
  using (true);

create policy "extras are publicly readable"
  on extras for select
  to anon
  using (true);

create policy "live_status is publicly readable"
  on live_status for select
  to anon
  using (true);
