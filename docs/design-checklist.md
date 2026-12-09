# Design checklist — Clay Bento

Reference: [all 5 screens, laid out](https://claude.ai/code/artifact/049e89e8-1da6-46bb-9b13-ae941befb564)

Design tokens (from `cafe-clay-skeleton.html`):
- `--app-bg` cocoa `#2B2017`, `--app-accent` coral `#FF7A5C`, `--app-live` mint `#8FD9B6`
- Category cycle: `clay-yellow #F4C24D` → `clay-mint #8FD9B6` → `clay-berry #F0638F` → `clay-lilac #B9A6FF` → `clay-coral #FF7A5C`
- Display font: Fredoka · Body font: Work Sans

## Frame 1 — Home

- [ ] Background uses cocoa bg token, not a leftover brand color
- [ ] Live-status strip shows 3 chips (queue / bar / tables)
- [ ] Featured item card uses coral accent for its "Add" button
- [ ] Greeting/heading uses Fredoka; body copy uses Work Sans
- [ ] Readable in both light and dark OS theme

## Frame 2 — Menu

- [ ] Category chips filter the grid; active chip uses coral accent
- [ ] Items render as a bento grid (not a plain list)
- [ ] Each category's tiles cycle through yellow → mint → berry → lilac → coral
- [ ] Tile corners are irregularly rounded (not a uniform `border-radius`)
- [ ] Price uses the mono/ticket numeral style, tabular alignment

## Frame 3 — Item detail (bottom sheet)

- [ ] Sheet rises from the bottom over a dimmed/blurred menu list
- [ ] Size control is a segmented S/M/L, not a dropdown
- [ ] Extras are multi-select chips, not checkboxes
- [ ] Price recalculates live as size/extras change
- [ ] "Add" CTA uses coral accent

## Frame 4 — Cart

- [ ] Each line shows qty × name, size, extras, and line price
- [ ] Subtotal is tabular-aligned and clearly separated from line items
- [ ] Checkout button disabled when cart is empty

## Frame 5 — Order placed

- [ ] Confirmation uses a checkmark/blob motif, not a plain text banner
- [ ] Shows `order_code`, subtotal, and `ready_by`
- [ ] "Back to menu" returns to the Home/Menu flow, not a dead end

## Cross-cutting

- [ ] No hardcoded café name or old brand colors remain anywhere in the app
- [ ] Dark/light OS theme both legible (contrast check on cocoa bg + coral/mint accents)
