# Abel Techsoft Machine Test — Product Explorer

A responsive Flutter mobile application for browsing products and viewing detailed product information using the [DummyJSON Products API](https://dummyjson.com/docs/products).

---

## Screenshots

| Splash Screen | Product Listing | Product Details |
| :---: | :---: | :---: |
| <img src="screenshots/splash.png" alt="Splash Screen" width="240"/> | <img src="screenshots/list.png" alt="Product Listing" width="240"/> | <img src="screenshots/details.png" alt="Product Details" width="240"/> |

---

## Features

- **Animated Brand Splash Screen**: Minimalist launch experience featuring the Abel Techsoft geometric mark with a 3D horizontal spin and smooth transition into the catalogue.
- **Product Listing**:
  - Fetches paginated products from the DummyJSON API (`limit=20` per page with infinite scroll).
  - Displays product thumbnail, title, brand, category badge, price, original strikethrough price, discount badge, and rating.
  - Real-time search bar and horizontal category filter chips.
  - Shimmering skeleton cards for initial load, custom 3D spinning logo pull-to-refresh, and empty/error states with retry recovery.
- **Product Details**:
  - Swipeable image gallery with `Hero` transition, animated page indicator dots, and page counter.
  - Full description, discount & stock status badges, pricing breakdown, and structured specifications (`Brand`, `Category`, `Stock`, `Availability`, `Warranty`, `Shipping`, `Returns`, `Minimum order`, `SKU`).
- **Offline Support (Optional Enhancement)**:
  - Caches fetched products via `shared_preferences` and product images via `cached_network_image`.
  - Automatically falls back to cached products with an offline status banner when the network is unavailable.
- **Responsive Layout**:
  - Adapts cleanly across small phones, standard portrait, and landscape/tablet orientations (multi-column product grid and 2-pane split detail view in landscape).

---

## Setup Instructions

### Prerequisites
- Flutter SDK `3.24` or later (Dart `^3.5.0`)
- Android Studio / Xcode or a connected device/emulator

### Run Locally

```bash
git clone <repository-url>
cd product_explorer
flutter pub get
flutter run
```

---

## Running Tests & Static Analysis

All automated tests run **without depending on live API availability** by using `MockClient` (`package:http/testing.dart`) and in-memory `SharedPreferences`:

```bash
# Run unit and widget tests
flutter test

# Run static analysis
flutter analyze
```

### Test Coverage
- **Controller Unit Tests** (`test/controller_test.dart`):
  - Fetching products and handling empty catalogues
  - Error state when offline with no cache
  - Offline fallback to cached products
  - Pagination (`loadMore`) and recovery from failed page loads
  - Search query and category filtering
- **Widget Tests** (`test/widget_test.dart`):
  - Animated splash screen transition to product listing
  - Error recovery via Retry, live search filtering, and smooth push/pop navigation to Product Details
  - Responsive layout verification on small phone (`320×568`) and landscape (`800×400`) viewports

---

## Architecture Overview (MVC + Provider)

```text
lib/
  main.dart                       App entry point & Provider setup
  models/
    product_model.dart            JSON parsing & optional specification fields
  services/
    product_service.dart          DummyJSON REST API client
    cache_service.dart            Local JSON persistence via SharedPreferences
  controllers/
    product_controller.dart       ChangeNotifier state, pagination, search/filter & offline fallback
  views/
    splash_view.dart              Animated Abel Techsoft splash screen
    product_list_view.dart        Responsive listing/grid, search, filters & pull-to-refresh
    product_detail_view.dart      Responsive detail view with image gallery & specifications
  widgets/
    abel_logo_mark.dart           Vector CustomPainter for the Abel Techsoft mark
    custom_loader.dart            3D spinning logo loader & shimmer skeleton cards
    product_card.dart             Reusable product list/grid card
    product_image.dart            Cached network image with custom loader & fallback
    rating_label.dart             Styled rating pill
    state_message.dart            Reusable empty/error state with retry action
  utils/
    app_theme.dart                Material 3 theme & brand color tokens
```

### Key Design Decisions
- **Single-Request Details**: The DummyJSON `/products` list endpoint already includes all detail fields (`description`, `images`, `warrantyInformation`, `shippingInformation`, `returnPolicy`, etc.), so opening Product Details requires no extra network call and works offline immediately.
- **Caching Trade-off**: `shared_preferences` provides lightweight, zero-setup persistence suited for a catalogue of this size. For significantly larger datasets or relational queries, migrating `CacheService` to SQLite/Drift is straightforward without changing controllers or views.
