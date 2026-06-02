# EduNexus Pro 🏫

> A multi-tenant management system for learning centers — students, groups, QR attendance, and payments, with a glassmorphism UI and clean architecture.

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?logo=firebase&logoColor=black)
![Clean Architecture](https://img.shields.io/badge/Clean_Architecture-BLoC-13B9FD)
![License](https://img.shields.io/badge/License-MIT-green)

Learning centers still track students in spreadsheets, and off-the-shelf CRMs don't fit multi-center, multi-role education workflows. EduNexus Pro is a SaaS-style platform where each center is an isolated tenant — managing enrollment, groups, staff, **QR-based attendance**, and finance behind a polished glassmorphism UI.

## ✨ Features
- 🏢 **Multi-tenant** data isolation (one app, many centers)
- 👥 Students, teachers, and group management
- 📷 **QR attendance** with geofencing & anti-cheat device checks
- 💰 Payment tracking
- 🔐 AES-encrypted sensitive data, role-based access
- 🪟 Glassmorphism UI with smooth animations

## 🛠️ Tech Stack
- **Languages:** Dart (app), TypeScript (Cloud Functions)
- **Architecture:** Clean architecture — flutter_bloc, get_it, dartz, equatable
- **Routing:** go_router
- **Backend:** Firebase (Auth, Firestore, Storage, Functions, Messaging)
- **Security:** encrypt, permission_handler
- **Device:** geolocator, device_info_plus, mobile_scanner, qr_flutter

## 📁 Project Structure
```
lib/
├── injection_container.dart   # get_it dependency registration
├── core/                      # error, network, theme, usecases
├── features/                  # each split into data / domain / presentation
└── main.dart
functions/                     # Firebase Cloud Functions (TypeScript)
```

## 🚀 Getting Started
```bash
flutter pub get
flutter run                       # development
flutter build apk --release       # / flutter build ipa
flutter build web --release       # then: firebase deploy --only hosting

cd functions && npm install && firebase deploy --only functions
```

> Multi-tenant isolation is enforced through Firestore security rules and tenant IDs.

---

<div align="center">

**Powered by [ARZUCODER](https://arzucoder.uz)** ⚡

</div>
