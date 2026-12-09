/// Minimal shape the item-detail sheet needs from a menu item.
///
/// Decoupled from `MenuItem` in `data/menu_data.dart` on purpose: that
/// model is being replaced (see issue #3 / #1) with one backed by
/// Supabase (`id`, numeric `base_price`, `clay_color`). This is the
/// integration contract the eventual model should satisfy — construct
/// one of these from it wherever the sheet is opened.
library;

class MenuItemRef {
  final String id;
  final String name;
  final String? description;
  final double basePrice;

  const MenuItemRef({
    required this.id,
    required this.name,
    this.description,
    required this.basePrice,
  });
}
