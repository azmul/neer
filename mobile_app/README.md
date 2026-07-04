# নীড় (Neer) — Fertility Care App

A privacy-first **fertility-care app for Bangladeshi couples**, built in Flutter from a
provided HTML/CSS design prototype. Fully in Bengali, with **mock data only** (no backend).

> নীড় means *“nest.”* The product promise: confidential, BMDC-registered specialist
> care for both partners — *“on the path to building a family, privately, by your side.”*

---

## ✨ Highlights

- **16 screens**, pixel-faithful to the design, with the full prototype flow wired up.
- **Riverpod** state management, business logic kept out of the UI.
- **go_router** navigation with a persistent 5-tab bottom-nav shell + full-screen flows.
- **Centralized theme** (colors, typography, spacing, radius, shadows) — change once, applies everywhere.
- **Simulated API** (`NeerRepository`) with artificial latency so real loading states are exercised.
- **Animations**: page transitions, button tap-scale, staggered list entrance, themed loaders, live call waveform + clock, animated quiz progress.
- Bengali typography via **google_fonts** (*Tiro Bangla* display + *Hind Siliguri* body) and a Bengali-numeral helper.

---

## 🏗 Architecture

```
lib/
├─ main.dart                  # ProviderScope + system UI
├─ app.dart                   # MaterialApp.router (theme + go_router)
├─ core/
│  ├─ theme/                  # app_colors / typography / spacing / radius / shadows / theme (+ barrel)
│  ├─ constants/              # app_strings (shared Bengali copy)
│  ├─ router/                 # app_router (go_router) + route_names (path constants)
│  └─ utils/                  # bengali_numbers (Bn) + page_transitions
├─ models/                    # one immutable model per concept (+ models barrel)
├─ data/
│  ├─ mock/                   # one dataset per feature, ported from the prototype content
│  └─ services/               # neer_repository — simulated backend (Future + delay)
├─ providers/                 # data_providers (FutureProviders) + quiz / booking / tests / chat notifiers
├─ widgets/                   # reusable design-system widgets (+ widgets barrel)
└─ screens/                   # 16 feature-foldered screens + shell/main_shell
```

**Why this shape:** UI (`screens`, `widgets`) never touches data directly — it reads
Riverpod providers, which read the `NeerRepository`. Swapping the mock repository for a
real HTTP/GraphQL client later requires **no screen changes**.

### State management
| Provider | Type | Responsibility |
|---|---|---|
| `repositoryProvider` | `Provider` | the (mock) backend |
| `doctorsProvider`, `slotsProvider`, `packagesProvider`, `journeyProvider`, `reportsProvider`, `articlesProvider`, `clinicsProvider`, `prescriptionProvider`, `profileProvider`, `testsListProvider` | `FutureProvider` | read-only async data |
| `quizProvider` | `NotifierProvider` | 6-step quiz index + answers + progress |
| `bookingProvider` | `NotifierProvider` | selected doctor + slot |
| `testsProvider` | `NotifierProvider` | test multi-select + home collection + total |
| `chatProvider` | `NotifierProvider` | chat thread + simulated replies |

### Navigation
- **Full-screen (no tab bar):** Welcome → Quiz → Result, plus Call / Article / Partner overlays.
- **Bottom-nav shell (5 tabs):** Journey · Book · Support · Reports · Profile (`StatefulShellRoute.indexedStack`).
- Secondary screens that keep the tab bar (Subscribe, Tests, Prescription, Referral, Learn) are nested under the Journey branch.

---

## 📱 Screens

Welcome · Screening Quiz (6 steps) · Plan Preview · Journey Dashboard · Packages ·
Consultation Booking · In-Call · Care Chat · Reports · Learn · Article Reader ·
Test Booking · Digital Prescription · Verified Clinics (Referral) · Partner Invite · Profile & Settings.

---

## 🚀 Getting started

> Requires the Flutter SDK (3.22+) with Dart 3.4+. This repo ships source only — the
> platform runner folders are created on first build by `flutter create`.

```bash
# 1) From the project root, generate the platform folders (android/ios/web/…)
flutter create .

# 2) Fetch dependencies
flutter pub get

# 3) Run (a device/emulator or `-d chrome`)
flutter run
```

**First launch fetches the Bengali fonts** (Tiro Bangla, Hind Siliguri) via `google_fonts`,
so an internet connection is needed once; they’re cached afterward. To bundle them offline
instead, drop the `.ttf` files under `assets/fonts/`, declare them in `pubspec.yaml`, and
swap the `GoogleFonts.*` calls in `lib/core/theme/app_typography.dart`.

```bash
flutter analyze   # static checks
flutter test      # widget tests
```

---

## 🎨 Design tokens (from the prototype)

| Token | Value | Token | Value |
|---|---|---|---|
| pine (primary) | `#1F4D42` | apricot (accent) | `#EE9F6F` |
| pine-deep | `#163A32` | apricot-soft | `#F8E2D2` |
| sage | `#7BA693` | cream (bg) | `#FBF7F0` |
| sage-soft | `#D9E7DF` | ink / ink-soft | `#1A2421` / `#5A6B63` |

All tokens live in `lib/core/theme/`. Edit there to restyle the whole app.

> **Note:** This is a UI prototype with mock data — no real medical advice, payments, or PII.
