# BILALLI Spare Part Manager

A high-utility, offline-first inventory management app for spare parts sellers.

## Features

- **Search-First Design** - Find any part in seconds across name, brand, and compatibility
- **Quick Stock Management** - +/- buttons for instant stock adjustments
- **Sales Tracking** - Record sales with customer/vehicle info and automatic profit calculation
- **Low Stock Alerts** - Never run out of important parts
- **100% Offline** - Works without internet, data stays on device
- **Zero Permissions** - No camera, contacts, or location access needed

## Tech Stack

- **Framework:** Flutter
- **Database:** Hive (local, offline-first)
- **State Management:** Provider
- **Design System:** Carbon & Chrome (Industrial aesthetic)

## Getting Started

### Prerequisites

- Flutter SDK (3.10.7 or higher)
- Android Studio or VS Code with Flutter extension

### Installation

1. Clone the repository
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Generate Hive adapters:
   ```bash
   flutter packages pub run build_runner build
   ```
4. Run the app:
   ```bash
   flutter run
   ```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── app.dart                  # MaterialApp configuration
├── theme/                    # Design system
├── models/                   # Data models (Part, Transaction)
├── services/                 # Database operations
├── providers/                # State management
├── screens/                  # App screens
├── widgets/                  # Reusable components
└── utils/                    # Helpers and formatters
```

## Documentation

See the `/documentations` folder for:
- **PRD.md** - Product requirements and features
- **DesignLanguage.md** - Visual design specifications
- **ImplementationPlan.md** - Step-by-step build guide

## Build for Release

```bash
# APK
flutter build apk --release

# App Bundle (for Google Play)
flutter build appbundle --release
```

## License

Private project - All rights reserved.
