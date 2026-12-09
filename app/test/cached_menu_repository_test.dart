import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cafe_app/data/menu_repository.dart';

/// A fake [MenuRepository] whose [fetchMenu] succeeds on the first call
/// and throws a network-style error on every call after that — enough
/// to exercise the cache-then-fall-back behaviour of
/// [CachedMenuRepository] without a real network.
class _FlakyMenuRepository implements MenuRepository {
  int calls = 0;

  @override
  Future<List<MenuCategory>> fetchMenu() async {
    calls += 1;
    if (calls == 1) {
      return [
        const MenuCategory(
          id: 'cat-coffee',
          name: 'Coffee',
          items: [
            MenuItem(
              id: 'c3',
              name: 'Espresso Orange',
              description: 'iced, signature',
              basePrice: 5.50,
              clayColor: 'clay-coral',
            ),
          ],
        ),
      ];
    }
    throw Exception('Network unreachable');
  }

  @override
  Stream<LiveStatus> watchLiveStatus() => const Stream.empty();
}

/// A fake repository that always throws, used to prove a cold cache
/// still surfaces the error instead of swallowing it.
class _AlwaysFailingMenuRepository implements MenuRepository {
  @override
  Future<List<MenuCategory>> fetchMenu() async {
    throw Exception('Network unreachable');
  }

  @override
  Stream<LiveStatus> watchLiveStatus() => const Stream.empty();
}

void main() {
  group('CachedMenuRepository', () {
    test('falls back to the cached menu when the network call fails', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final inner = _FlakyMenuRepository();
      final cached = CachedMenuRepository(inner, prefs);

      final first = await cached.fetchMenu();
      expect(first, hasLength(1));
      expect(first.first.items.first.name, 'Espresso Orange');

      // Second call: the inner repository throws, so this must come
      // back from the cache written by the first call, not rethrow.
      final second = await cached.fetchMenu();
      expect(second, hasLength(1));
      expect(second.first.items.first.name, 'Espresso Orange');
      expect(inner.calls, 2);
    });

    test('rethrows when there is no cache to fall back to', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final cached = CachedMenuRepository(_AlwaysFailingMenuRepository(), prefs);

      expect(() => cached.fetchMenu(), throwsA(isA<Exception>()));
    });
  });
}
