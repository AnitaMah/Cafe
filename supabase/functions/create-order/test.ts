// Network-free unit tests for the pricing logic. Run with:
//   deno test supabase/functions/create-order/test.ts

import { assertEquals, assertThrows } from "jsr:@std/assert@1";
import {
  Catalog,
  OrderValidationError,
  priceOrder,
} from "../_shared/calc.ts";

const catalog: Catalog = {
  items: [
    { id: "espresso-orange", base_price: 5.50 },
    { id: "granola-bowl", base_price: 9.50 },
  ],
  sizes: [
    { code: "S", price_delta: 0 },
    { code: "M", price_delta: 0.5 },
    { code: "L", price_delta: 1.0 },
  ],
  extras: [
    { code: "oat", price_delta: 0.5 },
    { code: "shot", price_delta: 0.8 },
    { code: "syrup", price_delta: 0.5 },
  ],
};

Deno.test("prices item + size + two extras correctly", () => {
  const { lines, subtotal } = priceOrder(
    [{ item_id: "espresso-orange", size_code: "M", extras: ["oat", "shot"], qty: 1 }],
    catalog,
  );
  // 5.50 + 0.5 (M) + 0.5 (oat) + 0.8 (shot) = 7.30
  assertEquals(lines[0].unit_price, 7.30);
  assertEquals(lines[0].line_total, 7.30);
  assertEquals(subtotal, 7.30);
});

Deno.test("matches the design-spread cart: 2x Espresso Orange M+oat, 1x Granola Bowl S = 22.50", () => {
  const { subtotal } = priceOrder(
    [
      { item_id: "espresso-orange", size_code: "M", extras: ["oat"], qty: 2 },
      { item_id: "granola-bowl", size_code: "S", extras: [], qty: 1 },
    ],
    catalog,
  );
  // (5.50 + 0.5 + 0.5) * 2 = 13.00, + 9.50 = 22.50
  assertEquals(subtotal, 22.50);
});

Deno.test("rejects unknown size_code with OrderValidationError, not a raw throw", () => {
  assertThrows(
    () =>
      priceOrder(
        [{ item_id: "espresso-orange", size_code: "XL", extras: [], qty: 1 }],
        catalog,
      ),
    OrderValidationError,
    "unknown size_code: XL",
  );
});

Deno.test("rejects unknown item_id", () => {
  assertThrows(
    () =>
      priceOrder(
        [{ item_id: "does-not-exist", size_code: "S", extras: [], qty: 1 }],
        catalog,
      ),
    OrderValidationError,
    "unknown item_id",
  );
});

Deno.test("rejects unknown extras code", () => {
  assertThrows(
    () =>
      priceOrder(
        [{ item_id: "espresso-orange", size_code: "S", extras: ["whipped-cream"], qty: 1 }],
        catalog,
      ),
    OrderValidationError,
    "unknown extras code",
  );
});

Deno.test("rejects qty < 1", () => {
  assertThrows(
    () =>
      priceOrder(
        [{ item_id: "espresso-orange", size_code: "S", extras: [], qty: 0 }],
        catalog,
      ),
    OrderValidationError,
    "qty must be an integer between 1 and",
  );
});

Deno.test("rejects qty above the per-line cap", () => {
  assertThrows(
    () =>
      priceOrder(
        [{ item_id: "espresso-orange", size_code: "S", extras: [], qty: 21 }],
        catalog,
      ),
    OrderValidationError,
    "qty must be an integer between 1 and",
  );
});

Deno.test("rejects more lines than the per-order cap", () => {
  const tooManyLines = Array.from({ length: 51 }, () => ({
    item_id: "espresso-orange",
    size_code: "S",
    extras: [] as string[],
    qty: 1,
  }));
  assertThrows(
    () => priceOrder(tooManyLines, catalog),
    OrderValidationError,
    "at most",
  );
});

Deno.test("rejects more extras than the per-line cap", () => {
  const tooManyExtras = Array.from({ length: 11 }, () => "oat");
  assertThrows(
    () =>
      priceOrder(
        [{ item_id: "espresso-orange", size_code: "S", extras: tooManyExtras, qty: 1 }],
        catalog,
      ),
    OrderValidationError,
    "at most",
  );
});

Deno.test("rejects empty items array", () => {
  assertThrows(
    () => priceOrder([], catalog),
    OrderValidationError,
    "non-empty array",
  );
});
