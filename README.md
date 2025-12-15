# 📱 Pharma-AllScan – Mobile Invoice Verification

Pharma-AllScan is a **Flutter-based mobile application** designed for **pharmaceutical invoice
verification**. It helps pharmacies, distributors, and regulators **scan, validate, and track
invoices** securely and efficiently.

## 🚀 Tech Stack

* **Flutter**: `3.35.5 (stable)`
* **Dart**: `3.9.2`
* **DevTools**: `2.48.0`
* **Target Platforms**: Android & iOS

## 📂 Project Structure

```
assets/
 ┣ images/         # App icons & branding
 ┣ fonts/          # Custom fonts (if any)
 ┗ svg/            # Svg icon files

lib/
 ┣ core/                     # Core application modules
 ┃ ┣ app_state/              # State management (Getx)
 ┃ ┣ constants/              # App-wide constants (keys, routes, configs)
 ┃ ┣ theme/                  # App themes, colors, typography
 ┃ ┣ utils/                  # Helpers & utility functions
 ┃ ┣ widgets/                # Reusable UI widgets
 ┃ ┗ core.dart               # Core app exports / initializers
 ┣ data/                     # Data layer
 ┃ ┣ source/                 # Data sources
 ┃ ┃ ┣ app_storage/          # Local storage (Get Storage)
 ┃ ┃ ┗ network/              # API calls & network services
 ┃ ┗ data.dart               # Data entry point / repository exports
 ┣ features/
 ┃ ┣ auth/                   # Authentication & authorization
 ┃ ┃ ┣ binding/                # Bindings 
 ┃ ┃ ┣ controller/             # Controllers 
 ┃ ┃ ┣ view/                   # UI Screens
 ┃ ┃ ┗ service/                # Service API repositorty
 ┣ invoice_verification_mobile.dart  # Invoice verification feature entry
 ┣ main.dart                 # Application entry point
 ┗ packages.dat.dart          # Package exports / initializers


```

---

## ⚙️ Setup & Installation

### 1. Prerequisites

* Install [Flutter 3.35.5](https://docs.flutter.dev/get-started/install)
* Ensure Android Studio / Xcode is set up for mobile development
* Configure an emulator or connect a physical device

### 2. Clone Repository

For access connect Admin

```bash
git clone https://github.com/Pharma-AllScan/Invoice-Verification-Mobile.git
```

### 3. Install Dependencies

```bash
flutter clean && flutter pub get 
```

### 4. Run the App

```bash
flutter run
```

## 📦 Build

* **Android (APK / AppBundle)**

```bash
flutter build apk --release
flutter build appbundle --release
```

* **iOS**

```bash
flutter build ios --release
```

## 📘 Setup & Installation Guide
For full instructions on installing and setting up both the backend and frontend,  
please refer to the [**DOCUMENTATION.md**](DOCUMENTATION.md) file.

## 📜 License

© 2025 AllScan Pharma  
Developed by **Mujjafar Momin**.
