<div align="center">

  <img src="assets/icon.png" alt="Billfold Credit Cash Icon" width="130" height="130" style="border-radius: 28px; box-shadow: 0 10px 30px rgba(0,0,0,0.25);" />

  # 💳 Billfold: Credit & Cash Expense Tracker

  ### *Smart, Secure & Modern Personal Finance Management for Android*

  [![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
  [![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
  [![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)](https://android.com)
  [![Version](https://img.shields.io/badge/Version-1.0.0%2B1-blueviolet?style=for-the-badge)](pubspec.yaml)
  [![License](https://img.shields.io/badge/License-MIT-success?style=for-the-badge)](LICENSE)

  <p align="center">
    <strong>Track Expenses • Manage Budgets • Analyze Spending Trends • 100% Offline & Private</strong>
  </p>

</div>

---

## 📖 Overview

**Billfold: Credit & Cash** is a sleek, modern personal finance and expense tracking application built using **Flutter**. Designed with a high-performance 2026 UI/UX aesthetic, it helps users take complete control of their financial life through real-time expense tracking, customizable budgets, detailed category breakdowns, and monthly analytics—all while keeping data 100% private and stored locally on the device.

---

## ✨ Key Features

- 📊 **Interactive Dashboard**: Real-time overview of total balance, monthly income, total expenses, and spending health indicators.
- 🎯 **Monthly Budgeting**: Set custom monthly spending limits with dynamic progress bars and alert indicators when approaching budget caps.
- 📅 **Daily Expense Timeline**: Clean, chronological daily view of transactions with category tags and time tracking.
- 📈 **Monthly Summary & Analytics**: Visual spending insights, category distributions, and comparative month-over-month analytics.
- 🏷️ **Custom Category Management**: Create, edit, and organize custom categories with custom icons and curated modern color palettes.
- 🌍 **Multi-Currency Support**: Native support for global currencies (**USD $, EUR €, GBP £, INR ₹, PKR Rs, CAD CA$, AUD A$, JPY ¥, AED, SAR**).
- 🌓 **Dynamic Theme Engine**: Seamless support for **Sleek Dark Mode**, **Crisp Light Mode**, and **System Default**.
- 🔊 **Haptic & Sound Feedback**: Integrated audio cues for transaction operations and milestone interactions.
- 🔒 **100% Privacy & Offline-First**: No account required. All financial records are safely stored locally using high-speed encrypted local preferences.

---

## 🛠️ Tech Stack & Dependencies

| Technology | Purpose |
| :--- | :--- |
| **[Flutter SDK](https://flutter.dev/)** | Cross-platform UI Toolkit (v3.x / Dart v3.12+) |
| **[shared_preferences](https://pub.dev/packages/shared_preferences)** | Fast, persistent local offline data storage |
| **[intl](https://pub.dev/packages/intl)** | Date formatting, currency parsing, and localization |
| **[audioplayers](https://pub.dev/packages/audioplayers)** | High-performance audio playback for app sounds |
| **[flutter_launcher_icons](https://pub.dev/packages/flutter_launcher_icons)** | Automated adaptive app icon generation |

---

## 📂 Project Structure

```bash
billfoldexpensetrackerapp/
├── android/                   # Native Android configuration & build scripts
├── assets/                    # Static assets & resources
│   ├── icon.png               # High-res master app icon
│   ├── roundedicon.png        # Adaptive rounded icon
│   └── sounds/                # Audio interaction sound effects
├── lib/
│   ├── main.dart              # App entry point & bottom navigation hub
│   ├── models/                # Data structures
│   │   ├── category_model.dart    # Category data schema & defaults
│   │   └── transaction_model.dart # Transaction record schema
│   ├── screens/               # Main application views
│   │   ├── splash_screen.dart          # Animated startup splash
│   │   ├── dashboard_screen.dart       # Core financial metrics & actions
│   │   ├── daily_expenses_screen.dart  # Chronological transaction logs
│   │   ├── monthly_summary_screen.dart # Visual spending charts & breakdowns
│   │   ├── categories_screen.dart      # Custom category management
│   │   └── settings_screen.dart        # Currency, budget & theme preferences
│   ├── services/              # Business logic & services
│   │   ├── storage_service.dart   # Persistent JSON data storage engine
│   │   └── sound_service.dart     # Audio playback manager
│   ├── theme/                 # Design system & tokens
│   │   └── app_theme.dart         # Colors, dark/light themes & typography
│   └── widgets/               # Reusable UI components
│       └── add_transaction_modal.dart # Transaction entry bottom sheet
├── pubspec.yaml               # Package dependencies & asset configuration
└── README.md                  # Project documentation
```

---

## 🚀 Getting Started

### Prerequisites

Ensure you have the following installed on your machine:
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (`>= 3.12.0`)
- [Dart SDK](https://dart.dev/get-dart)
- [Android Studio](https://developer.android.com/studio) / Android SDK
- Git

### 1. Clone the Repository

```bash
git clone https://github.com/itxwaleed/Billfold-Credit-Cash-AXEL-MANDIRI-STD-.git
cd Billfold-Credit-Cash-AXEL-MANDIRI-STD-
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Run the App

Connect an Android device or launch an emulator, then execute:

```bash
flutter run
```

---

## 📦 Building for Release

### Generate Android APK
```bash
flutter build apk --release
```
*The compiled APK will be located at: `build/app/outputs/flutter-apk/app-release.apk`*

### Generate Android App Bundle (AAB for Google Play Store)
```bash
flutter build appbundle --release
```
*The bundle will be located at: `build/app/outputs/bundle/release/app-release.aab`*

---

## 🎨 App Icon Configuration

To regenerate launcher icons from the `assets/icon.png` master image:

```bash
dart run flutter_launcher_icons
```

---

## 📄 License

This project is licensed under the MIT License - feel free to use and customize it for your personal or commercial applications.

---

<div align="center">
  <sub>Built with ❤️ using Flutter & Dart. Maintained by <a href="https://github.com/itxwaleed">itxwaleed</a>.</sub>
</div>
