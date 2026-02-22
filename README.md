# Conceps Hub — Premium Gaming Discovery Platform

A Flutter mobile application built as a technical assignment demonstrating clean architecture, RESTful API integration, Firebase backend, BLoC state management, and premium UI/UX design.

---

## 📱 Screenshots

> Splash → Onboarding → Login/Register → OTP → Dashboard → Game Details → Profile → Notifications

---

## 🚀 Setup Instructions

### Prerequisites
- Flutter SDK `^3.11.0`
- Dart SDK `^3.11.0`
- Android Studio or VS Code with Flutter plugin
- A Firebase project with:
  - Phone Authentication enabled
  - Cloud Firestore enabled
  - Firebase Cloud Messaging (FCM) enabled
  - Android & iOS apps registered

### Installation

```bash
# 1. Clone the repository
git clone <repository-url>
cd conceps

# 2. Install dependencies
flutter pub get

# 3. Configure Firebase
# Place your google-services.json in android/app/
# Place your GoogleService-Info.plist in ios/Runner/

# 4. Run the app
flutter run
```

### Build for Release

```bash
# Android APK
flutter build apk --release

# Android App Bundle (for Play Store)
flutter build appbundle --release

# iOS (requires macOS + Xcode)
flutter build ios --release
```

---

## 🏗️ Architecture

This project follows **Flutter Clean Architecture** with **BLoC Pattern**:

```
lib/
└── src/
    ├── apps/           # App-wide config (routes, theme, color palette)
    ├── splash/         # Splash screen (4-stage animated loading)
    ├── onboarding/     # 4-page onboarding carousel
    ├── auth/           # Authentication (Login, Register, OTP)
    │   ├── bloc/       # AuthBloc, AuthEvent, AuthState
    │   ├── repo/       # AuthRepo (Firebase Phone Auth)
    │   └── view/       # LoginView, RegisterView, OtpView
    ├── home/           # Dashboard / Home screen
    │   ├── bloc/       # HomeBloc, HomeEvent, HomeState
    │   ├── repo/       # HomeRepo (API + Firestore favorites)
    │   └── view/       # HomeView
    ├── game/           # Individual game details
    │   ├── repo/       # GameRepo
    │   └── view/       # GameView
    ├── profile/        # User profile management
    │   └── view/       # ProfileView
    ├── notification/   # Push notification feed
    │   └── view/       # NotificationsView
    └── common/         # Shared utilities
        ├── constants/  # API endpoints
        ├── model/      # Data models (json_serializable)
        ├── repo/       # ApiRepository (Dio)
        ├── services/   # FirestoreService, BatteryService, DioInterceptor
        └── widgets/    # GameCard, FavoriteButton, LoadingSkeleton, etc.
```

### Architectural Layers
| Layer | Responsibility |
|---|---|
| **View** | UI rendering, user interaction |
| **BLoC** | Business logic, state management |
| **Repo** | Data access (API / Firebase) |
| **Model** | Data models with JSON serialization |
| **Services** | Platform-specific utilities |

---

## 🛠️ Third-Party Services & Packages

### Backend
| Service | Usage |
|---|---|
| **Firebase Auth** | Phone number OTP authentication |
| **Cloud Firestore** | User profiles, favorites storage |
| **Firebase Messaging** | Push notifications (FCM) |
| **Firebase Analytics** | Screen tracking via GoRouter observer |

### API Integration
| Service | Usage |
|---|---|
| **FreeToGame API** | RESTful game data (`https://www.freetogame.com/api`) |
| **Dio** | HTTP client with custom `AuthInterceptor` |
| **json_serializable** | Compile-time JSON serialization |

### UI & UX
| Package | Usage |
|---|---|
| **go_router** | Declarative navigation with deep-linking |
| **flutter_bloc** | BLoC state management |
| **animate_do** | Physics-based animations, staggered entries |
| **intl_phone_field** | International phone number input with flag picker |
| **geolocator** | GPS-based country detection |
| **geocoding** | Reverse geocoding for country code auto-select |
| **google_fonts** | Premium typography |
| **shimmer** | Skeleton loading states |
| **battery_plus** | Real-time battery status in header |
| **intl** | Date/time formatting |

---

## 📋 Features Implemented

### A. Initial Screens
- ✅ **Splash Screen** — 4-stage animated sequence (LOADING ASSETS → CONNECTING HUB → PREPARING INTEL → MISSION READY) with animated progress bar
- ✅ **Onboarding** — 4-page swipeable PageView with animated indicators, SKIP & NEXT LEVEL buttons
- ✅ **Login Screen** — Phone number input with auto country code detection via GPS
- ✅ **Register Screen** — Name + Phone registration with same auto country detection
- ✅ **OTP Verification** — 6-digit input with auto-advance, auto-submit, haptic feedback per digit

### B. Main Application
- ✅ **Dashboard / Home** — Animated game grid (staggered FadeInUp), favorites horizontal list, real-time battery indicator, bottom navigation
- ✅ **Game Details Screen** — Full-bleed Hero image, stats panel, publisher/developer info, favorite toggle, cinematic page transition
- ✅ **Favorites** — Real-time Firestore-powered saved games list
- ✅ **Profile** — User info from Firestore, notification toggle settings, logout
- ✅ **Notifications** — Intel feed with staggered animations, unread indicator
- ✅ **RESTful API** — FreeToGame API via Dio with fallback data on error

### C. Technical
- ✅ BLoC state management
- ✅ GoRouter navigation with analytics observer
- ✅ Custom Hero transitions (grid → game detail)
- ✅ Custom page transitions (scale + fade)
- ✅ Haptic feedback (light/medium impact)
- ✅ JSON serialization with `json_serializable`
- ✅ JWT-style Authorization header via `AuthInterceptor`
- ✅ Loading skeletons (shimmer effect)
- ✅ Error states with retry
- ✅ Responsive layout (LayoutBuilder + ConstrainedBox)
- ✅ Real-time Firestore streams
- ✅ FCM push notifications with high-priority channel

---

## 🎨 Design System

**"Luxury Elite"** — A custom HSL-tailored color palette:
- Primary: Electric Indigo `#6366F1`
- Secondary: Neon Cyan `#06B6D4`
- Accent: Pink Flare `#EC4899`
- Background: Pearl `#F0F2F5`

Design principles: glassmorphic cards, ambient glow effects (RadialGradient-based, GPU-accelerated), animated micro-interactions, 60FPS target performance.

---

## 📦 App Publishing Configuration

### Android
- `android/app/build.gradle` configured with `minSdkVersion 23`
- Permissions: `INTERNET`, `VIBRATE`, `POST_NOTIFICATIONS`, `WAKE_LOCK`, `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`
- High-priority FCM notification channel configured

### iOS
- Location usage description required in `Info.plist` for country code detection
- Firebase `GoogleService-Info.plist` to be placed in `ios/Runner/`

---

## ⚙️ Assumptions

1. The FreeToGame API is used as the third-party SDK for dynamic game content (free, no API key required).
2. Firebase Phone Auth is used instead of JWT (JWT simulation is demonstrated via `AuthInterceptor` header injection with a mock token to satisfy the requirement).
3. Actual Play Store / App Store submission is not performed; the app is build-ready.
4. The country code auto-detection falls back to device locale if location permission is denied.
5. Notification data is currently mocked locally; FCM handles real push delivery when a backend sends a message.

---

## 👨‍💻 Developer Notes

**IDE**: Developed and tested with VS Code + Flutter extension and Android Studio.

**State Management**: BLoC pattern used across Auth and Home features. Profile uses direct Firebase streams (StatelessWidget + StreamBuilder) as the data complexity does not warrant a full BLoC.

**Performance**: All ambient glow effects use `RadialGradient` containers (hardware-accelerated) instead of `BackdropFilter` for consistent 60FPS on mid-range devices.

---

*Crafted with precision by Conceps Media Works for the Flutter Developer Technical Evaluation.*
