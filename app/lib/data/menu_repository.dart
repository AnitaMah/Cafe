import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'menu_data.dart' as static_menu;

/// A single orderable item within a [MenuCategory].
class MenuItem {
  final String id;
  final String name;
  final String? description;
  final double basePrice;
  final String clayColor;

  const MenuItem({
    required this.id,
    required this.name,
    this.description,
    required this.basePrice,
    required this.clayColor,
  });

  /// Pre-formatted price for display, e.g. `"€14.50"`.
  String get price => '€${basePrice.toStringAsFixed(2)}';

  factory MenuItem.fromJson(Map<String, dynamic> json) => MenuItem(
        id: json['id'].toString(),
        name: json['name'] as String,
        description: json['description'] as String?,
        basePrice: (json['base_price'] as num).toDouble(),
        clayColor: json['clay_color'] as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'base_price': basePrice,
        'clay_color': clayColor,
      };
}

/// A named group of [MenuItem]s, e.g. "Brunch" or "Coffee".
class MenuCategory {
  final String id;
  final String name;
  final List<MenuItem> items;

  const MenuCategory({
    required this.id,
    required this.name,
    required this.items,
  });

  factory MenuCategory.fromJson(Map<String, dynamic> json) => MenuCategory(
        id: json['id'].toString(),
        name: json['name'] as String,
        items: (json['items'] as List<dynamic>)
            .map((e) => MenuItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'items': items.map((i) => i.toJson()).toList(),
      };
}

/// The "right now" strip shown on Home — queue length, what's on the
/// bar, how many tables are free. Backed by the `live_status` table.
class LiveStatus {
  final String queueLevel;
  final String roastOnBar;
  final String tablesFree;

  const LiveStatus({
    required this.queueLevel,
    required this.roastOnBar,
    required this.tablesFree,
  });

  factory LiveStatus.fromRows(List<Map<String, dynamic>> rows) {
    String valueFor(String key, String fallback) {
      final row = rows.where((r) => r['key'] == key);
      if (row.isEmpty) return fallback;
      return (row.first['value'] as String?) ?? fallback;
    }

    return LiveStatus(
      queueLevel: valueFor('queue_level', 'Unknown'),
      roastOnBar: valueFor('roast_on_bar', 'Unknown'),
      tablesFree: valueFor('tables_free', 'Unknown'),
    );
  }
}

/// Where the Home and Menu screens get their data.
///
/// [MockMenuRepository] stands in until a real backend is wired up;
/// [SupabaseMenuRepository] (optionally wrapped in [CachedMenuRepository])
/// is the real implementation per the backend contract. Screens depend on
/// this interface, never on where the data actually comes from.
abstract class MenuRepository {
  Future<List<MenuCategory>> fetchMenu();
  Stream<LiveStatus> watchLiveStatus();
}

/// Serves the static sample menu from `menu_data.dart` — converted into
/// this repository's shape — plus a fixed [LiveStatus] sample. Used by
/// screens' default constructors until a real repository is injected.
class MockMenuRepository implements MenuRepository {
  static const _clayCycle = ['yellow', 'mint', 'berry', 'lilac', 'coral'];

  @override
  Future<List<MenuCategory>> fetchMenu() async {
    return [
      for (var i = 0; i < static_menu.menuData.length; i++)
        MenuCategory(
          id: i.toString(),
          name: static_menu.menuData[i].name,
          items: [
            for (var j = 0; j < static_menu.menuData[i].items.length; j++)
              MenuItem(
                id: '$i-$j',
                name: static_menu.menuData[i].items[j].name,
                description: static_menu.menuData[i].items[j].description,
                basePrice: double.parse(
                  static_menu.menuData[i].items[j].price.replaceAll('€', ''),
                ),
                clayColor: _clayCycle[i % _clayCycle.length],
              ),
          ],
        ),
    ];
  }

  @override
  Stream<LiveStatus> watchLiveStatus() => Stream.value(const LiveStatus(
        queueLevel: 'Moderate queue',
        roastOnBar: 'Light roast on bar',
        tablesFree: '3 tables free',
      ));
}

/// Reads categories/items (joined) and live status from Supabase, and
/// streams `live_status` changes over Realtime.
class SupabaseMenuRepository implements MenuRepository {
  final SupabaseClient _client;

  SupabaseMenuRepository(this._client);

  @override
  Future<List<MenuCategory>> fetchMenu() async {
    final rows = await _client
        .from('categories')
        .select('id, name, sort_order, items(id, name, description, base_price, clay_color, sort_order)')
        .order('sort_order');

    return (rows as List<dynamic>).map((row) {
      final map = row as Map<String, dynamic>;
      final items = (map['items'] as List<dynamic>? ?? [])
          .cast<Map<String, dynamic>>()
          .map(MenuItem.fromJson)
          .toList();
      return MenuCategory(
        id: map['id'].toString(),
        name: map['name'] as String,
        items: items,
      );
    }).toList();
  }

  @override
  Stream<LiveStatus> watchLiveStatus() {
    return _client
        .from('live_status')
        .stream(primaryKey: ['key'])
        .map((rows) => LiveStatus.fromRows(rows));
  }
}

/// Decorates another [MenuRepository] with a `shared_preferences`-backed
/// cache: a successful [fetchMenu] call is saved, and a failed one falls
/// back to the last saved menu instead of throwing — as long as there is
/// a cache to fall back to.
class CachedMenuRepository implements MenuRepository {
  static const _cacheKey = 'menu_cache';

  final MenuRepository _inner;
  final SharedPreferences _prefs;

  CachedMenuRepository(this._inner, this._prefs);

  @override
  Future<List<MenuCategory>> fetchMenu() async {
    try {
      final categories = await _inner.fetchMenu();
      final encoded = jsonEncode(categories.map((c) => c.toJson()).toList());
      await _prefs.setString(_cacheKey, encoded);
      return categories;
    } catch (error) {
      final cached = _prefs.getString(_cacheKey);
      if (cached == null) rethrow;
      final decoded = jsonDecode(cached) as List<dynamic>;
      return decoded
          .cast<Map<String, dynamic>>()
          .map(MenuCategory.fromJson)
          .toList();
    }
  }

  @override
  Stream<LiveStatus> watchLiveStatus() => _inner.watchLiveStatus();
}
