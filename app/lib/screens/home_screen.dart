import 'package:flutter/material.dart';

import '../data/menu_data.dart';
import '../data/menu_repository.dart';
import '../theme/app_theme.dart';

/// The Home tab: a live status strip, one featured item, and shortcuts into
/// the Menu tab's categories.
class HomeScreen extends StatefulWidget {
  /// Called with a bottom-nav tab index (`1` for Menu) when a shortcut is
  /// tapped, so `RootNav` can switch tabs.
  final void Function(int tabIndex) onNavigate;

  final MenuRepository repository;

  HomeScreen({super.key, required this.onNavigate, MenuRepository? repository})
      : repository = repository ?? MockMenuRepository();

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  LiveStatus? _liveStatus;
  MenuItem? _featuredItem;
  int _featuredQty = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final status = await widget.repository.fetchLiveStatus();
    final menu = await widget.repository.fetchMenu();
    final coffee = menu.firstWhere(
      (c) => c.category.name == 'Coffee',
      orElse: () => menu.first,
    );
    if (!mounted) return;
    setState(() {
      _liveStatus = status;
      _featuredItem = coffee.category.items.first;
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final status = _liveStatus;
    final featured = _featuredItem;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'GOOD AFTERNOON',
            style: TextStyle(
              color: AppColors.accent,
              letterSpacing: 2,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          Text('What sounds\ngood?', style: textTheme.displayLarge),
          const SizedBox(height: 20),
          if (status != null) _LiveStrip(status: status),
          const SizedBox(height: 24),
          if (featured != null)
            _FeaturedCard(
              item: featured,
              qty: _featuredQty,
              onAdd: () => setState(() => _featuredQty = 1),
              onStep: (delta) => setState(
                () => _featuredQty = (_featuredQty + delta).clamp(0, 99),
              ),
            ),
          const SizedBox(height: 24),
          Text('JUMP TO MENU', style: textTheme.bodySmall?.copyWith(
            color: AppColors.tan,
            letterSpacing: 1.2,
          )),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final category in const ['Brunch', 'Coffee', 'Sweets'])
                _JumpChip(label: category, onTap: () => widget.onNavigate(1)),
            ],
          ),
        ],
      ),
    );
  }
}

/// A horizontal row of three read-only status chips: queue level, what's on
/// the bar, and table availability — the café's "live, right now" state.
class _LiveStrip extends StatelessWidget {
  final LiveStatus status;

  const _LiveStrip({required this.status});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _StatusChip(label: status.queueLevel, live: true),
          const SizedBox(width: 8),
          _StatusChip(label: status.roastOnBar, live: false),
          const SizedBox(width: 8),
          _StatusChip(label: status.tablesFree, live: false),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final bool live;

  const _StatusChip({required this.label, required this.live});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: live ? AppColors.accent.withValues(alpha: 0.6) : AppColors.line,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (live) ...[
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: AppColors.accent,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: TextStyle(
              color: live ? AppColors.accent : AppColors.tan,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

/// Today's featured item: an "Add" button that morphs into a +/- stepper
/// once something has been added, mirroring the Clay Bento design's
/// add-morph interaction (full cart wiring lands with F2/F3).
class _FeaturedCard extends StatelessWidget {
  final MenuItem item;
  final int qty;
  final VoidCallback onAdd;
  final void Function(int delta) onStep;

  const _FeaturedCard({
    required this.item,
    required this.qty,
    required this.onAdd,
    required this.onStep,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SEASONAL',
            style: TextStyle(
              color: AppColors.accent,
              fontSize: 11,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            item.name,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 19),
          ),
          if (item.description != null) ...[
            const SizedBox(height: 4),
            Text(
              item.description!,
              style: const TextStyle(color: AppColors.tan, fontSize: 13),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                item.price,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              qty == 0
                  ? ElevatedButton(onPressed: onAdd, child: const Text('Add'))
                  : _Stepper(qty: qty, onStep: onStep),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  final int qty;
  final void Function(int delta) onStep;

  const _Stepper({required this.qty, required this.onStep});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.accent),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: () => onStep(-1),
            icon: const Icon(Icons.remove, size: 16),
            color: AppColors.cream,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
          ),
          Text('$qty', style: const TextStyle(fontWeight: FontWeight.w700)),
          IconButton(
            onPressed: () => onStep(1),
            icon: const Icon(Icons.add, size: 16),
            color: AppColors.cream,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
          ),
        ],
      ),
    );
  }
}

class _JumpChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _JumpChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(onPressed: onTap, child: Text(label));
  }
}
