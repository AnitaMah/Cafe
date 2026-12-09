// Pure pricing/validation logic for create-order, kept network-free so it can
// be unit-tested without a live Supabase connection.

export interface OrderItemInput {
  item_id: string;
  size_code: string;
  extras: string[];
  qty: number;
}

export interface CatalogItem {
  id: string;
  base_price: number;
}

export interface CatalogSize {
  code: string;
  price_delta: number;
}

export interface CatalogExtra {
  code: string;
  price_delta: number;
}

export interface Catalog {
  items: CatalogItem[];
  sizes: CatalogSize[];
  extras: CatalogExtra[];
}

export interface PricedLine {
  item_id: string;
  size_code: string;
  extras: string[];
  qty: number;
  unit_price: number;
  line_total: number;
}

export class OrderValidationError extends Error {
  constructor(message: string) {
    super(message);
    this.name = "OrderValidationError";
  }
}

function round2(value: number): number {
  return Math.round(value * 100) / 100;
}

/** Per-line and per-order caps. Not business rules — purely to stop a
 * single request from generating an absurd bill or an oversized row
 * (unbounded `qty`/array lengths are a cheap denial-of-service/abuse
 * vector against an endpoint any holder of the public anon key can call). */
export const MAX_QTY_PER_LINE = 20;
export const MAX_EXTRAS_PER_LINE = 10;
export const MAX_LINES_PER_ORDER = 50;

/** Validates one input line against the catalog and prices it. Throws
 * OrderValidationError (→ HTTP 400) on any unknown id/code or bad qty. */
export function priceLine(input: OrderItemInput, catalog: Catalog): PricedLine {
  if (!Number.isInteger(input.qty) || input.qty < 1 || input.qty > MAX_QTY_PER_LINE) {
    throw new OrderValidationError(
      `qty must be an integer between 1 and ${MAX_QTY_PER_LINE}, got ${input.qty}`,
    );
  }

  const item = catalog.items.find((i) => i.id === input.item_id);
  if (!item) {
    throw new OrderValidationError(`unknown item_id: ${input.item_id}`);
  }

  const size = catalog.sizes.find((s) => s.code === input.size_code);
  if (!size) {
    throw new OrderValidationError(`unknown size_code: ${input.size_code}`);
  }

  const extras = input.extras ?? [];
  if (extras.length > MAX_EXTRAS_PER_LINE) {
    throw new OrderValidationError(
      `at most ${MAX_EXTRAS_PER_LINE} extras per line, got ${extras.length}`,
    );
  }
  let extrasDelta = 0;
  for (const code of extras) {
    const extra = catalog.extras.find((e) => e.code === code);
    if (!extra) {
      throw new OrderValidationError(`unknown extras code: ${code}`);
    }
    extrasDelta += extra.price_delta;
  }

  const unitPrice = round2(item.base_price + size.price_delta + extrasDelta);
  const lineTotal = round2(unitPrice * input.qty);

  return {
    item_id: input.item_id,
    size_code: input.size_code,
    extras,
    qty: input.qty,
    unit_price: unitPrice,
    line_total: lineTotal,
  };
}

export function priceOrder(
  inputs: OrderItemInput[],
  catalog: Catalog,
): { lines: PricedLine[]; subtotal: number } {
  if (!Array.isArray(inputs) || inputs.length === 0) {
    throw new OrderValidationError("items must be a non-empty array");
  }
  if (inputs.length > MAX_LINES_PER_ORDER) {
    throw new OrderValidationError(
      `at most ${MAX_LINES_PER_ORDER} lines per order, got ${inputs.length}`,
    );
  }
  const lines = inputs.map((input) => priceLine(input, catalog));
  const subtotal = round2(lines.reduce((sum, l) => sum + l.line_total, 0));
  return { lines, subtotal };
}

/** Order code like "A1-0472": one letter, one digit, dash, four digits.
 * `get-order` has no auth beyond knowing this code, so it needs enough
 * entropy (26 * 10 * 10,000 ≈ 2.6M combinations) that guessing one isn't
 * practical — short alphanumeric codes stay easy to read back to a
 * customer at the counter without being a realistic enumeration target. */
export function generateOrderCode(): string {
  const letter = String.fromCharCode(65 + Math.floor(Math.random() * 26));
  const digit = Math.floor(Math.random() * 10);
  const tail = Math.floor(Math.random() * 10000).toString().padStart(4, "0");
  return `${letter}${digit}-${tail}`;
}

export function readyByFromNow(minutesFromNow = 12): Date {
  return new Date(Date.now() + minutesFromNow * 60_000);
}
