import '../theme/app_theme.dart';
import 'menu_data.dart';

/// A [MenuCategory] paired with the clay tile color its items render in.
///
/// Built from [menuData] by [MenuRepository.fetchMenu] — the color cycles
/// through [AppColors.clayCycle] by category position, so screens never
/// hardcode a color-to-category mapping themselves.
class ClayMenuCategory {
  final MenuCategory category;
  final int clayColorValue;

  const ClayMenuCategory({required this.category, required this.clayColorValue});
}

/// The café's live, read-right-now state: queue, what's on the bar, and
/// table availability. Shown as three chips on the Home screen.
class LiveStatus {
  final String queueLevel;
  final String roastOnBar;
  final String tablesFree;

  const LiveStatus({
    required this.queueLevel,
    required this.roastOnBar,
    required this.tablesFree,
  });
}

/// Where the Home and Menu screens get their data.
///
/// [MockMenuRepository] is the only implementation today, backed by the
/// static [menuData]. A real implementation (Supabase `/menu` +
/// `live_status`, per the backend contract) replaces it without either
/// screen changing — they depend on this interface, not on where the data
/// actually comes from.
abstract class MenuRepository {
  Future<List<ClayMenuCategory>> fetchMenu();

  Future<LiveStatus> fetchLiveStatus();
}

/// Serves [menuData] with a clay color assigned per category, and a fixed
/// [LiveStatus] sample. Stands in until the real Supabase-backed repository
/// lands.
class MockMenuRepository implements MenuRepository {
  @override
  Future<List<ClayMenuCategory>> fetchMenu() async {
    return [
      for (var i = 0; i < menuData.length; i++)
        ClayMenuCategory(
          category: menuData[i],
          clayColorValue: AppColors.clayCycle[i % AppColors.clayCycle.length].toARGB32(),
        ),
    ];
  }

  @override
  Future<LiveStatus> fetchLiveStatus() async {
    return const LiveStatus(
      queueLevel: 'Moderate queue',
      roastOnBar: 'Light roast on bar',
      tablesFree: '3 tables free',
    );
  }
}
