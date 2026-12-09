# Backend (Supabase)

Backend for the Clay Bento redesign. Catalog tables (`categories`, `items`, `sizes`, `extras`, `live_status`) and their setup are documented by the B1 PR. This section covers orders.

## Orders: create-order / get-order

`orders` / `order_items` have RLS enabled with **no policies for `anon`/`authenticated`** — all access goes through these two Edge Functions, which use the service-role key.

### `POST /functions/v1/create-order`

Request:

```json
{
  "items": [
    { "item_id": "<uuid of Espresso Orange>", "size_code": "M", "extras": ["oat"], "qty": 2 },
    { "item_id": "<uuid of Granola Bowl>", "size_code": "S", "extras": [], "qty": 1 }
  ]
}
```

Response (200):

```json
{
  "order_code": "A1-024",
  "subtotal": 22.50,
  "ready_by": "2026-12-09T12:42:00.000Z"
}
```

Pricing: `unit_price = items.base_price + sizes.price_delta + Σ extras.price_delta`, `line_total = unit_price * qty`, `subtotal = Σ line_total`. Any unknown `item_id`/`size_code`/extras code, or `qty < 1`, returns `400` with `{ "error": "..." }` — never a raw 500.

### `GET /functions/v1/get-order?order_code=A1-024`

Response (200):

```json
{
  "order_code": "A1-024",
  "subtotal": 22.50,
  "ready_by": "2026-12-09T12:42:00.000Z",
  "items": [
    { "name": "Espresso Orange", "size_code": "M", "extras": ["oat"], "qty": 2, "line_total": 13.00 },
    { "name": "Granola Bowl", "size_code": "S", "extras": [], "qty": 1, "line_total": 9.50 }
  ]
}
```

`404` with `{ "error": "order not found" }` if the code doesn't exist.

## Pricing logic & tests

The pricing/validation logic lives in `supabase/functions/_shared/calc.ts`, kept pure (no network) so it's unit-testable:

```bash
deno test supabase/functions/create-order/test.ts
```

## Deploying (manual — requires Supabase project owner)

```bash
supabase link --project-ref <project-ref>
supabase db push                        # applies migrations/0003 and 0004
supabase functions deploy create-order
supabase functions deploy get-order
```

Both functions need `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY` set in the project's Edge Function secrets (Supabase sets these automatically for linked projects).
