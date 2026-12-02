# Bazario - Multi-Vendor E-Commerce Platform

**Bazario** is a full-stack multi-vendor e-commerce platform built with **Flutter**, **Riverpod**, and **Supabase**. It includes a **Marketplace App** (for Customers & Sellers) and a dedicated **Admin Control Portal** (for Super Admins), backed by a PostgreSQL database with Row-Level Security (RLS).

---

## Project Structure

```text
Bazario/
├── marketplace_app/          # Customer & Seller Flutter application
├── admin_app/                # Super Admin Control Portal (Flutter)
├── supabase_schema.sql       # Complete Supabase database & storage schema
├── supabase_rls_policies.sql # Row-Level Security (RLS) policies
├── run_marketplace_app.bat   # Windows launcher for Marketplace App
└── run_admin_app.bat         # Windows launcher for Admin App
```

---

## Features

### Marketplace App (`marketplace_app`)
- **Authentication**: User sign-up, login, and role-based access (`customer` / `seller`).
- **Customer Experience**:
  - Home feed with banners, categories, and featured products
  - Product search, filtering, and detailed product views
  - Shopping cart and wishlist management
  - Checkout flow with shipping address management, coupons, and order placement
  - Order tracking and history
  - Customer chat and profile management
- **Seller Dashboard**:
  - Seller analytics dashboard
  - Add, edit, and manage products
  - View and process incoming orders
- **Theming**: Light and dark mode support.

### Admin App (`admin_app`)
- **Dashboard & Analytics**: Platform overview with interactive charts (`fl_chart`) and data tables (`data_table_2`).
- **Seller Management**: Review and verify sellers.
- **Product & Category Management**: Manage product listings and store categories.
- **Order Management**: Monitor and manage orders across the platform.
- **Banner Management**: Create and toggle promotional home banners.

### Backend (`Supabase`)
- PostgreSQL schema for `profiles`, `categories`, `banners`, `products`, `cart_items`, `orders`, and related tables (`supabase_schema.sql`).
- Comprehensive Row-Level Security policies (`supabase_rls_policies.sql`).

---

## Tech Stack

- **Frontend**: Flutter (Dart), Material Design
- **State Management**: Flutter Riverpod (`flutter_riverpod`, `riverpod_annotation`)
- **Navigation**: GoRouter (`go_router`)
- **Backend & Auth**: Supabase (`supabase_flutter`)
- **UI & Utilities**: Google Fonts, Cached Network Image, Shimmer, Lottie, Flutter Animate, FL Chart, DataTable2

---

## Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart SDK `^3.10.8`)
- A [Supabase](https://supabase.com/) project
- Android Studio / VS Code / Xcode (depending on your target platform)

### 1. Database Setup (Supabase)
1. Create a new project in Supabase.
2. Open the **SQL Editor** in your Supabase dashboard.
3. Run `supabase_schema.sql` to create all tables and constraints.
4. Run `supabase_rls_policies.sql` to configure Row-Level Security policies.

### 2. Configure Environment Variables
In `marketplace_app/`, copy `.env.example` to `.env` and fill in your Supabase credentials:

```env
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-supabase-anon-key
APP_ENV=development
API_TIMEOUT_SECONDS=30
```

For `admin_app/`, update your Supabase URL and anon key in `admin_app/lib/core/constants/admin_constants.dart`.

### 3. Run the Apps

#### Marketplace App
```bash
cd marketplace_app
flutter pub get
flutter run
```
Or on Windows, double-click `run_marketplace_app.bat`.

#### Admin App
```bash
cd admin_app
flutter pub get
flutter run
```
Or on Windows, double-click `run_admin_app.bat`.

---

## Author

**Ariful Islam**
- GitHub: [@Ariful-Islam010](https://github.com/Ariful-Islam010)
