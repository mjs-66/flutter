import 'package:material_ui/material_ui.dart';

import 'data/product_repository.dart';
import 'screens/shop_page.dart';
import 'state/cart.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final cart = Cart()..restore();
  runApp(KaoShoesApp(cart: cart, repository: ProductRepository()));
}

const _accentLight = Color(0xFF2B55E0);
const _accentDark = Color(0xFF7C9BFF);

ThemeData _theme(Brightness b) {
  final dark = b == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: _accentLight,
    brightness: b,
  ).copyWith(
    primary: dark ? _accentDark : _accentLight,
    onPrimary: dark ? const Color(0xFF0B1020) : Colors.white,
    surface: dark ? const Color(0xFF0F1319) : const Color(0xFFEEF1F4),
    onSurface: dark ? const Color(0xFFE8ECF2) : const Color(0xFF141A22),
    onSurfaceVariant: dark ? const Color(0xFF9AA5B4) : const Color(0xFF5B6573),
    outlineVariant: dark ? const Color(0xFF2A3340) : const Color(0xFFD5DBE3),
    surfaceContainerLow: dark ? const Color(0xFF181E27) : Colors.white,
  );
  return ThemeData(
    colorScheme: scheme,
    fontFamily: 'IBMPlexSansThai',
    scaffoldBackgroundColor: scheme.surface,
    dividerColor: scheme.outlineVariant,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      shape: Border(bottom: BorderSide(color: scheme.outlineVariant)),
    ),
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      side: BorderSide(color: scheme.outlineVariant),
      selectedColor: scheme.onSurface,
      backgroundColor: Colors.transparent,
      labelStyle: TextStyle(
        height: 1.3,
        leadingDistribution: TextLeadingDistribution.even,
        color: WidgetStateColor.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? scheme.surface
              : scheme.onSurface,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      isDense: true,
    ),
  );
}

class KaoShoesApp extends StatelessWidget {
  const KaoShoesApp({super.key, required this.cart, required this.repository});

  final Cart cart;
  final ProductRepository repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ร้านรองเท้าก้าว',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      home: ShopPage(cart: cart, repository: repository),
    );
  }
}
