import 'package:flutter_test/flutter_test.dart';
import 'package:kao_shoes/data/product_repository.dart';
import 'package:kao_shoes/data/products.dart';
import 'package:kao_shoes/main.dart';
import 'package:kao_shoes/state/cart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('thb adds thousands separators', () {
    expect(thb(0), '฿0');
    expect(thb(990), '฿990');
    expect(thb(3290), '฿3,290');
    expect(thb(1234567), '฿1,234,567');
  });

  test('cart totals and free shipping', () {
    final cart = Cart();
    final cheap = sampleProducts.firstWhere((p) => p.id == 'daylow');
    cart.add(cheap, 42);
    expect(cart.subtotal, 2190);
    expect(cart.shipping, shippingFee);
    cart.add(cheap, 42);
    expect(cart.count, 2);
    expect(cart.lines.length, 1);
    expect(cart.shipping, 0);
    cart.decrement(cart.lines.first);
    cart.decrement(cart.lines.first);
    expect(cart.lines, isEmpty);
    expect(cart.shipping, 0);
  });

  test('products survive a cache round trip', () async {
    final repo = ProductRepository(networkDelay: Duration.zero);
    expect(await repo.readCache(), isNull);
    await repo.fetch();
    final cached = await repo.readCache();
    expect(
      cached!.map((p) => p.toJson()),
      sampleProducts.map((p) => p.toJson()),
    );
  });

  testWidgets('skeleton waits 200 ms, then cards replace it', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 1600));
    final repo = ProductRepository(
      networkDelay: const Duration(milliseconds: 1000),
    );
    await tester.pumpWidget(KaoShoesApp(cart: Cart(), repository: repo));

    // Before 200 ms the skeleton is in the tree but fully transparent.
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity).first).opacity,
      0,
    );

    // After 200 ms it fades in.
    await tester.pump(const Duration(milliseconds: 200));
    expect(
      tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity).first).opacity,
      1,
    );

    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('ก้าวรัน 01'), findsOneWidget);
    expect(find.text('สาทร โลฟเฟอร์ ดำ'), findsOneWidget);

    // Filter to boots.
    await tester.tap(find.widgetWithText(ChoiceChip, 'บูท'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('ดอยบูท ดำ'), findsOneWidget);
    expect(find.text('ก้าวรัน 01'), findsNothing);
    await tester.binding.setSurfaceSize(null);
  });
}
