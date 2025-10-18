# GhorerBazar Clone

A Flutter e‑commerce sample app with authentication, product browsing, search, cart, checkout, and profile management — styled with Material 3 and Google Fonts and backed by Supabase.
Data were scraped using python from _ghorerbazar.com_.
## ✨ Features

- Auth with session persistence (secure storage + SharedPreferences fallback)
- Material 3 theming with Google Fonts 

# GhorerBazar Clone

- **Cart:** quantity controls, total, and checkout button with badge on app bar/cart icon
- **Checkout:** review items, delivery address form, COD selection, order creation
- **Profile:** read-only vs edit mode, save updates with toasts
- Supabase Postgres schema (collections, products, orders, order_items)
  | ![Home](screenshots/home.png) | ![AllProducts](screenshots/all_products.png) | |
  | ![Search](screenshots/search.png) | ![Cart](screenshots/cart.png) | |

## 🏗️ Tech stack

- Flutter (Material 3)
- Riverpod (state management)
- go_router (navigation)
- Supabase (auth + Postgres)
- flutter_secure_storage, shared_preferences (session persistence)
- Google Fonts

## 📂 Project structure (high level)

- `home/` banner, collections chips, search overlay, product grid/cards
- `products/` All Products page with filters and sorting
- `cart/` cart state and page
- `profile/` profile repository/provider/page
- `screenshots/` app screenshots used in this README

## ⚙️ Setup

1. Prereqs

- Flutter SDK installed and configured
- A Supabase project (URL + anon key)

- Create a `.env` file at repository root (already included as an asset in `pubspec.yaml`). Example:

```bash
SUPABASE_URL=https://YOUR-PROJECT.supabase.co

1. Install dependencies and run

flutter pub get
flutter run
```

Optionally specify a device:

```bash
flutter run -d chrome
flutter run -d android
flutter run -d ios
```

## 🗃️ Database schema (summary)

- `collections(id, name)`
- `products(id, name, price, image_url, collection_id, date_added)`
- `orders(id, user_id, delivery_name, delivery_phone, delivery_address, delivery_city, delivery_zip_code, payment_method, order_status, created_at)`
- `order_items(id, order_id, product_id, quantity, unit_price)`

