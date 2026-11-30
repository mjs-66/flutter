import 'package:material_ui/material_ui.dart';

import '../data/products.dart';
import '../state/cart.dart';
import '../widgets/shoe_image.dart';
import 'shop_page.dart' show PriceText;

Future<void> showProductSheet(
  BuildContext context, {
  required Product product,
  required Cart cart,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 760),
    builder: (_) => ProductSheet(product: product, cart: cart),
  );
}

class ProductSheet extends StatefulWidget {
  const ProductSheet({super.key, required this.product, required this.cart});
  final Product product;
  final Cart cart;

  @override
  State<ProductSheet> createState() => _ProductSheetState();
}

class _ProductSheetState extends State<ProductSheet> {
  int? _size;
  String _hint = '';

  @override
  void initState() {
    super.initState();
    if (widget.product.soldOut.isNotEmpty) {
      _hint = 'ไซซ์ที่ขีดฆ่าหมดชั่วคราว';
    }
  }

  void _add() {
    widget.cart.add(widget.product, _size!);
    setState(() => _hint = 'ใส่ ${widget.product.name} ไซซ์ $_size ลงตะกร้าแล้ว');
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final wide = MediaQuery.sizeOf(context).width >= 680;

    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Text(
          p.category.toUpperCase(),
          style: theme.textTheme.labelMedium!.copyWith(
            color: scheme.onSurfaceVariant,
            letterSpacing: .6,
          ),
        ),
        Text(
          p.name,
          style: theme.textTheme.headlineSmall!.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        PriceText(product: p, large: true),
        Text(
          p.description,
          style: theme.textTheme.bodyMedium!.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        Text(
          'เลือกไซซ์ (EU · US · ความยาวเท้า)',
          style: theme.textTheme.labelMedium!.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final s in sizeChart)
              _SizeTile(
                row: s,
                selected: _size == s.eu,
                enabled: !p.soldOut.contains(s.eu),
                onTap: () => setState(() => _size = s.eu),
              ),
          ],
        ),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: _size == null ? null : _add,
            child: Text(
              _size == null ? 'เลือกไซซ์ก่อน' : 'ใส่ตะกร้า · ไซซ์ $_size',
            ),
          ),
        ),
        SizedBox(
          height: 20,
          child: Text(
            _hint,
            style: theme.textTheme.bodySmall!.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );

    final picture = ShoeImage(product: p, aspectRatio: wide ? 1 : 4 / 3);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 24,
              children: [
                Expanded(child: picture),
                Expanded(child: details),
              ],
            )
          : Column(spacing: 16, children: [picture, details]),
    );
  }
}

class _SizeTile extends StatelessWidget {
  const _SizeTile({
    required this.row,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final SizeRow row;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final strike = enabled ? null : TextDecoration.lineThrough;
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: 'ไซซ์ EU ${row.eu}${enabled ? '' : ' หมด'}',
      excludeSemantics: true,
      child: Opacity(
        opacity: enabled ? 1 : .35,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: 92,
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: selected ? scheme.primary : scheme.outlineVariant,
                width: selected ? 2 : 1,
              ),
            ),
            child: Column(
              children: [
                Text(
                  '${row.eu}',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    decoration: strike,
                  ),
                ),
                Text(
                  'US ${row.us} · ${row.cm} ซม.',
                  style: TextStyle(
                    fontSize: 11,
                    color: scheme.onSurfaceVariant,
                    decoration: strike,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
