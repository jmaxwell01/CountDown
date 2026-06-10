# CountDown

A simple Flutter Android app that counts down the days until a user-specified date.

## Features

- 📅 Pick any future date using a built-in date picker
- 🏷️ Add an optional event label (e.g. "My Birthday", "Vacation")
- 🎉 Special arrival message when the day comes
- 💾 Persists your selected date and label between sessions
- 🌙 Supports light and dark mode automatically

## Screenshots

| Countdown Active | Day Arrived |
|---|---|
| Shows days remaining in a large, easy-to-read display | Celebrates with a festive arrival message |

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.0.0 or higher)
- Android Studio or VS Code with Flutter extension
- An Android device or emulator

### Running the App

1. Clone the repository:
   ```bash
   git clone https://github.com/jmaxwell01/CountDown.git
   cd CountDown
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Run on a connected device or emulator:
   ```bash
   flutter run
   ```

## Built With

- [Flutter](https://flutter.dev/) - UI framework
- [shared_preferences](https://pub.dev/packages/shared_preferences) - Local data persistence
- [intl](https://pub.dev/packages/intl) - Date formatting
