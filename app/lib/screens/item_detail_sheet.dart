import 'package:flutter/material.dart';

import '../models/cart_line.dart';
import '../models/menu_item_ref.dart';

/// Clay Bento palette used by this screen's widgets only. F1 owns
/// `theme/app_theme.dart`'s rebrand (issue #3) — this stays local so
/// the two branches don't collide on that file.
class _ClayColors {
  _ClayColors._();
  static const cocoaBg = Color(0xFF2B2017);
  static const surface = Color(0xFF352819);
  static const accentCoral = Color(0xFFFF7A5C);
  static const accentInk = Color(0xFF2E0F06);
  static const mint = Color(0xFF8FD9B6);
  static const fg = Color(0xFFF8EFE0);
  static const fgMuted = Color(0xFFBBA98D);
  static const line = Color(0xFF4A3A26);
}

const List<String> _sizeCodes = ['S', 'M', 'L'];
const List<double> _sizeDelta = [0, 0.5, 1.0];

const Map<String, double> _extraDelta = {
  'oat': 0.5,
  'shot': 0.8,
  'syrup': 0.5,
};
const Map<String, String> _extraLabel = {
  'oat': 'Oat milk',
  'shot': 'Extra shot',
  'syrup': 'Syrup',
};

/// Shows the size/extras picker for [item]; resolves with the chosen
/// [CartLine], or `null` if dismissed without adding.
Future<CartLine?> showItemDetailSheet(
  BuildContext context,
  MenuItemRef item,
) {
  return showModalBottomSheet<CartLine>(
    context: context,
    backgroundColor: _ClayColors.cocoaBg,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (context) => _ItemDetailSheet(item: item),
  );
}

class _ItemDetailSheet extends StatefulWidget {
  final MenuItemRef item;
  const _ItemDetailSheet({required this.item});

  @override
  State<_ItemDetailSheet> createState() => _ItemDetailSheetState();
}

class _ItemDetailSheetState extends State<_ItemDetailSheet> {
  int _sizeIndex = 1; // default M
  final Set<String> _extras = {};

  double get _unitPrice {
    var price = widget.item.basePrice + _sizeDelta[_sizeIndex];
    for (final e in _extras) {
      price += _extraDelta[e] ?? 0;
    }
    return price;
  }

  void _toggleExtra(String code) {
    setState(() {
      if (_extras.contains(code)) {
        _extras.remove(code);
      } else {
        _extras.add(code);
      }
    });
  }

  void _confirm() {
    final line = CartLine(
      itemId: widget.item.id,
      itemName: widget.item.name,
      sizeCode: _sizeCodes[_sizeIndex],
      extras: _extras.toList(),
      qty: 1,
      unitPrice: _unitPrice,
    );
    Navigator.pop(context, line);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: _ClayColors.line,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          Text(
            widget.item.name,
            style: const TextStyle(
              color: _ClayColors.fg,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (widget.item.description != null) ...[
            const SizedBox(height: 4),
            Text(
              widget.item.description!,
              style: const TextStyle(color: _ClayColors.fgMuted, fontSize: 13),
            ),
          ],
          const SizedBox(height: 18),
          const Text(
            'SIZE',
            style: TextStyle(
              color: _ClayColors.fgMuted,
              fontSize: 11,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          _SizeSegmented(
            selectedIndex: _sizeIndex,
            onChanged: (i) => setState(() => _sizeIndex = i),
          ),
          const SizedBox(height: 18),
          const Text(
            'EXTRAS',
            style: TextStyle(
              color: _ClayColors.fgMuted,
              fontSize: 11,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _extraDelta.keys.map((code) {
              final active = _extras.contains(code);
              return GestureDetector(
                onTap: () => _toggleExtra(code),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(
                    color: active ? _ClayColors.mint : _ClayColors.surface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: active ? _ClayColors.mint : _ClayColors.line,
                    ),
                  ),
                  child: Text(
                    _extraLabel[code]!,
                    style: TextStyle(
                      color: active ? _ClayColors.accentInk : _ClayColors.fgMuted,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _confirm,
              style: ElevatedButton.styleFrom(
                backgroundColor: _ClayColors.accentCoral,
                foregroundColor: _ClayColors.accentInk,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                'Add — €${_unitPrice.toStringAsFixed(2)}',
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SizeSegmented extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const _SizeSegmented({required this.selectedIndex, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _ClayColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _ClayColors.line),
      ),
      padding: const EdgeInsets.all(3),
      child: Row(
        children: List.generate(_sizeCodes.length, (i) {
          final active = i == selectedIndex;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: active ? _ClayColors.accentCoral : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                ),
                alignment: Alignment.center,
                child: Text(
                  _sizeCodes[i],
                  style: TextStyle(
                    color: active ? _ClayColors.accentInk : _ClayColors.fgMuted,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
