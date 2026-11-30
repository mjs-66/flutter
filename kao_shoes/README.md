# ร้านรองเท้าก้าว (Flutter)

ร้านรองเท้าตัวอย่าง 10 คู่ ทำด้วย Flutter (เว็บ, Android, iOS) ตามแนวทาง
[`docs/guidelines/web-quality-1.md`](../docs/guidelines/web-quality-1.md)

## แนวทางที่ทำแล้ว

| แนวทาง | ทำใน Flutter ยังไง | ไฟล์ |
|---|---|---|
| Skeleton ทรงเดียวกับของจริง | ใช้ grid delegate และความสูงข้อความชุดเดียวกับการ์ดจริง | `lib/screens/shop_page.dart` |
| โชว์ skeleton เมื่อรอเกิน 200ms | `DelayedReveal` (Timer + AnimatedOpacity) | `lib/widgets/skeleton.dart` |
| แสงวิ่ง และปิดเมื่อลดการเคลื่อนไหว | `Shimmer` (ShaderMask) เช็ก `MediaQuery.disableAnimationsOf` | `lib/widgets/skeleton.dart` |
| จองที่ให้รูป | `AspectRatio` รอบรูปทุกใบ | `lib/widgets/shoe_image.dart` |
| รูปเบลอก่อนแล้วค่อยชัด และรูปที่เคยโชว์ขึ้นทันที | สีหลักของรูปเป็นพื้น + ก้อนเบลอ แล้วเฟดเป็นรูปจริง | `lib/widgets/shoe_image.dart` |
| Cache ข้อมูล (stale-while-revalidate) | `shared_preferences` | `lib/data/product_repository.dart` |

ยังไม่ได้ทำ: header `Cache-Control` ของไฟล์รูป ต้องตั้งตอน deploy (ดูหัวข้อ 3 ในแนวทาง)
รูปรองเท้าตอนนี้เป็นภาพวาด SVG (`lib/data/shoe_art.dart`) ไว้แทนรูปถ่ายจริง

## รัน

```sh
flutter pub get
flutter test
flutter run -d chrome
flutter build web --release --no-web-resources-cdn
```

ฟอนต์ IBM Plex Sans Thai ใช้สัญญาอนุญาต SIL OFL (`assets/fonts/OFL.txt`)
