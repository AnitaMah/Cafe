// Edge Function: create-order
// POST { items: [{ item_id, size_code, extras: string[], qty }] }
// -> { order_code, subtotal, ready_by }
//
// Uses the service-role key (function-local env, never shipped to the
// client) so it can read the catalog and write orders/order_items despite
// their RLS lockdown.

import { createClient } from "jsr:@supabase/supabase-js@2";
import {
  Catalog,
  generateOrderCode,
  OrderValidationError,
  priceOrder,
  readyByFromNow,
} from "../_shared/calc.ts";

Deno.serve(async (req) => {
  if (req.method !== "POST") {
    return new Response(JSON.stringify({ error: "method not allowed" }), {
      status: 405,
    });
  }

  let body: { items?: unknown };
  try {
    body = await req.json();
  } catch {
    return new Response(JSON.stringify({ error: "invalid JSON body" }), {
      status: 400,
    });
  }

  const supabase = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
  );

  const [{ data: items, error: itemsErr }, { data: sizes, error: sizesErr }, {
    data: extras,
    error: extrasErr,
  }] = await Promise.all([
    supabase.from("items").select("id, base_price"),
    supabase.from("sizes").select("code, price_delta"),
    supabase.from("extras").select("code, price_delta"),
  ]);

  if (itemsErr || sizesErr || extrasErr) {
    return new Response(
      JSON.stringify({ error: "failed to load catalog" }),
      { status: 500 },
    );
  }

  const catalog: Catalog = {
    items: items ?? [],
    sizes: sizes ?? [],
    extras: extras ?? [],
  };

  let priced;
  try {
    priced = priceOrder(
      (body.items ?? []) as Parameters<typeof priceOrder>[0],
      catalog,
    );
  } catch (err) {
    if (err instanceof OrderValidationError) {
      return new Response(JSON.stringify({ error: err.message }), {
        status: 400,
      });
    }
    throw err;
  }

  const readyBy = readyByFromNow(12);

  // order_code collisions should be rare (see generateOrderCode's entropy
  // note) but aren't impossible — retry a few times on the unique
  // constraint (Postgres 23505) instead of failing the whole order.
  let order: { id: string } | null = null;
  let orderCode = "";
  for (let attempt = 0; attempt < 5 && !order; attempt++) {
    orderCode = generateOrderCode();
    const { data, error } = await supabase
      .from("orders")
      .insert({
        order_code: orderCode,
        status: "placed",
        subtotal: priced.subtotal,
        ready_by: readyBy.toISOString(),
      })
      .select("id")
      .single();

    if (!error) {
      order = data;
    } else if (error.code !== "23505") {
      return new Response(
        JSON.stringify({ error: "failed to create order" }),
        { status: 500 },
      );
    }
  }

  if (!order) {
    return new Response(
      JSON.stringify({ error: "failed to allocate an order code, try again" }),
      { status: 500 },
    );
  }

  const { error: lineErr } = await supabase.from("order_items").insert(
    priced.lines.map((line) => ({
      order_id: order.id,
      item_id: line.item_id,
      size_code: line.size_code,
      extras: line.extras,
      qty: line.qty,
      unit_price: line.unit_price,
      line_total: line.line_total,
    })),
  );

  if (lineErr) {
    // Best-effort rollback: the order row has no items, remove it rather
    // than leave an empty order behind.
    await supabase.from("orders").delete().eq("id", order.id);
    return new Response(
      JSON.stringify({ error: "failed to create order items" }),
      { status: 500 },
    );
  }

  return new Response(
    JSON.stringify({
      order_code: orderCode,
      subtotal: priced.subtotal,
      ready_by: readyBy.toISOString(),
    }),
    { status: 200, headers: { "content-type": "application/json" } },
  );
});
