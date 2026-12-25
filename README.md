# flutter_test_app

แอป Flutter ขนาดเล็กที่จำลองหน้า **Spot Copy Trading** (รายชื่อเทรดเดอร์ให้ตาม, ตัวกรอง, และการ์ดข้อมูลเทรดเดอร์) ตามภาพ design ที่ได้รับ ใช้ข้อมูล mock เป็นหลัก ยังไม่เชื่อมต่อ API จริง

## แนวคิดในการออกแบบ

- **ทำให้ UI ตรงกับ design มากที่สุด** สี, ตัวอักษร, radius และ spacing ถูกดึงมาจากค่า design token โดยตรง ไม่ฝังค่าตัวเลขกระจายในโค้ด
- **แยกชั้นตามหน้าที่ (feature-first)** โค้ดทั้งหมดอยู่ใต้ `lib/features/copy_trading/` และแบ่งเป็นชั้นย่อยตามโครงสร้างด้านล่าง
- **Logic อยู่นอก widget** การกรองและการเรียงลำดับเป็น pure Dart จึงทดสอบได้โดยไม่ต้องเปิด UI
- **ข้อมูลไหลทางเดียว** หน้าจอแสดงผลจาก state อย่างเดียว การเปลี่ยนค่าทำผ่าน notifier

## โครงสร้างโปรเจค

```
lib/
├── main.dart                         จุดเริ่มต้นแอป และ ProviderScope
└── features/copy_trading/
    ├── domain/                       โมเดลและกฎทางธุรกิจ (pure Dart, ไม่พึ่ง Flutter)
    │   ├── trader.dart               โมเดลเทรดเดอร์
    │   └── trader_filter.dart        เงื่อนไขการกรอง และ matches()
    ├── data/
    │   └── mock_traders.dart         ข้อมูล mock 18 รายการ (แหล่งข้อมูลชั่วคราว)
    ├── application/                  state management (Riverpod)
    │   ├── trader_filter_notifier.dart
    │   └── trader_providers.dart     providers ที่คำนวณค่าจาก state
    └── presentation/                 UI
        ├── trader_list_page.dart
        ├── copy_trading_theme.dart   design tokens (สี, ตัวอักษร, radius, spacing, ขนาด)
        ├── formatters.dart           จัดรูปแบบตัวเลข USD และเปอร์เซ็นต์
        └── widgets/                  การ์ด, chip, bottom sheet, sparkline
test/                                 unit tests ของ domain, formatter และ provider
assets/fonts/                         ฟอนต์ Inter (OFL license)
```

## State Management

แอปใช้ [Riverpod](https://riverpod.dev) เก็บข้อมูลที่ต้องจำระหว่างใช้งาน (เช่น ตัวกรอง) แบ่งเป็น 3 ส่วน

1. **ค่าที่ยืนยันแล้ว** (`application/trader_filter_notifier.dart`)
   ตัวกรองที่ผู้ใช้กด "ยืนยัน" แล้ว ค่านี้ถูกจำไว้ แม้จะออกจากหน้าไปแล้วกลับมา
2. **ค่าที่คำนวณจากข้อมูลข้างบน** (`application/trader_providers.dart`)
   รายชื่อที่แสดงและตัวเลขบนปุ่มกรอง คำนวณจากค่าข้อ 1 ไม่เก็บแยก
3. **ค่าร่างตอนเปิดหน้าต่างกรอง** (`presentation/widgets/filter_bottom_sheet.dart`)
   ค่าที่เลือกไว้ก่อนกดยืนยัน ถ้ากดยืนยันจะส่งไปข้อ 1 ถ้าปิดเฉยๆ ค่านี้จะหายไป

Provider ที่ใช้

| Provider | ชนิด | หน้าที่ |
| --- | --- | --- |
| `traderFilterProvider` | `NotifierProvider<TraderFilterNotifier, TraderFilter>` | เก็บตัวกรองที่ยืนยันแล้ว (ข้อ 1) |
| `draftTraderFilterProvider` | `NotifierProvider.autoDispose<DraftTraderFilterNotifier, TraderFilter>` | เก็บค่าที่กำลังแก้ใน bottom sheet ก่อนกด Confirm (ข้อ 2) |
| `filteredTradersProvider` | `Provider<List<Trader>>` | รายชื่อเทรดเดอร์ที่ผ่านตัวกรอง เรียงตาม PnL 30 วัน (ข้อ 3) |
| `filterBadgeCountProvider` | `Provider<int>` | จำนวนเทรดเดอร์ที่ผ่านตัวกรอง ใช้แสดงบนปุ่มกรอง (ข้อ 4) |

หลักการออกแบบ

- หน้ารายชื่ออ่านค่าจากข้อ 3 และ 4 เท่านั้น ไม่อ่านค่าร่างของ bottom sheet
- Bottom sheet อ่านและแก้ค่าผ่าน `draftTraderFilterProvider` ทั้งหมด ไม่เก็บ state ใน widget
- ค่าร่างเริ่มจาก `traderFilterProvider` ทุกครั้งที่เปิด sheet และถูกทิ้งเมื่อปิด sheet (autoDispose)
- กด Confirm จึงเขียนค่าร่างไปยัง `traderFilterProvider` ผ่าน `apply`
- ค่าในข้อ 1 ต้องเก็บแบบไม่ถูกลบเมื่อออกจากหน้า จึงไม่ใช้ autoDispose
- แก้ค่าในข้อ 1 ได้ผ่าน `apply` และ `reset` ของ `TraderFilterNotifier` เท่านั้น
- การกรองและการเรียงลำดับอยู่ใน `TraderFilter.matches` (domain) ไม่ได้เขียนใน widget

เหตุผลที่เลือก `NotifierProvider`

- ตัวกรองถูกใช้หลายจุด (หน้ารายชื่อ, ปุ่มกรอง, bottom sheet) จึงควรเป็น global state ไม่ผูกกับ widget tree
- `Notifier` มี method (`apply`, `reset`) ให้ควบคุมการเปลี่ยนค่าได้ที่เดียว ทดสอบได้โดยไม่ต้องเปิด UI
- ไม่ต้องใช้ code generation (`riverpod_generator`) จึงลดขั้นตอน build และ dependency ของโปรเจคเล็กนี้
- ค่าที่คำนวณต่อจากตัวกรองใช้ `Provider` ธรรมดา เพราะไม่มี state ของตัวเอง ทุกครั้งที่ตัวกรองเปลี่ยน Riverpod คำนวณใหม่ให้อัตโนมัติ

## แนวทางการพัฒนา

- **สี, ตัวอักษร, radius, spacing**: ใช้ค่าจาก `CopyTradingColors`, `CopyTradingTextStyles`, `CopyTradingRadius` และ `CopyTradingSpacing` ห้ามใส่เลขหรือรหัสสีตรงใน widget
- **ฟอนต์**: ใช้ Inter ที่ bundle ไว้ใน `assets/fonts/` ไม่ต้องเชื่อมต่ออินเทอร์เน็ตตอนรัน
- **ตรรกะ**: ใส่การคำนวณใน `domain/` หรือ `application/` และเขียน test ไว้ที่ `test/`
- **Null safety และ type**: ห้ามใช้ `dynamic` หรือ `any` และควรใช้ `const` ให้มากที่สุด
- **การตรวจก่อนส่งงาน**

  ```bash
  dart format lib test
  flutter analyze
  flutter test
  ```

- **Hot reload กับการเปลี่ยนโมเดล**: หลังเพิ่มหรือเปลี่ยน field ของโมเดล ให้ใช้ hot restart (`R`) หรือรันแอปใหม่ เพราะ hot reload จะคง object เดิมในหน่วยความจำ

## การรันแอป

ต้องติดตั้ง Flutter และ Xcode ก่อน สำหรับ iOS simulator ระหว่างพัฒนายังไม่ต้องใช้ CocoaPods เพราะยังไม่มี native plugin

```bash
flutter devices                              # ดูรายการอุปกรณ์
flutter run -d <device-id>                   # เช่น iPhone simulator
flutter build ios --simulator --no-codesign  # ตรวจว่า build iOS ผ่าน
```

## ข้อมูลที่ยังไม่สมบูรณ์

ไม่มีข้อจำกัดด้านเวลาที่ทำให้ส่วนใดของโจทย์ไม่สมบูรณ์ ข้อต่อไปนี้ใช้ค่าเริ่มต้นชั่วคราวและรอการยืนยันจากทีม design หรือ product

- ป้ายและทิศทางของ ROI bucket และหัวข้อ section ROI
- ตรรกะของ tag: ปัจจุบันใช้ OR (เทรดเดอร์ที่มี tag ใดก็ได้ใน tag ที่เลือก)
- ความหมายของ badge บนปุ่มกรอง: ปัจจุบันคือจำนวนเทรดเดอร์ที่ผ่านตัวกรอง (แสดงสูงสุด 99+)
- `avatarUrl` ยังไม่ได้แสดงผล ใช้ไอคอนแทน
- ปุ่ม Mock และ Copy ยังไม่มีการทำงาน
- แท็บและการเรียงลำดับเป็นเพียงส่วนแสดงผล ยังไม่เชื่อมกับการกรองจริง

## สถานะปัจจุบัน

- ยังไม่มี API จริง ข้อมูลทั้งหมดมาจาก `data/mock_traders.dart`
- เมื่อเชื่อม API ให้สร้าง repository ใน `data/` และให้ provider ใน `application/` เรียกใช้แทน mock โดยที่ UI ไม่ต้องเปลี่ยน
