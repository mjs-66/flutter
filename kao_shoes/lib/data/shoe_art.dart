import 'dart:ui' show Color;

import 'products.dart';

/// Draws each shoe as an SVG string. Stand-in for product photos.
String shoeSvg(Product p) {
  final c = p.colors;
  return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 412 300">'
      '<ellipse cx="206" cy="270" rx="170" ry="10" fill="#000000" fill-opacity=".12"/>'
      '${_shapes[p.shape]!(_Hex(c))}</svg>';
}

class _Hex {
  _Hex(ShoeColors c)
    : upper = _hex(c.upper),
      sole = _hex(c.sole),
      mid = _hex(c.mid),
      accent = _hex(c.accent),
      lace = _hex(c.lace);

  final String upper, sole, mid, accent, lace;

  static String _hex(Color c) =>
      '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
}

final Map<ShoeShape, String Function(_Hex)> _shapes = {
  ShoeShape.sneaker: (c) =>
      '''
<path d="M38 222 L374 222 L374 238 Q374 256 352 256 L62 256 Q38 256 38 238 Z" fill="${c.sole}"/>
<path d="M38 222 L374 222 L374 230 L38 230 Z" fill="${c.accent}" fill-opacity=".35"/>
<path d="M44 222 C44 176 70 156 112 146 L168 104 Q190 90 214 100 L244 124 Q296 152 344 172 Q374 186 374 222 Z" fill="${c.upper}"/>
<path d="M60 222 C64 192 86 176 120 170 L120 222 Z" fill="${c.accent}" fill-opacity=".5"/>
<circle cx="250" cy="188" r="12" fill="${c.accent}" fill-opacity=".7"/>
<g stroke="${c.lace}" stroke-width="6" stroke-linecap="round"><path d="M182 116 l22 14"/><path d="M200 132 l24 14"/><path d="M220 148 l24 12"/></g>''',
  ShoeShape.runner: (c) =>
      '''
<path d="M36 214 Q30 248 70 254 L340 254 Q378 252 376 222 L372 206 Z" fill="${c.sole}"/>
<path d="M40 210 Q90 230 150 214 T260 216 T372 206 L372 222 Q300 236 250 228 T140 230 T42 226 Z" fill="${c.mid}" fill-opacity=".9"/>
<path d="M44 210 C44 166 74 146 116 138 L172 98 Q196 84 220 98 L256 126 Q310 152 352 170 Q378 182 372 206 Z" fill="${c.upper}"/>
<path d="M96 196 Q180 150 300 168" stroke="${c.accent}" stroke-width="10" fill="none" stroke-linecap="round"/>
<path d="M44 210 C46 186 56 170 74 162 L80 210 Z" fill="${c.accent}"/>
<g stroke="${c.lace}" stroke-width="5" stroke-linecap="round"><path d="M186 110 l22 14"/><path d="M204 126 l24 14"/><path d="M224 142 l22 12"/></g>''',
  ShoeShape.hightop: (c) =>
      '''
<path d="M38 222 L374 222 L374 240 Q374 256 352 256 L62 256 Q38 256 38 240 Z" fill="${c.sole}"/>
<path d="M38 222 L374 222 L374 229 L38 229 Z" fill="${c.accent}" fill-opacity=".3"/>
<path d="M46 222 C44 150 52 78 96 62 L168 62 Q176 108 206 120 L250 136 Q300 154 344 172 Q374 186 374 222 Z" fill="${c.upper}"/>
<path d="M96 62 L168 62 L170 76 L94 76 Z" fill="${c.accent}" fill-opacity=".6"/>
<circle cx="122" cy="132" r="14" fill="${c.accent}" fill-opacity=".85"/>
<path d="M58 222 C60 196 80 182 112 178 L112 222 Z" fill="${c.accent}" fill-opacity=".35"/>
<g stroke="${c.lace}" stroke-width="6" stroke-linecap="round"><path d="M164 78 l22 8"/><path d="M168 96 l24 10"/><path d="M180 114 l24 10"/><path d="M204 128 l22 10"/></g>''',
  ShoeShape.boot: (c) =>
      '''
<path d="M40 218 L376 218 L376 240 Q376 262 350 262 L66 262 Q40 262 40 240 Z" fill="${c.sole}"/>
<g fill="${c.mid}"><rect x="60" y="250" width="22" height="12"/><rect x="104" y="250" width="22" height="12"/><rect x="290" y="250" width="22" height="12"/><rect x="334" y="250" width="22" height="12"/></g>
<path d="M50 218 C46 140 54 62 88 46 L176 46 Q182 100 210 118 L262 140 Q316 158 350 176 Q378 190 376 218 Z" fill="${c.upper}"/>
<path d="M50 218 L376 218 L374 206 Q300 200 210 204 L52 204 Z" fill="${c.accent}"/>
<path d="M86 46 L178 46 L178 60 L86 60 Z" fill="${c.accent}"/>
<g fill="${c.lace}"><circle cx="170" cy="72" r="4"/><circle cx="176" cy="92" r="4"/><circle cx="188" cy="110" r="4"/><circle cx="208" cy="124" r="4"/></g>
<g stroke="${c.lace}" stroke-width="4" stroke-linecap="round"><path d="M170 72 l12 16"/><path d="M176 92 l14 16"/><path d="M188 110 l18 12"/></g>''',
  ShoeShape.loafer: (c) =>
      '''
<path d="M40 226 L374 226 L374 238 Q374 252 356 252 L58 252 Q40 252 40 238 Z" fill="${c.sole}"/>
<rect x="54" y="226" width="64" height="26" fill="${c.mid}"/>
<path d="M46 226 C42 192 62 170 104 164 L190 150 Q250 142 300 160 Q362 180 374 226 Z" fill="${c.upper}"/>
<path d="M198 156 Q258 146 300 162 Q330 174 344 196 Q290 186 238 184 Q206 182 198 156 Z" fill="${c.accent}" fill-opacity=".55"/>
<path d="M190 172 L262 176" stroke="${c.lace}" stroke-width="7" stroke-linecap="round"/>
<rect x="216" y="168" width="22" height="12" rx="3" fill="${c.sole}"/>
<path d="M80 200 Q200 196 330 204" stroke="${c.lace}" stroke-width="1.5" fill="none" stroke-dasharray="4 5" stroke-opacity=".7"/>''',
};
