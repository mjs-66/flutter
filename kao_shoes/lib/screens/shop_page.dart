import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/product_repository.dart';
import '../data/products.dart';
import '../state/cart.dart';
import '../widgets/shoe_image.dart';
import '../widgets/skeleton.dart';
import 'cart_drawer.dart';
import 'product_sheet.dart';

enum SortOrder { featured, priceLow, priceHigh }

/// Height of the text block under each card picture. The skeleton uses the
/// same numbers, so swapping skeleton for cards moves nothing.
const double _nameH = 22, _subH = 20, _priceH = 22, _gapTop = 8, _gapMid = 4;
const double _cardTextH = _gapTop + _nameH + _subH + _gapMid + _priceH;

class ShopPage extends StatefulWidget {
  const ShopPage({super.key, required this.cart, required this.repository});

  final Cart cart;
  final ProductRepository repository;

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  List<Product>? _items;
  String _category = categories.first;
  SortOrder _sort = SortOrder.featured;
  String _status = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool fresh = false}) async {
    final cached = fresh ? null : await widget.repository.readCache();
    if (!mounted) {
      return;
    }
    setState(() {
      _items = cached;
      _status = cached != null
          ? 'โหลดจาก cache ในเครื่องทันที กำลังอัปเดตเบื้องหลัง…'
          : 'ไม่มี cache กำลังโหลดจากเซิร์ฟเวอร์…';
    });
    final watch = Stopwatch()..start();
    final latest = await widget.repository.fetch();
    if (!mounted) {
      return;
    }
    setState(() {
      _items = latest;
      _status = cached != null
          ? 'แสดงจาก cache ทันที และอัปเดตจากเซิร์ฟเวอร์แล้ว'
          : 'โหลดจากเซิร์ฟเวอร์ใช้เวลา '
                '${(watch.elapsedMilliseconds / 1000).toStringAsFixed(1)} วินาที '
                'รอบหน้าจะขึ้นทันที';
    });
  }

  Future<void> _reloadWithoutCache() async {
    await widget.repository.clearCache();
    await _load(fresh: true);
  }

  List<Product> get _visible {
    final list = _items!
        .where((p) => _category == categories.first || p.category == _category)
        .toList();
    switch (_sort) {
      case SortOrder.featured:
        break;
      case SortOrder.priceLow:
        list.sort((a, b) => a.price.compareTo(b.price));
      case SortOrder.priceHigh:
        list.sort((a, b) => b.price.compareTo(a.price));
    }
    return list;
  }

  void _openProduct(Product p) {
    showProductSheet(context, product: p, cart: widget.cart);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      endDrawer: CartDrawer(cart: widget.cart),
      appBar: AppBar(
        titleSpacing: 0,
        title: _Constrained(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                'ก้าว',
                style: theme.textTheme.titleLarge!.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -.3,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'รองเท้าคัดมา 10 คู่',
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall!.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          Builder(
            builder: (context) => Padding(
              padding: const EdgeInsets.only(right: 12),
              child: _CartButton(
                cart: widget.cart,
                onPressed: () => Scaffold.of(context).openEndDrawer(),
              ),
            ),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          _pad(const _Intro()),
          _pad(_filters(theme)),
          _grid(),
          _pad(_Notes(status: _status, onReload: _reloadWithoutCache)),
        ],
      ),
    );
  }

  Widget _filters(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Wrap(
        spacing: 12,
        runSpacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final c in categories)
                ChoiceChip(
                  label: Text(c),
                  selected: c == _category,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _category = c),
                ),
            ],
          ),
          DropdownButton<SortOrder>(
            value: _sort,
            underline: const SizedBox.shrink(),
            borderRadius: BorderRadius.circular(10),
            items: const [
              DropdownMenuItem(value: SortOrder.featured, child: Text('แนะนำ')),
              DropdownMenuItem(
                value: SortOrder.priceLow,
                child: Text('ราคาต่ำ → สูง'),
              ),
              DropdownMenuItem(
                value: SortOrder.priceHigh,
                child: Text('ราคาสูง → ต่ำ'),
              ),
            ],
            onChanged: (v) => setState(() => _sort = v!),
          ),
        ],
      ),
    );
  }

  Widget _grid() {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final gutter = _gutter(constraints.crossAxisExtent);
        final inner = constraints.crossAxisExtent - gutter * 2;
        final narrow = inner < 460;
        final spacing = narrow ? 12.0 : 18.0;
        final cols = narrow ? 2 : math.max(2, math.min(5, (inner / 210).floor()));
        final tileW = (inner - spacing * (cols - 1)) / cols;
        final delegate = SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          mainAxisSpacing: spacing + 8,
          crossAxisSpacing: spacing,
          mainAxisExtent: tileW + _cardTextH,
        );

        final Widget sliver;
        if (_items == null) {
          sliver = SliverToBoxAdapter(
            child: DelayedReveal(
              child: Shimmer(
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: delegate,
                  itemCount: 8,
                  itemBuilder: (_, _) => const _SkeletonCard(),
                ),
              ),
            ),
          );
        } else {
          final list = _visible;
          sliver = list.isEmpty
              ? const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: Text('ยังไม่มีสินค้าในหมวดนี้')),
                  ),
                )
              : SliverGrid.builder(
                  gridDelegate: delegate,
                  itemCount: list.length,
                  itemBuilder: (_, i) => _ProductCard(
                    key: ValueKey(list[i].id),
                    product: list[i],
                    onTap: () => _openProduct(list[i]),
                  ),
                );
        }
        return SliverPadding(
          padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 32),
          sliver: sliver,
        );
      },
    );
  }

  Widget _pad(Widget child) => SliverLayoutBuilder(
    builder: (context, c) => SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: _gutter(c.crossAxisExtent)),
      sliver: SliverToBoxAdapter(child: child),
    ),
  );
}

const double _maxWidth = 1120;
double _gutter(double width) => math.max(16, (width - _maxWidth) / 2);

class _Constrained extends StatelessWidget {
  const _Constrained({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 16),
    child: child,
  );
}

class _CartButton extends StatelessWidget {
  const _CartButton({required this.cart, required this.onPressed});
  final Cart cart;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: cart,
      builder: (context, _) => OutlinedButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.shopping_bag_outlined, size: 18),
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('ตะกร้า'),
            const SizedBox(width: 8),
            Container(
              constraints: const BoxConstraints(minWidth: 22),
              height: 22,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: scheme.primary,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '${cart.count}',
                style: TextStyle(
                  color: scheme.onPrimary,
                  fontSize: 12,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'รองเท้าที่ใส่ได้ทุกวัน คัดมาแค่ 10 คู่',
            style: t.headlineMedium!.copyWith(
              fontWeight: FontWeight.w700,
              height: 1.15,
              letterSpacing: -.5,
            ),
          ),
          const SizedBox(height: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Text(
              'มีทั้งรองเท้าวิ่ง ลำลอง บูท และโลฟเฟอร์ ไซซ์ EU 39–45 '
              'เปลี่ยนไซซ์ฟรีภายใน 14 วัน ส่งฟรีเมื่อซื้อครบ ${thb(freeShippingFrom)}',
              style: t.bodyMedium!.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({super.key, required this.product, required this.onTap});

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = product;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final badge = p.discountPercent != null
        ? _Badge('ลด ${p.discountPercent}%', sale: true)
        : p.tag != null
        ? _Badge(p.tag!)
        : null;

    return Semantics(
      button: true,
      label: '${p.name} ${thb(p.price)}',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                ShoeImage(product: p),
                if (badge != null) Positioned(top: 10, left: 10, child: badge),
              ],
            ),
            const SizedBox(height: _gapTop),
            SizedBox(
              height: _nameH,
              child: Text(
                p.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall!.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            SizedBox(
              height: _subH,
              child: Text(
                '${p.category} · ${p.sizesInStock} ไซซ์พร้อมส่ง',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall!.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: _gapMid),
            SizedBox(height: _priceH, child: PriceText(product: p)),
          ],
        ),
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AspectRatio(aspectRatio: 1, child: SkeletonBox(radius: 14)),
          const SizedBox(height: _gapTop),
          SizedBox(
            height: _nameH,
            child: Center(child: SkeletonBox(width: c.maxWidth * .7, height: 14)),
          ),
          SizedBox(
            height: _subH,
            child: Align(
              alignment: Alignment.centerLeft,
              child: SkeletonBox(width: c.maxWidth * .5, height: 11),
            ),
          ),
          const SizedBox(height: _gapMid),
          SizedBox(
            height: _priceH,
            child: Align(
              alignment: Alignment.centerLeft,
              child: SkeletonBox(width: c.maxWidth * .35, height: 14),
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.text, {this.sale = false});
  final String text;
  final bool sale;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: sale ? saleColor(context) : scheme.surface,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: sale ? Colors.white : scheme.onSurface,
        ),
      ),
    );
  }
}

Color saleColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const Color(0xFFFB923C)
    : const Color(0xFFC2410C);

/// Current price, plus the struck-out old price when on sale.
class PriceText extends StatelessWidget {
  const PriceText({super.key, required this.product, this.large = false});
  final Product product;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const tabular = [FontFeature.tabularFigures()];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          thb(product.price),
          style: TextStyle(
            fontSize: large ? 20 : 15,
            fontWeight: FontWeight.w600,
            fontFeatures: tabular,
            color: product.was != null ? saleColor(context) : scheme.onSurface,
          ),
        ),
        if (product.was != null) ...[
          const SizedBox(width: 8),
          Text(
            thb(product.was!),
            style: TextStyle(
              fontSize: large ? 14 : 12,
              fontFeatures: tabular,
              color: scheme.onSurfaceVariant,
              decoration: TextDecoration.lineThrough,
            ),
          ),
        ],
      ],
    );
  }
}

class _Notes extends StatelessWidget {
  const _Notes({required this.status, required this.onReload});
  final String status;
  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      height: 1.6,
    );
    const points = [
      'ระหว่างโหลดสินค้าจะโชว์ skeleton ทรงเดียวกับการ์ดจริง และโชว์เฉพาะตอนรอเกิน 0.2 วินาที',
      'กรอบรูปทุกใบจองที่ไว้ด้วย AspectRatio 1:1 ตอนข้อมูลมาหน้าจึงไม่ขยับ',
      'รูปขึ้นแบบเบลอสีหลักก่อนแล้วค่อยชัด รูปที่เคยโชว์แล้วจะขึ้นทันทีไม่ต้องเฟด',
      'เก็บรายการสินค้าไว้ในเครื่อง เข้ารอบสองโชว์ของเดิมทันทีแล้วค่อยอัปเดตเบื้องหลัง',
    ];
    return Container(
      padding: const EdgeInsets.only(top: 22, bottom: 36),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: theme.dividerColor)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(
            'หน้านี้ทำตามแนวทาง web-quality-1',
            style: theme.textTheme.labelLarge!.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          for (final p in points) Text('•  $p', style: muted),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton(
                onPressed: onReload,
                child: const Text('ล้าง cache แล้วโหลดใหม่ (ดู skeleton)'),
              ),
              Text(status, style: muted),
            ],
          ),
          Text(
            'ร้านตัวอย่าง ราคาและสินค้าเป็นข้อมูลสาธิต การสั่งซื้อไม่ได้ส่งข้อมูลไปที่ไหน',
            style: muted,
          ),
        ],
      ),
    );
  }
}
