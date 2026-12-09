-- Enable Realtime change notifications for the "live" status strip
-- (queue level, roast on bar, tables free) shown on the Home screen.

alter publication supabase_realtime add table live_status;
