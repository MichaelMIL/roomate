# Roommates (Flutter Prototype)

Roommates is a Flutter UI-first prototype for finding compatible roommates with a Tinder-like swipe flow.

This app currently uses mocked local data only (no backend) and runs on iOS, Android, and Web.

## Features

- Auth flow (splash, login, signup)
- Onboarding + profile setup
- Swipe-based roommate discovery
- Random compatibility scoring (prototype behavior)
- Mutual match popup flow
- Saved/bookmarked profiles
- Full profile detail screen
- Mocked chat list + chat screen
- Fake typing indicator + read receipts
- Report/block actions
- Light and dark mode

## Tech Stack

- Flutter
- Riverpod (state management)
- GoRouter (navigation)
- SharedPreferences (local persistence for session/profile)

## Project Structure

```text
lib/
 ├── core/
 │   ├── constants/
 │   ├── theme/
 │   └── utils/
 ├── data/
 │   └── mock_users.dart
 ├── features/
 │   ├── auth/
 │   ├── onboarding/
 │   ├── discover/
 │   ├── saved/
 │   ├── matches/
 │   ├── chat/
 │   └── profile/
 ├── models/
 ├── providers/
 ├── router/
 ├── widgets/
 └── main.dart
```

## Getting Started

### Prerequisites

- Flutter SDK installed
- Xcode (for iOS builds)
- Android Studio / Android SDK (for Android builds)

### Install dependencies

```bash
cd /Users/michaelneoja/Documents/github_private/roomates
flutter pub get
```

### Run on Web

```bash
flutter run -d chrome
```

### Run on iOS

```bash
flutter run -d ios
```

If running on a physical iPhone, ensure the iOS bundle identifier in Xcode is unique and signed with your Apple team.

### Run on Android

```bash
flutter run -d android
```

## Useful Commands

```bash
flutter analyze
flutter test
flutter build web
```

## Notes

- Compatibility score is generated locally for prototype purposes.
- Chat, notifications, and image sending are UI/mocked behaviors.
- No production backend, auth, or real-time messaging is configured yet.
