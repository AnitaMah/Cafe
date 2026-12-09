-- Seed data for the Clay Bento redesign.
-- Menu content mirrors naomis_app/lib/data/menu_data.dart (now app/lib/data/menu_data.dart)
-- and website/menu.html — keep all three in sync when the menu changes.

insert into categories (name, sort_order) values
  ('Brunch', 0),
  ('Coffee', 1),
  ('Bites',  2),
  ('Drinks', 3),
  ('Sweets', 4);

-- clay_color cycles yellow, mint, berry, lilac, coral across categories,
-- in menu order, per the design handoff.
insert into items (category_id, name, description, base_price, clay_color, sort_order)
select c.id, v.name, v.description, v.base_price, v.clay_color, v.sort_order
from (values
  ('Brunch', 'House Brunch Plate', 'eggs, avocado, sourdough, seasonal sides', 14.50, 'yellow', 0),
  ('Brunch', 'Crispy Fried Egg, Herb Yogurt & Sourdough', null, 11.00, 'yellow', 1),
  ('Brunch', 'Granola Bowl', 'banana, passionfruit, coconut', 9.50, 'yellow', 2),

  ('Coffee', 'Espresso', null, 3.00, 'mint', 0),
  ('Coffee', 'Flat White', null, 4.20, 'mint', 1),
  ('Coffee', 'Espresso Orange', 'iced, signature', 5.50, 'mint', 2),

  ('Bites', 'Falafel & Hummus Plate', null, 10.00, 'berry', 0),
  ('Bites', 'Sourdough Toast', 'whipped feta, honey', 8.50, 'berry', 1),

  ('Drinks', 'Iced Matcha Latte', null, 5.00, 'lilac', 0),
  ('Drinks', 'Fresh Orange & Ginger Juice', null, 5.50, 'lilac', 1),

  ('Sweets', 'Daily Bakery Pastry', null, 4.00, 'coral', 0)
) as v(category_name, name, description, base_price, clay_color, sort_order)
join categories c on c.name = v.category_name;

insert into sizes (code, label, price_delta) values
  ('S', 'Small',  0.00),
  ('M', 'Medium', 0.50),
  ('L', 'Large',  1.00);

insert into extras (code, label, price_delta) values
  ('oat',   'Oat milk',    0.50),
  ('shot',  'Extra shot',  0.80),
  ('syrup', 'Syrup',       0.50);

insert into live_status (key, label, value, icon) values
  ('queue_level',  'Queue',          'Moderate queue',      'clock'),
  ('roast_on_bar', 'On the bar',     'Light roast on bar',  'coffee'),
  ('tables_free',  'Seating',        '3 tables free',       'seat');
