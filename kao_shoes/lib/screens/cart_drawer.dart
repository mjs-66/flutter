import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/products.dart';
import '../state/cart.dart';
import '../widgets/shoe_image.dart';

class CartDrawer extends StatefulWidget {
  const CartDrawer({super.key, required this.cart});
  final Cart cart;

  @override
  State<CartDrawer> createState() => _CartDrawerState();
}

class _CartDrawerState extends State<CartDrawer> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  String? _orderNo;
  String? _orderName;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) {
      return;
    }
    setState(() {
      _orderNo =
          'KW${(DateTime.now().millisecondsSinceEpoch % 1000000).toString().padLeft(6, '0')}';
      _orderName = _name.text.trim();
    });
    widget.cart.clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Drawer(
      width: math.min(420, MediaQuery.sizeOf(context).width),
      shape: const RoundedRectangleBorder(),
      child: SafeArea(
        child: ListenableBuilder(
          listenable: widget.cart,
          builder: (context, _) {
            final cart = widget.cart;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 8, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'ตะกร้า',
                          style: theme.textTheme.titleLarge!.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'ปิดตะกร้า',
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(child: _body(context, cart)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _body(BuildContext context, Cart cart) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    if (_orderNo != null) {
      return Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Text(
              'รับออเดอร์ $_orderNo แล้ว',
              style: theme.textTheme.titleLarge!.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'ขอบคุณคุณ$_orderName นี่เป็นร้านตัวอย่าง '
              'ไม่มีการตัดเงินหรือส่งข้อมูลไปที่ไหน',
              style: muted,
            ),
            TextButton(
              onPressed: () => setState(() => _orderNo = null),
              child: const Text('เลือกซื้อต่อ'),
            ),
          ],
        ),
      );
    }

    if (cart.lines.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          'ตะกร้ายังว่าง เลือกรองเท้าที่ชอบแล้วกดใส่ตะกร้า',
          textAlign: TextAlign.center,
          style: muted,
        ),
      );
    }

    const tabular = [FontFeature.tabularFigures()];
    Widget sumRow(String label, String value, {bool bold = false}) => Row(
      children: [
        Expanded(child: Text(label)),
        Text(value, style: const TextStyle(fontFeatures: tabular)),
      ],
    ).let(
      (r) => bold
          ? DefaultTextStyle.merge(
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 17),
              child: r,
            )
          : r,
    );

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      children: [
        for (final line in cart.lines) _LineTile(line: line, cart: cart),
        const SizedBox(height: 12),
        sumRow('ยอดสินค้า', thb(cart.subtotal)),
        const SizedBox(height: 4),
        sumRow(
          cart.shipping > 0
              ? 'ค่าส่ง (อีก ${thb(freeShippingFrom - cart.subtotal)} ส่งฟรี)'
              : 'ค่าส่ง',
          cart.shipping > 0 ? thb(cart.shipping) : 'ฟรี',
        ),
        const SizedBox(height: 4),
        sumRow('รวม', thb(cart.total), bold: true),
        const SizedBox(height: 16),
        Form(
          key: _form,
          child: Column(
            spacing: 10,
            children: [
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'ชื่อผู้รับ'),
                autofillHints: const [AutofillHints.name],
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? 'กรอกชื่อผู้รับ' : null,
              ),
              TextFormField(
                controller: _phone,
                decoration: const InputDecoration(labelText: 'เบอร์โทร'),
                keyboardType: TextInputType.phone,
                autofillHints: const [AutofillHints.telephoneNumber],
                validator: (v) => RegExp(r'^0\d{8,9}$').hasMatch(v ?? '')
                    ? null
                    : 'เบอร์ 9–10 หลัก ขึ้นต้นด้วย 0',
              ),
              TextFormField(
                controller: _address,
                decoration: const InputDecoration(labelText: 'ที่อยู่จัดส่ง'),
                minLines: 2,
                maxLines: 4,
                autofillHints: const [AutofillHints.fullStreetAddress],
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? 'กรอกที่อยู่จัดส่ง' : null,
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
                  onPressed: _submit,
                  child: Text('สั่งซื้อ ${thb(cart.total)}'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

extension _Let<T> on T {
  R let<R>(R Function(T) f) => f(this);
}

class _LineTile extends StatelessWidget {
  const _LineTile({required this.line, required this.cart});
  final CartLine line;
  final Cart cart;

  @override
  Widget build(BuildContext context) {
    final p = line.product;
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: theme.dividerColor)),
      ),
      child: Row(
        spacing: 12,
        children: [
          SizedBox(width: 64, child: ShoeImage(product: p, radius: 10)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  'ไซซ์ EU ${line.size} · ${thb(p.price)}',
                  style: theme.textTheme.bodySmall!.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton.outlined(
            tooltip: 'ลดจำนวน',
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.remove, size: 16),
            onPressed: () => cart.decrement(line),
          ),
          Text(
            '${line.qty}',
            style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()]),
          ),
          IconButton.outlined(
            tooltip: 'เพิ่มจำนวน',
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.add, size: 16),
            onPressed: () => cart.increment(line),
          ),
        ],
      ),
    );
  }
}
