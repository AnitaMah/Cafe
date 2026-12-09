// Edge Function: get-order
// GET ?order_code=A1-024
// -> { order_code, subtotal, ready_by, items: [{ name, size_code, extras, qty, line_total }] }

import { createClient } from "jsr:@supabase/supabase-js@2";

Deno.serve(async (req) => {
  if (req.method !== "GET") {
    return new Response(JSON.stringify({ error: "method not allowed" }), {
      status: 405,
    });
  }

  const orderCode = new URL(req.url).searchParams.get("order_code");
  if (!orderCode) {
    return new Response(
      JSON.stringify({ error: "order_code query param is required" }),
      { status: 400 },
    );
  }

  const supabase = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
  );

  const { data: order, error: orderErr } = await supabase
    .from("orders")
    .select("order_code, subtotal, ready_by, id")
    .eq("order_code", orderCode)
    .single();

  if (orderErr || !order) {
    return new Response(JSON.stringify({ error: "order not found" }), {
      status: 404,
    });
  }

  const { data: lines, error: linesErr } = await supabase
    .from("order_items")
    .select("size_code, extras, qty, line_total, items(name)")
    .eq("order_id", order.id);

  if (linesErr) {
    return new Response(
      JSON.stringify({ error: "failed to load order items" }),
      { status: 500 },
    );
  }

  return new Response(
    JSON.stringify({
      order_code: order.order_code,
      subtotal: order.subtotal,
      ready_by: order.ready_by,
      items: (lines ?? []).map((l) => ({
        // deno-lint-ignore no-explicit-any
        name: (l as any).items?.name ?? null,
        size_code: l.size_code,
        extras: l.extras,
        qty: l.qty,
        line_total: l.line_total,
      })),
    }),
    { status: 200, headers: { "content-type": "application/json" } },
  );
});
