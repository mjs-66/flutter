import 'dart:ui' show Color;

/// The colours used to draw one shoe.
class ShoeColors {
  const ShoeColors({
    required this.upper,
    required this.sole,
    required this.mid,
    required this.accent,
    required this.lace,
  });

  final Color upper;
  final Color sole;
  final Color mid;
  final Color accent;
  final Color lace;

  Map<String, int> toJson() => {
    'upper': upper.toARGB32(),
    'sole': sole.toARGB32(),
    'mid': mid.toARGB32(),
    'accent': accent.toARGB32(),
    'lace': lace.toARGB32(),
  };

  factory ShoeColors.fromJson(Map<String, dynamic> j) => ShoeColors(
    upper: Color(j['upper'] as int),
    sole: Color(j['sole'] as int),
    mid: Color(j['mid'] as int),
    accent: Color(j['accent'] as int),
    lace: Color(j['lace'] as int),
  );
}

enum ShoeShape { sneaker, runner, hightop, boot, loafer }

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.shape,
    required this.price,
    required this.colors,
    required this.tint,
    required this.description,
    this.was,
    this.tag,
    this.soldOut = const [],
  });

  final String id;
  final String name;
  final String category;
  final ShoeShape shape;
  final int price;

  /// Price before the discount, when the shoe is on sale.
  final int? was;
  final ShoeColors colors;

  /// Main colour of the picture. Painted in the frame before the picture is
  /// ready, so the frame never shows up empty (LQIP stand-in).
  final Color tint;
  final String description;
  final String? tag;

  /// EU sizes that are out of stock.
  final List<int> soldOut;

  int get sizesInStock => sizeChart.length - soldOut.length;

  int? get discountPercent =>
      was == null ? null : ((1 - price / was!) * 100).round();

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category,
    'shape': shape.name,
    'price': price,
    'was': was,
    'colors': colors.toJson(),
    'tint': tint.toARGB32(),
    'description': description,
    'tag': tag,
    'soldOut': soldOut,
  };

  factory Product.fromJson(Map<String, dynamic> j) => Product(
    id: j['id'] as String,
    name: j['name'] as String,
    category: j['category'] as String,
    shape: ShoeShape.values.byName(j['shape'] as String),
    price: j['price'] as int,
    was: j['was'] as int?,
    colors: ShoeColors.fromJson((j['colors'] as Map).cast<String, dynamic>()),
    tint: Color(j['tint'] as int),
    description: j['description'] as String,
    tag: j['tag'] as String?,
    soldOut: (j['soldOut'] as List).cast<int>(),
  );
}

/// EU size, US size, foot length in cm.
typedef SizeRow = ({int eu, String us, String cm});

const List<SizeRow> sizeChart = [
  (eu: 39, us: '6.5', cm: '24.5'),
  (eu: 40, us: '7', cm: '25'),
  (eu: 41, us: '8', cm: '26'),
  (eu: 42, us: '8.5', cm: '26.5'),
  (eu: 43, us: '9.5', cm: '27.5'),
  (eu: 44, us: '10', cm: '28'),
  (eu: 45, us: '11', cm: '29'),
];

const List<String> categories = ['ทั้งหมด', 'วิ่ง', 'ลำลอง', 'บูท', 'ทางการ'];

const int freeShippingFrom = 3000;
const int shippingFee = 60;

/// Formats baht with thousands separators, e.g. ฿3,290.
String thb(int n) {
  final s = n.abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) {
      b.write(',');
    }
    b.write(s[i]);
  }
  return '${n < 0 ? '-' : ''}฿$b';
}

const List<Product> sampleProducts = [
  Product(
    id: 'run01',
    name: 'ก้าวรัน 01',
    category: 'วิ่ง',
    shape: ShoeShape.runner,
    price: 3290,
    colors: ShoeColors(upper: Color(0xFF2B55E0), sole: Color(0xFFF4F6F8), mid: Color(0xFFFFFFFF), accent: Color(0xFF111827), lace: Color(0xFFFFFFFF)),
    tint: Color(0xFFDBE4FF),
    tag: 'ขายดี',
    description: 'พื้นโฟมหนา 34 มม. หน้าผ้าตาข่ายระบายอากาศ เหมาะกับวิ่งระยะ 5–21 กม.',
    soldOut: [45],
  ),
  Product(
    id: 'runnight',
    name: 'ก้าวรัน ไนท์',
    category: 'วิ่ง',
    shape: ShoeShape.runner,
    price: 3490,
    was: 3990,
    colors: ShoeColors(upper: Color(0xFF1F2937), sole: Color(0xFFFF7A1A), mid: Color(0xFF2D3748), accent: Color(0xFFFF7A1A), lace: Color(0xFFE5E7EB)),
    tint: Color(0xFFE3E5EA),
    description: 'รุ่นเดียวกับรัน 01 เพิ่มแถบสะท้อนแสงรอบส้น สำหรับคนวิ่งตอนเย็น',
    soldOut: [39],
  ),
  Product(
    id: 'daylow',
    name: 'เดย์ไลท์ โลว์',
    category: 'ลำลอง',
    shape: ShoeShape.sneaker,
    price: 2190,
    colors: ShoeColors(upper: Color(0xFFF8FAFC), sole: Color(0xFFE2E8F0), mid: Color(0xFFFFFFFF), accent: Color(0xFF94A3B8), lace: Color(0xFFF1F5F9)),
    tint: Color(0xFFEEF1F5),
    description: 'หนังสังเคราะห์สีขาวล้วน พื้นยางเย็บรอบ ใส่กับกางเกงยีนส์หรือสแล็กได้หมด',
  ),
  Product(
    id: 'daynavy',
    name: 'เดย์ไลท์ โลว์ สีกรม',
    category: 'ลำลอง',
    shape: ShoeShape.sneaker,
    price: 2190,
    colors: ShoeColors(upper: Color(0xFF1E2A4A), sole: Color(0xFFF1F5F9), mid: Color(0xFFFFFFFF), accent: Color(0xFFCBD5E1), lace: Color(0xFFF8FAFC)),
    tint: Color(0xFFD9DEEA),
    description: 'ผ้าแคนวาสสีกรม ซักมือได้ เปลี่ยนเชือกสีขาวให้ในกล่อง',
    soldOut: [44, 45],
  ),
  Product(
    id: 'courtred',
    name: 'คอร์ท ไฮ แดง',
    category: 'ลำลอง',
    shape: ShoeShape.hightop,
    price: 2890,
    colors: ShoeColors(upper: Color(0xFFC81E3A), sole: Color(0xFFF8FAFC), mid: Color(0xFFFFFFFF), accent: Color(0xFFF8FAFC), lace: Color(0xFFFFFFFF)),
    tint: Color(0xFFF6DADE),
    tag: 'ใหม่',
    description: 'หุ้มข้อสูง บุฟองน้ำรอบข้อเท้า สีแดงสดตัดขาว',
  ),
  Product(
    id: 'courtolive',
    name: 'คอร์ท ไฮ เขียวมะกอก',
    category: 'ลำลอง',
    shape: ShoeShape.hightop,
    price: 2890,
    was: 3190,
    colors: ShoeColors(upper: Color(0xFF5B6B3A), sole: Color(0xFFEFE9DC), mid: Color(0xFFF7F3EA), accent: Color(0xFF2F3A1E), lace: Color(0xFFEFE9DC)),
    tint: Color(0xFFE3E7D6),
    description: 'หนังกลับสีเขียวมะกอก พื้นสีงาช้าง เข้ากับโทนเอิร์ธ',
    soldOut: [40],
  ),
  Product(
    id: 'doibrown',
    name: 'ดอยบูท น้ำตาล',
    category: 'บูท',
    shape: ShoeShape.boot,
    price: 4590,
    colors: ShoeColors(upper: Color(0xFF8A5A2B), sole: Color(0xFF2B1D12), mid: Color(0xFF4A3220), accent: Color(0xFF5C3B1C), lace: Color(0xFFD9B27C)),
    tint: Color(0xFFEFE0CF),
    description: 'หนังแท้กันน้ำ พื้นยางดอกลึก ใส่เดินป่าหรือหน้าฝนก็ไม่ลื่น',
    soldOut: [39, 45],
  ),
  Product(
    id: 'doiblack',
    name: 'ดอยบูท ดำ',
    category: 'บูท',
    shape: ShoeShape.boot,
    price: 4590,
    colors: ShoeColors(upper: Color(0xFF1C1C1F), sole: Color(0xFF111113), mid: Color(0xFF2A2A2E), accent: Color(0xFF3A3A40), lace: Color(0xFFB8B8C0)),
    tint: Color(0xFFDCDDE2),
    tag: 'เหลือน้อย',
    description: 'รุ่นเดียวกับสีน้ำตาลในหนังดำด้าน ใส่ทำงานได้',
    soldOut: [41, 42],
  ),
  Product(
    id: 'sathorn',
    name: 'สาทร โลฟเฟอร์',
    category: 'ทางการ',
    shape: ShoeShape.loafer,
    price: 3890,
    colors: ShoeColors(upper: Color(0xFF6B3A1F), sole: Color(0xFF2A170C), mid: Color(0xFF3D2414), accent: Color(0xFFA0643A), lace: Color(0xFFC8925F)),
    tint: Color(0xFFECDCCD),
    description: 'หนังวัวขัดเงา ไม่มีเชือก สวมง่าย เหมาะกับชุดทำงานและงานแต่ง',
  ),
  Product(
    id: 'sathornblk',
    name: 'สาทร โลฟเฟอร์ ดำ',
    category: 'ทางการ',
    shape: ShoeShape.loafer,
    price: 3890,
    was: 4290,
    colors: ShoeColors(upper: Color(0xFF141416), sole: Color(0xFF0B0B0C), mid: Color(0xFF1E1E21), accent: Color(0xFF3B3B40), lace: Color(0xFF6B6B72)),
    tint: Color(0xFFD8D9DE),
    description: 'สีดำเงา พื้นหนังเสริมยางกันลื่น',
    soldOut: [39],
  ),
];
