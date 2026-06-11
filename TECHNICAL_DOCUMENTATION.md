# Scout - Technical Documentation

## 1. Executive Summary
**Scout** is a premium real estate application designed for the Cameroonian market. It connects property seekers with reputable agents, facilitating a seamless house-searching experience. The application emphasizes visual excellence, smooth performance, and robust data management.

---

## 2. Technology Stack
The project leverages modern, scalable technologies to ensure high performance and maintainability:

- **Framework**: [Flutter](https://flutter.dev/) (v3.5+)
- **Language**: Dart
- **Backend**: Firebase (Auth, Firestore, Storage, Messaging, Cloud Functions)
- **State Management**: [Flutter BLoC](https://bloclibrary.dev/)
- **Dependency Repository**: [GetIt](https://pub.dev/packages/get_it)
- **Navigation**: [GoRouter](https://pub.dev/packages/go_router)
- **UI Utilities**: CachedNetworkImage, Shimmer, Lottie Animations, Phosphor Icons

---

## 3. Architecture Overview
Scout follows the principles of **Clean Architecture** to maintain a strict separation of concerns, making the codebase testable and scalable.

### 3.1 Layer Breakdown
```mermaid
graph TD
    UI[Presentation Layer] --> BLOC[BLoC / State]
    BLOC --> UC[Domain Layer: Use Cases] 
    UC --> ENT[Domain Layer: Entities]
    UC --> REPI[Domain Layer: Repository Interfaces]
    REPI --> REPA[Data Layer: Repository Implementations]
    REPA --> DS[Data Source: Firebase / REST API]
```

1.  **Presentation Layer**: Contains widgets and BLoCs. BLoCs handle business logic and convert UI events into states. This layer depends only on the Domain layer.
2.  **Domain Layer**: The core of the application. It contains **Entities** (business models), **Repository Interfaces** (contracts), and **Use Cases** (specific business rules). This layer has *zero dependencies* on external libraries or frameworks (except for Dart/Dartz).
3.  **Data Layer**: Responsible for fetching and persisting data. It contains **Models** (data transfer objects), **Data Sources** (Firebase/API callers), and implements the Repositories defined in the Domain layer.

---

## 4. State Management Logic
Scout uses the **BLoC (Business Logic Component)** pattern.

### 4.1 Event-State Flow
- **Events**: Sent by the UI (e.g., `AddPropertyEvent`).
- **Logic**: The BLoC performs an asynchronous operation (e.g., calling a repository).
- **States**: The BLoC emits new states (e.g., `Loading`, `Success`, `Error`).
- **UI Update**: Widgets rebuild themselves based on the current state.

### 4.2 Error Handling
We use the **Either type** from the `dartz` package. Repository methods return `Future<Either<Failure, T>>`.
- **Left**: Contains a `Failure` object (e.g., `ServerFailure`, `AuthFailure`).
- **Right**: Contains the success data.
This forces the developer to handle errors explicitly, reducing runtime crashes.

---

## 5. Core Feature Logic

### 5.1 Authentication System
Scout implements a role-based authentication system.
- **Roles**: `Customer` or `Agent`.
- **Flow**: Upon signup, a user chooses a role. This role is stored in the `users` collection in Firestore.
- **Persistence**: Managed by `Firebase Auth`. The `AuthBloc` checks for an existing session on app startup and redirects to the appropriate page (`Home` or `AgentDashboard`).

### 5.2 Notification Architecture
The notification system is central and highly optimized.
- **NotificationStore**: A singleton service (`lib/features/notifications/presentation/pages/notifications_page.dart`) that manages the local notification state in real-time.
- **FCM Integration**: Listens for background/foreground messages.
- **Sync Logic**: When a user marks a notification as read, it updates both the local `NotificationStore` and the remote Firestore property.
- **UI Logic**: Global badge counts in the `HomePage` listen to the `NotificationStore` via a standardized listener pattern.

### 5.3 Booking Lifecycle
1.  **Request**: Customer selects a time slot and property.
2.  **Creation**: A booking document is created in Firestore with status: `pending`.
3.  **Notification**: A Cloud Function (or the repository) triggers a push notification to the agent's device.
4.  **Handling**: Agent views bookings filtered by their `agentId`. They can `Accept` or `Decline`.
5.  **Sync**: The status updates real-time, notifying the customer of the agent's decision.

---

## 6. Security & Data Management

### 6.1 Firestore Security Rules
Access is strictly controlled to protect user privacy:
- **Users**: Users can only read/write their own profiles.
- **Properties**: Anyone can read (for searching); only the owner (agent) can modify.
- **Bookings**: Only the specific `customerId` and the specific `agentId` associated with the booking have read/write access.

### 6.2 Search & Indexing
To support complex queries (like filtering by city + price + date), custom **Composite Indexes** are deployed on Firestore. This ensures that even with thousands of property listings, search remains instantaneous.

---

## 7. Development Standards
- **Naming**: Use CamelCase for classes and camelCase for variables/functions.
- **Dependency Injection**: Always use `sl<Type>()` via GetIt to access services (e.g., `sl<AuthRepository>()`).
- **UI**: Adhere to the design tokens in `AppColors`, `AppTextStyles`, and `AppSpacing` to maintain visual consistency.
- **Documentation**: New features should include comments for complex business logic.

---

## 8. Getting Started for New Developers
1.  **Clone the Repo**: `git clone https://github.com/[org]/scout.git`
2.  **Setup Environment**: Ensure Flutter 3.5+ is installed.
3.  **Firebase Config**: Place `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) in the respective directories.
4.  **Install Deps**: `flutter pub get`
5.  **Run**: `flutter run`

---

*Document Version: 1.0.0*
*Created for Scout Development Team*
