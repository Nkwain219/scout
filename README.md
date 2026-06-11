# Scout 🏡

**Scout** is a premium real estate mobile application that connects property seekers with reputable agents. Built with Flutter and Firebase, it delivers a polished, performant house-searching experience with role-based access for both customers and agents.

---

## ✨ Features

- **Role-based authentication** — sign up as a *Customer* or an *Agent*, with sessions persisted via Firebase Auth.
- **Property discovery** — browse, search, and filter listings by city, price, and availability, backed by Firestore composite indexes for fast queries.
- **Favorites** — save and revisit properties of interest.
- **Booking lifecycle** — customers request viewings; agents accept or decline, with real-time status sync.
- **Push notifications** — agents are notified of new booking requests via Firebase Cloud Messaging and a Cloud Function trigger.
- **Agent dashboard** — manage listings and incoming booking requests in one place.
- **Polished UI** — shimmer loading states, Lottie animations, cached images, and staggered transitions.

---

## 🛠 Tech Stack

| Area | Technology |
|------|------------|
| Framework | [Flutter](https://flutter.dev/) (Dart, SDK ^3.5.0) |
| Backend | Firebase — Auth, Firestore, Storage, Cloud Messaging, Cloud Functions |
| State management | [flutter_bloc](https://bloclibrary.dev/) + Equatable |
| Dependency injection | [GetIt](https://pub.dev/packages/get_it) |
| Navigation | [GoRouter](https://pub.dev/packages/go_router) |
| Error handling | `Either` types (functional error handling) |
| UI utilities | CachedNetworkImage, Shimmer, Lottie, Phosphor Icons, table_calendar |

---

## 🏗 Architecture

Scout follows **Clean Architecture**, organized by feature with a strict separation of concerns:

```
Presentation (Widgets + BLoC)
        ↓
Domain (Entities · Use Cases · Repository Interfaces)
        ↓
Data (Models · Data Sources · Repository Implementations)
        ↓
Firebase / Remote Sources
```

- **Presentation** — widgets and BLoCs; depends only on the domain layer.
- **Domain** — framework-agnostic business core (entities, use cases, repository contracts).
- **Data** — models, Firebase data sources, and concrete repository implementations.

Each feature in [`lib/features/`](lib/features/) (authentication, properties, bookings, favorites, home, profile, agent_dashboard, notifications) is self-contained with its own `data`, `domain`, and `presentation` layers. Shared infrastructure lives in [`lib/core/`](lib/core/).

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK **3.5+**
- A Firebase project (Auth, Firestore, Storage, and Cloud Messaging enabled)
- Node.js (only if you plan to deploy the Cloud Functions in [`functions/`](functions/))

### 1. Clone & install

```bash
git clone <your-repo-url> scout
cd scout
flutter pub get
```

### 2. Configure Firebase

This repository ships with **placeholder** Firebase configuration — no real keys or project IDs are included. You must supply your own before the app will connect.

The easiest way is the [FlutterFire CLI](https://firebase.google.com/docs/flutter/setup):

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

This regenerates [`lib/firebase_options.dart`](lib/firebase_options.dart) and the platform config files with your project's values. Alternatively, fill in the placeholders manually:

| File | Placeholders to replace |
|------|------------------------|
| `lib/firebase_options.dart` | `*_API_KEY_ENV_PLACEHOLDER`, `YOUR_APP_ID`, `YOUR_SENDER_ID`, `YOUR_PROJECT_ID` |
| `android/app/google-services.json` | `YOUR_PROJECT_ID`, `YOUR_SENDER_ID`, `YOUR_ANDROID_APP_ID`, `YOUR_ANDROID_API_KEY` |
| `.firebaserc` / `firebase.json` | `YOUR_PROJECT_ID`, `YOUR_*_APP_ID` |
| iOS | Add your own `GoogleService-Info.plist` to `ios/Runner/` |

Copy `.env.example` to `.env` and add your API keys there as well:

```bash
cp .env.example .env
```

### 3. Deploy backend rules & functions (optional)

```bash
firebase deploy --only firestore:rules,firestore:indexes
cd functions && npm install && cd ..
firebase deploy --only functions
```

### 4. Run

```bash
flutter run
```

---

## 🔒 Security

- **Firestore rules** ([`firestore.rules`](firestore.rules)): users can only read/write their own profile; properties are publicly readable but only editable by the owning agent; bookings are restricted to the associated customer and agent.
- **Secrets** are never committed — `.env` and real Firebase keys are gitignored. Only `.env.example` (with empty placeholders) is tracked.

---

## 📁 Project Structure

```
lib/
├── core/            # Shared: theme, DI, routing, network, widgets, services
└── features/        # Feature modules (auth, properties, bookings, ...)
    └── <feature>/
        ├── data/        # Models, data sources, repository impls
        ├── domain/      # Entities, use cases, repository interfaces
        └── presentation/# BLoC, pages, widgets
functions/           # Firebase Cloud Functions (booking notifications)
```

See [TECHNICAL_DOCUMENTATION.md](TECHNICAL_DOCUMENTATION.md) for a deeper dive into the architecture, state management, and feature logic.

---

## 📄 License

This project is provided as-is for educational and portfolio purposes.
