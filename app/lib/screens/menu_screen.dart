import 'package:flutter/material.dart';

import '../data/menu_repository.dart';
import '../theme/app_theme.dart';

/// The Menu tab: a category chip filter above a bento grid of clay-colored
/// item tiles — one color per category, cycled from [AppColors.clayCycle].
///
/// Pure presentation over whatever [MenuRepository] returns. Add or edit
/// dishes in `menu_data.dart`, not here.
class MenuScreen extends StatefulWidget {
  final MenuRepository repository;

  /// Called when a tile is tapped, with the tapped [MenuItem]. The item
  /// detail sheet (size, extras, add-to-cart) is F2's responsibility — this
  /// screen only surfaces the tap.
  final void Function(MenuItem item)? onItemTap;

  MenuScreen({super.key, MenuRepository? repository, this.onItemTap})
      : repository = repository ?? MockMenuRepository();

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  List<MenuCategory> _categories = [];
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final categories = await widget.repository.fetchMenu();
    if (!mounted) return;
    setState(() => _categories = categories);
  }

  void _openItem(MenuItem item) {
    final onItemTap = widget.onItemTap;
    if (onItemTap != null) {
      onItemTap(item);
      return;
    }
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          '${item.name}\n\nДеталі товару (F2 доробить)',
          style: const TextStyle(color: AppColors.cream),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_categories.isEmpty) {
      return const SizedBox.shrink();
    }
    final selected = _categories[_selectedIndex];

    return Column(
      children: [
        const SizedBox(height: 16),
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _categories.length,
            separatorBuilder: (context, index) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final isActive = index == _selectedIndex;
              return _CategoryChip(
                label: _categories[index].name,
                active: isActive,
                activeColor: AppColors.clayCycle[index % AppColors.clayCycle.length],
                onTap: () => setState(() => _selectedIndex = index),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: _BentoGrid(
            category: selected,
            color: AppColors.clayCycle[_selectedIndex % AppColors.clayCycle.length],
            onItemTap: _openItem,
          ),
        ),
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.active,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: active ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: active ? Colors.transparent : AppColors.line),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? AppColors.clayInk : AppColors.tan,
            fontWeight: active ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

/// A 2-column grid of clay tiles for [category]'s items. The first item
/// spans the full width (the Clay Bento design's "hero tile" per category);
/// the rest fill a 2-column grid below it.
class _BentoGrid extends StatelessWidget {
  final MenuCategory category;
  final Color color;
  final void Function(MenuItem item) onItemTap;

  const _BentoGrid({required this.category, required this.color, required this.onItemTap});

  @override
  Widget build(BuildContext context) {
    final items = category.items;
    if (items.isEmpty) return const SizedBox.shrink();

    final hero = items.first;
    final rest = items.skip(1).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ClayTile(item: hero, color: color, onTap: () => onItemTap(hero)),
          if (rest.isNotEmpty) const SizedBox(height: 12),
          if (rest.isNotEmpty)
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: rest.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.95,
              ),
              itemBuilder: (context, index) => _ClayTile(
                item: rest[index],
                color: color,
                onTap: () => onItemTap(rest[index]),
              ),
            ),
        ],
      ),
    );
  }
}

/// One menu item rendered as a "lumpy" clay tile: a different radius on
/// each corner, a slight squish on tap.
class _ClayTile extends StatefulWidget {
  final MenuItem item;
  final Color color;
  final VoidCallback onTap;

  const _ClayTile({required this.item, required this.color, required this.onTap});

  @override
  State<_ClayTile> createState() => _ClayTileState();
}

class _ClayTileState extends State<_ClayTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.94 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(26),
              topRight: Radius.circular(22),
              bottomRight: Radius.circular(28),
              bottomLeft: Radius.circular(20),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                offset: const Offset(0, 6),
                blurRadius: 0,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.item.name,
                    style: const TextStyle(
                      color: AppColors.clayInk,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (widget.item.description != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      widget.item.description!,
                      style: TextStyle(
                        color: AppColors.clayInk.withValues(alpha: 0.65),
                        fontSize: 11,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              Text(
                widget.item.price,
                style: const TextStyle(
                  color: AppColors.clayInk,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
