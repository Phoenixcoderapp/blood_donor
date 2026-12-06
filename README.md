# 🩸 Blood Donor (`blood_donner`)

A Flutter and Firebase mobile application designed to connect blood seekers with eligible voluntary blood donors across all 14 districts of Kerala. The app prioritizes user privacy, enforces a mandatory 90-day post-donation recovery cooldown, and supports real-time emergency blood requests.

---

## ✨ Key Features

- **District & Blood Group Matching:** Post emergency blood requests specifying patient details, required units, hospital, and Kerala district (`Thiruvananthapuram` to `Kasaragod`).
- **Privacy-First Contact Masking:** Bystander phone numbers remain hidden from general alerts and are unlocked only after a donor explicitly accepts the request.
- **90-Day Recovery Cooldown:** Automatically pauses donor alerts for 90 days once a donation is marked as completed, ensuring donor health and safety.
- **Real-Time Request & Donor Tracking:** Powered by Cloud Firestore streams and atomic transactions (`runTransaction`) to track confirmed units and prevent over-acceptance.
- **Availability Toggle:** Donors can manually pause or resume emergency alerts anytime from the home dashboard when not in a cooldown period.
- **Secure Authentication & Account Management:** Includes Email/Password registration with strong password validation, password reset via email link, profile editing, and permanent account deletion.

---

## 🛠️ Tech Stack

- **Framework:** Flutter (Dart SDK `^3.13.5`)
- **Backend & Database:** Firebase Authentication, Cloud Firestore
- **Security:** Firebase App Check (Play Integrity)
- **Packages Used:**
    - `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_app_check`
    - `flutter_svg`, `flutter_native_splash`, `flutter_launcher_icons`
    - `url_launcher` (Direct phone dialing for accepted requests)

---

## 📂 Project Structure

```text
lib/
├── main.dart            # App entry point, Firebase & App Check initialization
├── SplashScreen.dart    # Animated splash screen & auth state routing
├── LoginScreen.dart     # User login with Firebase Auth
├── Registration.dart    # Donor registration with blood group & Kerala district
├── ForgetPassword.dart  # Password reset via Firebase email link
├── HomeScreen.dart      # Dashboard with availability switch, cooldown status & navigation
├── FindDonor.dart       # Form to submit new emergency blood requests
├── ActiveAlerts.dart    # Real-time emergency alerts matching donor's group & district
├── AlertDetails.dart    # Detailed request view with privacy-locked contact info
├── Requests.dart        # Manage posted requests, view accepted donors & direct call
├── History.dart         # Track accepted requests & mark donations completed (90-day cooldown)
└── MyProfile.dart       # View/edit profile details & permanent account deletion
```

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK installed (`^3.13.5`)
- A Firebase project with **Email/Password Authentication** and **Cloud Firestore** enabled

### Setup Instructions

1. **Clone the repository:**
   ```bash
   git clone https://github.com/Phoenixcoderapp/blood_donor.git
   cd blood_donor
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase:**
    - Create a project in the [Firebase Console](https://console.firebase.google.com/).
    - Add an Android app and place your `google-services.json` inside `android/app/`.
    - Run `flutterfire configure` to generate your `lib/firebase_options.dart`.

4. **Generate Splash & App Icons:**
   ```bash
   dart run flutter_native_splash:create
   dart run flutter_launcher_icons
   ```

5. **Run the application:**
   ```bash
   flutter run
   ```

---

## 🔒 Firestore Security Rules

Ensure your Firestore rules are configured to protect user profiles and blood requests:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /user/{userId} {
      allow read: if request.auth != null;
      allow create, update, delete: if request.auth != null && request.auth.uid == userId;
    }

    match /requests/{requestId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null && request.resource.data.requesterId == request.auth.uid;
      allow update: if request.auth != null;
      allow delete: if request.auth != null && resource.data.requesterId == request.auth.uid;
    }
  }
}
```

---

## 👨‍💻 Developer

- **Krishnakumar H** ([@Phoenixcoderapp](https://github.com/Phoenixcoderapp))