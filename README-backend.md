# Backend (Supabase)

Backing store for the Clay Bento redesign. Postgres + Supabase's
auto-generated REST API (PostgREST) + Realtime. No hand-written CRUD
endpoints for menu/status data — only the schema below and the
`create-order` / `get-order` Edge Functions for orders.

## Local setup

```bash
npm install -g supabase
supabase init          # if supabase/config.toml doesn't exist yet
supabase start          # local Postgres + API + Studio
supabase db push        # applies everything in supabase/migrations/
psql "$(supabase status -o json | jq -r '.DB_URL')" -f supabase/seed.sql
```

Against a real hosted project instead of local:

```bash
supabase link --project-ref <your-project-ref>
supabase db push                        # applies migrations 0001–0004
supabase functions deploy create-order
supabase functions deploy get-order
```

`supabase/realtime.sql` is not a migration (editing `supabase_realtime`
inside a migration file is finicky on hosted projects) — run it once by
hand via the SQL editor in Supabase Studio after the migrations are in.

Both Edge Functions need `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY`
set in the project's Edge Function secrets (Supabase sets these
automatically for linked projects).

Env vars client code needs (see `.env.example`):

```
SUPABASE_URL=https://<project-ref>.supabase.co
SUPABASE_ANON_KEY=<anon key from Project Settings → API>
```

## Schema

### `categories`
| column | type | meaning |
|---|---|---|
| `id` | bigint | primary key |
| `name` | text | e.g. `"Brunch"` |
| `sort_order` | int | display order, ascending |

### `items`
| column | type | meaning |
|---|---|---|
| `id` | bigint | primary key |
| `category_id` | bigint | FK → `categories.id` |
| `name` | text | e.g. `"House Brunch Plate"` |
| `description` | text, nullable | ingredient line; `null` for self-explanatory items |
| `base_price` | numeric(10,2) | price before size/extras deltas, in EUR |
| `clay_color` | text | one of `yellow` / `mint` / `berry` / `lilac` / `coral` — which gumdrop tile color to render |
| `sort_order` | int | display order within its category |

### `sizes`
| column | type | meaning |
|---|---|---|
| `code` | text | primary key: `S` / `M` / `L` |
| `label` | text | `"Small"` / `"Medium"` / `"Large"` |
| `price_delta` | numeric(10,2) | added to `base_price` |

### `extras`
| column | type | meaning |
|---|---|---|
| `code` | text | primary key: `oat` / `shot` / `syrup` |
| `label` | text | `"Oat milk"` / `"Extra shot"` / `"Syrup"` |
| `price_delta` | numeric(10,2) | added per selected extra |

### `live_status`
| column | type | meaning |
|---|---|---|
| `key` | text | primary key: `queue_level` / `roast_on_bar` / `tables_free` |
| `label` | text | short category label, e.g. `"Queue"` |
| `value` | text | the actual displayed text, e.g. `"Moderate queue"` |
| `icon` | text, nullable | icon hint for the client |
| `updated_at` | timestamptz | set by whoever edits the row |

Realtime is enabled on `live_status` (see `supabase/realtime.sql`) — the
Home screen's status strip should subscribe to it instead of polling.

### `orders` / `order_items`

`orders` / `order_items` have RLS enabled with **no policies for
`anon`/`authenticated`** — all access goes through the two Edge
Functions below, which use the service-role key.

## Access (RLS)

`categories`, `items`, `sizes`, `extras`, `live_status`: public `SELECT`
for the `anon` role. No `INSERT`/`UPDATE`/`DELETE` policy exists for
`anon`, so those are denied by RLS's default-deny — writes happen via
the Supabase Studio SQL editor, a migration, or a future staff-only path
for `live_status`.

`orders` / `order_items`: no policy at all for `anon` — reachable only
through the Edge Functions.

## Reading the menu

```
GET {SUPABASE_URL}/rest/v1/items?select=*,categories(name)&order=sort_order
apikey: {SUPABASE_ANON_KEY}
```

```json
[
  {
    "id": 1,
    "category_id": 1,
    "name": "House Brunch Plate",
    "description": "eggs, avocado, sourdough, seasonal sides",
    "base_price": "14.50",
    "clay_color": "yellow",
    "sort_order": 0,
    "categories": { "name": "Brunch" }
  },
  {
    "id": 2,
    "category_id": 1,
    "name": "Crispy Fried Egg, Herb Yogurt & Sourdough",
    "description": null,
    "base_price": "11.00",
    "clay_color": "yellow",
    "sort_order": 1,
    "categories": { "name": "Brunch" }
  }
]
```

`GET {SUPABASE_URL}/rest/v1/live_status?select=*` returns the 3
`live_status` rows the same way — plain array, same auth header.

## Orders: create-order / get-order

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
