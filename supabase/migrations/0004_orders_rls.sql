-- B2: lock orders/order_items down completely for anon/authenticated roles.
-- No direct client access; all reads/writes go through the service-role-backed
-- create-order / get-order edge functions.

alter table orders enable row level security;
alter table order_items enable row level security;

-- Intentionally no policies for anon/authenticated: RLS enabled with zero
-- policies means every role except service_role is denied by default.
