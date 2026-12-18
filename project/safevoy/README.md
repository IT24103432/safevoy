# 🛡️ SafeVoy — Travel Safely in Brazil

> **Real-Time Safety & Fair Price Intelligence for Travelers in Brazil**

SafeVoy is a modern Flutter mobile and web application designed to help international travelers navigate Brazil safely. Combining real-time community incident reporting, fair price detection, vendor trust verification, and Portuguese-English language support, SafeVoy acts as a digital safety companion for tourists—starting with **Rio de Janeiro** (Copacabana, Ipanema, and Lapa).

---

## 🌟 Key Features

* 📍 **Scam Hotspot Mapping & Reporting:** Interactive, real-time safety map highlighting reported scam zones, active alerts, and community-verified incident reports.
* 🛍️ **Vendor Trust Profiles:** Detailed profiles of local vendors featuring verified community ratings, local feedback, and scam-free safety badges.
* 💰 **Fair Price Intelligence:** Category-based fair price ranges (in BRL R\$) to protect travelers from overcharging ("tourist tax").
* 🗣️ **Real-Time Translation:** English ↔ Portuguese translation service tuned for local Brazilian markets and daily travel scenarios.
* 📚 **Market Etiquette & Intel:** Local cultural tips, market etiquette guides (e.g., asking for a *"Chorinho"*), and emergency guidance.
* 🎨 **Modern Dark UI:** Tailored high-contrast dark theme with vibrant accents optimized for daylight and night readability.

---

## 🛠️ Tech Stack

| Component | Technology | Description |
| :--- | :--- | :--- |
| **Frontend Framework** | [Flutter](https://flutter.dev/) (Dart) | Cross-platform framework targeting Web, iOS, and Android |
| **Database & API** | [Supabase](https://supabase.io/) (PostgreSQL) | Managed database, real-time subscriptions, and REST API |
| **Authentication** | Supabase Auth | User sign-in, registration, password reset, and session management |
| **External APIs** | Google Maps SDK, Google Speech-to-Text, Google Translate | Mapping, voice recognition, and real-time translation |
| **Design System** | Custom Vanilla Flutter Theme | Dark theme (`#0D110D` background, `#FBBF24` yellow, `#4ADE80` green) |

---

## 📁 Project Architecture & File Structure

```text
safevoy/
├── assets/                       # Image assets and icons
├── lib/
│   ├── main.dart                 # Application entry point & Supabase initialization
│   ├── models/                   # Data models
│   │   ├── vendor.dart           # Vendor model class & JSON deserializers
│   │   ├── price_data.dart       # Fair price range model
│   │   ├── scam_hotspot.dart     # Safety incident & hotspot model
│   │   └── alert_comment.dart    # Community comments model
│   ├── services/
│   │   └── supabase_service.dart # Service layer encapsulating Supabase queries
│   ├── theme/
│   │   └── app_theme.dart        # Global design tokens (AppColors, styles)
│   ├── widgets/
│   │   └── bottom_nav.dart       # Reusable navigation components
│   └── screens/                  # Application screens
│       ├── login_screen.dart     # User authentication & welcome screen
│       ├── home_entry_screen.dart# Onboarding & feature highlight screen
│       ├── main_shell.dart       # Main bottom navigation container (5 tabs)
│       ├── home_screen.dart      # Overview dashboard & quick actions
│       ├── map_screen.dart       # Interactive Rio scam map & hotspot reports
│       ├── vendor_profile_screen.dart # Detailed vendor profile & report modal
│       └── translation_screen.dart   # Live translation & price alert checks
├── pubspec.yaml                  # Project dependencies & asset configuration
└── README.md                     # Project documentation
```

---

## 📊 Database Schema (Supabase)

SafeVoy relies on a PostgreSQL schema hosted on Supabase:

* **`vendors`**: `id`, `name`, `city`, `category`, `latitude`, `longitude`, `average_rating`, `total_reviews`, `is_trusted`
* **`scam_hotspots`**: `id`, `name`, `description`, `severity_level` (`low`, `medium`, `high`), `city`, `latitude`, `longitude`, `verified`
* **`price_data`**: `id`, `category`, `item_name`, `city`, `min_fair_price`, `max_fair_price`, `currency` (`BRL`)
* **`users`**: `id`, `name`, `email`, `home_country`, `created_at`
* **`alert_comments`**: `id`, `alert_id`, `author`, `text`, `created_at`

---

## 🚀 Getting Started

### Prerequisites

* [Flutter SDK](https://docs.flutter.dev/get-started/install) (v3.12.0 or higher)
* [Google Chrome](https://www.google.com/chrome/) (for Web testing)

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/your-username/safevoy.git
   cd safevoy/project/safevoy
   ```

2. **Install Flutter dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run on Chrome (Web):**
   ```bash
   flutter run -d chrome
   ```

---

## 🗺️ Product Roadmap

- [x] **Phase 1 — Core UI & Navigation:** 6 core screens, bottom navigation shell, and dark theme design system.
- [x] **Phase 2 — Supabase Data Integration:** Real-time fetching of Rio scam hotspots, vendor data, and community scam reporting.
- [x] **Phase 3 — Auth Integration:** Complete Supabase user authentication flow (sign-in, sign-up, password reset, and profile sync).
- [ ] **Phase 4 — Translation & Price Scanner:** Live price parsing from translated conversations with automated overcharge alerts.
- [ ] **Phase 5 — Passive Learning Module:** Interactive phrase flashcards and streak tracking.
- [ ] **Phase 6 — Google Maps SDK:** Live GPS positioning, turn-by-turn safe routing, and custom interactive map pins.

---

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.
