# 🛒 DreamCart - Shopping Wishlist

แอปพลิเคชันจัดการรายการสินค้าที่อยากได้ (Mini Project) พัฒนาด้วย Flutter และ Supabase

## ✨ ฟีเจอร์เด่น

- **Live UI Updates:** อัปเดตหน้าจอรายการอัตโนมัติเมื่อมีการเพิ่ม แก้ไข หรือลบข้อมูล (ผ่าน StreamBuilder)
- **Cloud Storage:** รองรับการอัปโหลดรูปภาพสินค้าขึ้น Supabase Storage
- **Full CRUD:** จัดการข้อมูลสินค้าได้ครบถ้วน (เพิ่ม, ดู, แก้ไขสถานะ, ลบ)

## 📱 ภาพหน้าจอ (Screenshots)

| หน้าหลัก (Main List) | เพิ่มสินค้า (Add Item) | แก้ไขข้อมูล (Edit Item) | ฐานข้อมูล (Supabase) |
|:---:|:---:|:---:|:---:|
| ![Main](screenshots/MainList.png) | ![Add](screenshots/AddItem.png) | ![Edit](screenshots/Edit.png) | ![Supabase](screenshots/SupabaseDashboard.png) |

## 🛠 Tech Stack

- **Frontend:** Flutter (Dart)
- **Backend:** Supabase (Database & Storage)
- **Packages:** `supabase_flutter`, `image_picker`, `google_fonts`

## 🗄️ Database Schema (SQL)

ใช้ตาราง `items` ในการจัดเก็บข้อมูล:
\`\`\`sql
create table items (
id uuid primary key default gen_random_uuid(),
name text not null,
store_name text,
price numeric default 0,
is_completed boolean default false,
target_date date,
image_path text,
created_at timestamptz default now()
);
\`\`\`

## 👨‍💻 ผู้พัฒนา

**นายพีระภัทร ขุนรักพรหม** นักศึกษาคณะ DTI มหาวิทยาลัยเอเชียอาคเนย์ (SAU)
_Mini Project งานเดี่ยว - ส่งวันที่ 26 เมษายน 2569_
