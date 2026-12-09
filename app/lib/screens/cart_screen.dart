import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/order_repository.dart';
import '../models/cart_line.dart';
import '../state/cart_controller.dart';
import 'order_confirmation_screen.dart';

class _ClayColors {
  _ClayColors._();
  static const cocoaBg = Color(0xFF2B2017);
  static const surface = Color(0xFF352819);
  static const accentCoral = Color(0xFFFF7A5C);
  static const accentInk = Color(0xFF2E0F06);
  static const fg = Color(0xFFF8EFE0);
  static const fgMuted = Color(0xFFBBA98D);
  static const line = Color(0xFF4A3A26);
}

/// The cart tab: lines, subtotal, checkout. Reads [cartProvider] directly
/// (Riverpod — the state-management decision F3/issue #5 settled on), so
/// nothing needs to be threaded in from above besides [orderRepository].
class CartScreen extends ConsumerStatefulWidget {
  final OrderRepository orderRepository;

  const CartScreen({
    super.key,
    required this.orderRepository,
  });

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  bool _checkingOut = false;

  Future<void> _checkout(List<CartLine> lines) async {
    if (lines.isEmpty || _checkingOut) return;
    setState(() => _checkingOut = true);

    try {
      final confirmation = await widget.orderRepository.createOrder(lines);
      if (!mounted) return;
      ref.read(cartProvider.notifier).clear();
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => OrderConfirmationScreen(
            confirmation: confirmation,
            onBackToMenu: () =>
                Navigator.of(context).popUntil((route) => route.isFirst),
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не вдалось, спробуй ще')),
      );
    } finally {
      if (mounted) setState(() => _checkingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lines = ref.watch(cartProvider);
    final subtotal = ref.watch(cartSubtotalProvider);
    return Container(
      color: _ClayColors.cocoaBg,
          child: SafeArea(
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Cart',
                      style: TextStyle(
                        color: _ClayColors.fg,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: lines.isEmpty
                      ? const Center(
                          child: Text(
                            'Nothing here yet —\ntap a category in Menu to start.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: _ClayColors.fgMuted),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: lines.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                          itemBuilder: (context, index) =>
                              _CartRow(
                            line: lines[index],
                            onRemove: () =>
                                ref.read(cartProvider.notifier).removeAt(index),
                          ),
                        ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: _ClayColors.line)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Subtotal',
                              style: TextStyle(color: _ClayColors.fgMuted)),
                          Text(
                            '€${subtotal.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: _ClayColors.fg,
                              fontWeight: FontWeight.w700,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: lines.isEmpty || _checkingOut
                              ? null
                              : () => _checkout(lines),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _ClayColors.accentCoral,
                            foregroundColor: _ClayColors.accentInk,
                            disabledBackgroundColor:
                                _ClayColors.accentCoral.withValues(alpha: 0.35),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: _checkingOut
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: _ClayColors.accentInk,
                                  ),
                                )
                              : const Text(
                                  'Checkout',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
    );
  }
}

class _CartRow extends StatelessWidget {
  final CartLine line;
  final VoidCallback onRemove;

  const _CartRow({required this.line, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final meta = [line.sizeCode, ...line.extras].join(' · ');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: _ClayColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _ClayColors.line),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${line.qty}× ${line.itemName}',
                  style: const TextStyle(
                    color: _ClayColors.fg,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(meta,
                    style: const TextStyle(
                        color: _ClayColors.fgMuted, fontSize: 11)),
              ],
            ),
          ),
          Text(
            '€${line.lineTotal.toStringAsFixed(2)}',
            style: const TextStyle(
              color: _ClayColors.fg,
              fontWeight: FontWeight.w700,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 18, color: _ClayColors.fgMuted),
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}
