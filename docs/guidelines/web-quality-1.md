# แนวทาง: ทำเว็บให้มีคุณภาพ #1 — เว็บโหลดช้า แต่ไม่ต้องดูช้า

> **สถานะ: แนวทางอ้างอิงเท่านั้น (ยังไม่ลงมือทำ)**
> ที่มา: คู่มือแจกฟรี keaykub.dev EP.52 (พ.ย. 2026), "web-quality-1"

3 เทคนิคโหลดรูปที่ AI มักไม่ทำให้: **skeleton · จองที่ให้รูป · cache รูป** พร้อมวิธีเช็กว่าได้ผลจริง

## ผลที่คาดหวัง (วัดจากจอมือถือ 390px เน็ตช้าเท่ากัน)

| | แบบปกติ | แบบมีคุณภาพ |
|---|---|---|
| ระหว่างรอ | จอว่าง + วงกลมหมุน | โครงหน้าทรงเดียวกับของจริง |
| หน้ากระโดด (CLS) | 0.239 (เกินเกณฑ์ 0.1) | 0 |
| เข้าเว็บรอบสอง | ช้าเท่าเดิม · cache 0/18 | รูปครบใน 0.18 วิ · cache 18/18 |

---

## 1. Skeleton

วงกลมหมุนบอกแค่ว่า "รอไปก่อน" แต่ skeleton วาดโครงหน้าขึ้นมาทันที คนเห็นว่าจะได้รูปกี่รูป อยู่ตรงไหน จึงรู้สึกว่าเว็บเร็วกว่าจริง

1. **รูปทรงต้องตรงกับของจริง** — สูงเท่ารูปจริง มีบรรทัดชื่อ ระยะห่างเท่ากัน ไม่ใช่กล่องเทาก้อนเดียว ไม่งั้นพอข้อมูลมาหน้าจะกระโดดอยู่ดี
2. **รอเกิน 0.2 วิ ค่อยโชว์** — ถ้าข้อมูลมาเร็ว skeleton จะแว้บแล้วหาย ดูเหมือนจอกะพริบ แย่กว่าไม่มี
3. **แสงวิ่งเบาๆ พอ** — สีอ่อนกว่าพื้นหลังนิดเดียว และปิดอนิเมชันเมื่อผู้ใช้ตั้ง `prefers-reduced-motion`

```css
/* แสงวิ่ง */
.skeleton { position: relative; overflow: hidden; background: #e6e0d6; }
.skeleton::after {
  content: ''; position: absolute; inset: 0;
  background: linear-gradient(90deg, transparent, rgb(255 255 255 / .7), transparent);
  animation: shimmer 1.4s ease-in-out infinite;
}
@keyframes shimmer { from { transform: translateX(-100%) } to { transform: translateX(100%) } }

/* โผล่หลัง 0.2 วิ: โหลดไวจะไม่เห็นเลย */
.appear-late { opacity: 0; animation: appear .25s ease-out .2s forwards; }
@keyframes appear { to { opacity: 1 } }

@media (prefers-reduced-motion: reduce) { .skeleton::after { animation: none } }
```

```jsx
const RATIOS = [0.8, 1.5, 0.75, 1, 1.5, 0.8] // สัดส่วนรูปที่เจอบ่อยในหน้านี้

{data ? <Gallery items={data} /> : (
  <div className="appear-late columns-2 gap-3">
    {RATIOS.map((r, i) => (
      <div key={i} className="mb-3">
        <div className="skeleton rounded-2xl" style={{ aspectRatio: r }} />
        <div className="skeleton mt-2 h-3.5 w-3/5 rounded" />
      </div>
    ))}
  </div>
)}
```

## 2. จองที่ให้รูป

รูปที่ไม่บอกขนาด เบราว์เซอร์ไม่รู้ว่าจะสูงเท่าไหร่ จึงวางเป็น 0 ไว้ก่อน พอรูปมาถึงก็ดันของข้างล่างลงไป (ค่า CLS ที่ Google ใช้วัด ควรต่ำกว่า **0.1**)

- ทุกรูปต้องมี `width`/`height` หรือ `aspect-ratio` ตั้งแต่ก่อนรูปโหลด
- ถ้าข้อมูลมาจาก API ให้ส่งความกว้าง/ความสูงของรูปมาด้วย
- รูปเหนือขอบจอใส่ `fetchpriority="high"` รูปใต้จอใส่ `loading="lazy"`

```html
<img src="photo.jpg">  <!-- ไม่มีขนาด = กระโดด -->

<img src="photo.jpg" width="900" height="1200" style="width:100%; height:auto">
```

```css
/* หรือกล่องครอบด้วย aspect-ratio */
.frame { aspect-ratio: 900 / 1200; }
.frame img { width: 100%; height: 100%; object-fit: cover; }
```

### รูปเบลอก่อน แล้วค่อยชัด (LQIP)

ย่อรูปเหลือกว้าง ~20px ฝังเป็น base64 ในข้อมูล (ไม่ถึง 1KB) แล้วขยายเต็มกรอบพร้อมเบลอ แล้วเฟดเป็นรูปจริงตอนโหลดเสร็จ — **ถ้ารูปมาจาก cache ให้ขึ้นทันทีไม่ต้องเฟด**

```jsx
<div className="frame relative overflow-hidden">
  <img src={item.lqip} aria-hidden className="absolute inset-0 scale-110 blur-xl" />
  <img src={item.src} width={item.w} height={item.h} decoding="async"
       onLoad={() => setLoaded(true)}
       className={loaded ? "opacity-100 blur-0" : "opacity-0 blur-md"}
       style={{ transition: "opacity .5s, filter .5s" }} />
</div>
```

ทำ LQIP:
- ffmpeg: `ffmpeg -i photo.jpg -vf scale=20:-2 tiny.jpg` แล้วแปลงเป็น base64
- Next.js: `<Image placeholder="blur">` ทำให้เอง · Cloudinary / imgix ขอรูปกว้าง 20px ได้จาก URL
- ง่ายสุด: ใช้สีหลักของรูปเป็นพื้นแทน ก็ดีกว่ากล่องขาว

## 3. Cache รูป

ตั้ง header ให้เก็บรูปได้ 1 ปี แล้ว **เปลี่ยนชื่อไฟล์ทุกครั้งที่เปลี่ยนรูป** คนจะได้รูปใหม่ทันที ส่วนรูปเดิมขึ้นจาก cache ในเสี้ยววินาที

```
Cache-Control: public, max-age=31536000, immutable
```

**Vercel · `vercel.json`**
```json
{
  "headers": [{
    "source": "/images/(.*)",
    "headers": [{ "key": "Cache-Control",
                  "value": "public, max-age=31536000, immutable" }]
  }]
}
```

**Netlify / Cloudflare Pages · `_headers`** (วางในโฟลเดอร์ที่ deploy เช่น `public/`)
```
/images/*
  Cache-Control: public, max-age=31536000, immutable
```

**Nginx**
```nginx
location /images/ {
    add_header Cache-Control "public, max-age=31536000, immutable";
}
```

ใส่เวอร์ชันในชื่อไฟล์:
- Vite / Next.js: รูปที่ `import` ในโค้ดได้ชื่อแบบ `photo.a1b2c3.jpg` ให้เองอยู่แล้ว
- รูปใน `public/` หรือจาก CMS: ต่อท้าย `?v=` ด้วย hash หรือวันที่อัปโหลด
- **ห้ามตั้ง cache ยาวให้ไฟล์ HTML** ไม่งั้นคนจะไม่เห็นเว็บเวอร์ชันใหม่

แถม — cache ข้อมูลด้วย: เก็บข้อมูลล่าสุดใน `localStorage` เปิดเว็บรอบหน้าโชว์ของเดิมทันที แล้วค่อยโหลดของใหม่มาแทน (stale-while-revalidate) รอบสองจึงไม่ต้องโชว์ skeleton

---

## Prompt สั่ง AI (ฉบับเต็ม)

แก้ส่วนใน `[ ]` ให้ตรงกับโปรเจกต์ก่อนใช้

```text
ช่วยปรับหน้า [หน้ารวมสินค้า / แกลเลอรี / หน้าบทความ] ให้โหลดรูปแล้วดูเร็วและไม่กระโดด

1) Skeleton
- ระหว่างรอข้อมูล ให้โชว์ skeleton ที่รูปทรงตรงกับ layout จริง (ขนาดรูป บรรทัดชื่อ ระยะห่างเท่าของจริง) ไม่ใช้วงกลมหมุน
- โชว์ skeleton เฉพาะตอนรอเกิน 200ms (ใช้ animation-delay หรือ timer) ถ้าโหลดไวไม่ต้องโชว์ จะได้ไม่กะพริบ
- มีแสงวิ่งเบาๆ และปิดอนิเมชันเมื่อผู้ใช้ตั้ง prefers-reduced-motion

2) จองที่ให้รูป
- ทุกรูปต้องมี width/height หรือ aspect-ratio ตั้งแต่ก่อนรูปโหลด ให้ค่า CLS ต่ำกว่า 0.1
- ถ้าข้อมูลมาจาก API ให้ส่งความกว้างความสูงของรูปมาด้วย
- โชว์รูปเบลอขนาดเล็ก (LQIP ราว 20px ฝังเป็น base64 หรือสีหลักของรูป) แล้วค่อยเฟดเป็นรูปจริงตอนโหลดเสร็จ ถ้ารูปมาจาก cache ให้ขึ้นทันทีไม่ต้องเฟด
- รูปที่อยู่เหนือขอบจอใส่ fetchpriority="high" รูปที่อยู่ใต้จอใส่ loading="lazy"

3) Cache รูป
- ตั้ง header ให้ไฟล์รูป: Cache-Control: public, max-age=31536000, immutable
- ใส่เวอร์ชันหรือ hash ในชื่อไฟล์หรือลิงก์รูป (เช่น photo.a1b2c3.jpg หรือ photo.jpg?v=a1b2c3) เปลี่ยนรูปเมื่อไหร่เวอร์ชันต้องเปลี่ยนตาม
- ไฟล์ HTML ห้าม cache ยาว
- โปรเจกต์นี้ deploy บน [Vercel / Netlify / Cloudflare Pages / Nginx] ให้ตั้ง header ในไฟล์ config ที่ถูกต้องของที่นั้น

เสร็จแล้วบอกฉันว่าแก้ไฟล์ไหนบ้าง และวิธีเช็กใน Chrome DevTools ว่ารูปมาจาก cache จริง
```

สั่งต่อในแชตเดิมได้:
- "skeleton ยังสูงไม่เท่าของจริง ตอนข้อมูลมาแล้วหน้าขยับ ปรับให้ตรงทุก breakpoint"
- "รัน Lighthouse โหมดมือถือ แล้วบอกค่า CLS กับ LCP ก่อนและหลังแก้"
- "ทำแกลเลอรีให้กดรูปแล้วขยายเต็มจอแบบรูปบินออกมา ลากลงเพื่อปิด"

---

## เช็กเองว่าได้ผลจริง

- **จำลองเน็ตช้า:** Chrome → F12 → แท็บ Network → เปลี่ยน No throttling เป็น **Slow 4G** → รีเฟรช ดูว่าเห็น skeleton ไหม หน้ากระโดดไหม
- **วัด CLS:** แท็บ Lighthouse → Mobile → Analyze → Cumulative Layout Shift ต้อง < 0.1 · หรือแท็บ Performance อัดแล้วรีเฟรช ดูแถบสีม่วงตรงที่หน้าขยับ
- **เช็ก cache:** แท็บ Network **ไม่ติ๊ก** Disable cache → รีเฟรชรอบสอง → คอลัมน์ Size ของรูปต้องเป็น `(memory cache)` หรือ `(disk cache)` → คลิกรูปดูแท็บ Headers ต้องเห็น Cache-Control ที่ตั้งไว้

### เช็กลิสต์ก่อนบอกว่าเสร็จ (อย่าเชื่อ AI ว่า "เสร็จแล้ว" ทันที)

- [ ] ระหว่างรอ เห็นโครงหน้า ไม่ใช่จอว่างหรือวงกลมหมุน
- [ ] ตอนข้อมูลมา ไม่มีอะไรขยับ (skeleton ตรงกับของจริง)
- [ ] รีเฟรชบนเน็ตเร็ว ไม่เห็น skeleton แว้บ
- [ ] ทุกรูปมี width/height หรือ aspect-ratio · CLS ต่ำกว่า 0.1
- [ ] รูปขึ้นเบลอก่อนแล้วค่อยชัด รูปที่มาจาก cache ขึ้นทันที
- [ ] เข้ารอบสอง รูปมาจาก cache · HTML ไม่ได้ cache ยาว
- [ ] เปลี่ยนรูปแล้ว ลิงก์รูปเปลี่ยนตาม (คนเห็นรูปใหม่)

> หมายเหตุจากต้นฉบับ: แกลเลอรีกดแล้วรูปบินขยาย/ลากลงเพื่อปิด ในคลิปคือ "Shared Element Gallery" จาก 21st.dev แล้วเติม skeleton กับรูปเบลอตามหัวข้อ 1–2
