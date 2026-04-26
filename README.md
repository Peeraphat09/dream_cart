# 🛒 DreamCart — Shopping Wishlist App

A **Flutter + Supabase** mini project for managing your personal shopping wishlist.  
Add items you dream of buying, track their price and target date, and mark them as purchased!

---

## ✨ Features

| Feature | Detail |
|---|---|
| 📋 **My Wishlist** | Real-time list of all wishlist items via Supabase Stream |
| ➕ **Add to Wishlist** | Add item name, store, price, target date and photo |
| ✏️ **Item Details** | Edit any field or replace the item photo |
| 🗑️ **Remove Item** | Delete with confirmation dialog (also removes image from storage) |
| 🖼️ **Image Upload** | Pick from camera or gallery → uploads to Supabase Storage (`item_images` bucket) |
| 💾 **Supabase Backend** | Full CRUD + realtime updates via `supabase_flutter` |

---

## 📱 Screenshots

> _Run the app on your device, take screenshots, and replace these placeholders._

| Splash | My DreamCart | Add to Wishlist | Item Details |
|:---:|:---:|:---:|:---:|
| ![splash](screenshots/splash.png) | ![list](screenshots/wishlist.png) | ![add](screenshots/add_item.png) | ![detail](screenshots/item_details.png) |

---

## 🗄️ Supabase Setup

### Table: `items`

```sql
create table items (
  id           uuid primary key default gen_random_uuid(),
  name         text not null,
  store_name   text,
  price        numeric default 0,
  is_completed boolean default false,
  target_date  date,
  image_path   text,
  created_at   timestamptz default now()
);
```

### Storage Bucket: `item_images`
- Create a **public** bucket named `item_images` in Supabase Storage.

---

## 🚀 Getting Started

1. **Clone the repo**
   ```bash
   git clone <your-repo-url>
   cd dream_cart
   ```

2. **Add your Supabase credentials** in `lib/config/app_secrets.dart`
   ```dart
   class AppSecrets {
     static const supabaseUrl = 'YOUR_SUPABASE_URL';
     static const supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
   }
   ```

3. **Install dependencies**
   ```bash
   flutter pub get
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

---

## 🛠️ Tech Stack

- **Flutter** 3.x (Dart)
- **Supabase Flutter** — Database & Storage
- **Google Fonts** (Nunito)
- **Image Picker** — Camera & Gallery
- **Material 3** + Deep Orange theme

---

## 📁 Project Structure

```
lib/
├── config/
│   └── app_secrets.dart       # Supabase credentials (gitignored)
├── models/
│   └── item_model.dart        # ItemModel data class
├── services/
│   └── supabase_service.dart  # CRUD + Image upload/delete
└── views/
    ├── splash_screen_ui.dart  # Animated splash screen
    ├── wishlist_view_ui.dart  # Main wishlist (StreamBuilder)
    ├── add_item_ui.dart       # Add new wishlist item
    └── item_details_ui.dart   # Edit / Delete item
```

---

## 👨‍💻 Developer

**Peeraphat** — Southeast Asia University (SAU)  
Mini Project · Flutter Mobile Development · 2026
