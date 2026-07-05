# Wakala Calculator

A comprehensive Flutter application for managing daily cash float (wakala) across multiple mobile money networks and payment channels. Built with a focus on simplicity and accuracy for street traders and small business operators.

## Features

✨ **Core Features:**
- 📊 **Real-time Balance Tracking** - Monitor capital vs. float amounts instantly
- 💰 **Multi-Network Support** - Track funds across M-Pesa, Tigo-Pesa, Airtel Money, Halo-Pesa, and cash
- 📝 **Daily Entry Management** - Record and update daily float amounts
- 📈 **Transaction History** - View historical data with balance calculations
- 🎨 **Network Customization** - Add, edit, and delete networks with custom colors and icons
- ⚙️ **Capital Management** - Set and update starting capital amounts
- 🔄 **Offline Support** - All data stored locally with SQLite

## Tech Stack

- **Framework:** Flutter 3.x+
- **Language:** Dart
- **State Management:** Provider (ChangeNotifier)
- **Database:** SQLite (sqflite)
- **Local Storage:** Path provider
- **UI Design:** Material Design 3

## Prerequisites

Before you begin, ensure you have the following installed:

- **Flutter SDK:** Version 3.0 or higher ([Install Flutter](https://flutter.dev/docs/get-started/install))
- **Dart SDK:** Version 3.0 or higher (included with Flutter)
- **Android SDK** (for Android development) or **Xcode** (for iOS development)
- **IDE:** Android Studio, VS Code, or IntelliJ IDEA with Flutter/Dart plugins

### System Requirements

- **Android:** Minimum SDK 21 (Android 5.0)
- **iOS:** Minimum deployment target 11.0
- **RAM:** At least 2GB recommended
- **Storage:** ~500MB for Flutter SDK and dependencies

## Installation

### 1. Clone or Download the Project

```bash
# Using git (if available)
git clone <repository-url>
cd wakala_calculator

# Or extract the project folder manually
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Run the Application

#### For Android:
```bash
flutter run -d android
```

#### For iOS:
```bash
flutter run -d ios
```

#### For Web (if configured):
```bash
flutter run -d chrome
```

#### For Desktop (Windows/macOS/Linux):
```bash
flutter run -d windows
flutter run -d macos
flutter run -d linux
```

## Project Structure

```
wakala_calculator/
├── lib/
│   ├── main.dart                 # Application entry point
│   ├── db/
│   │   └── database_helper.dart  # SQLite database operations
│   ├── models/
│   │   ├── daily_entry.dart     # Daily transaction model
│   │   └── network.dart         # Network/channel model
│   ├── providers/
│   │   └── wakala_provider.dart # State management (ChangeNotifier)
│   ├── screens/
│   │   ├── root_screen.dart     # Main navigation hub
│   │   ├── dashboard_screen.dart # Home/dashboard view
│   │   ├── add_entry_screen.dart # Add daily entry form
│   │   ├── history_screen.dart   # Transaction history
│   │   └── manage_networks_screen.dart # Network management
│   ├── theme/
│   │   └── app_theme.dart       # Theme and color definitions
│   └── utils/
│       ├── formatters.dart      # Number and date formatting
│       └── icon_helper.dart     # Icon and color mappings
├── android/                      # Android-specific configuration
├── ios/                          # iOS-specific configuration
├── web/                          # Web-specific configuration
├── pubspec.yaml                 # Project dependencies
└── README.md                    # This file
```

## Architecture

### State Management
The application uses the **Provider** pattern with `ChangeNotifier` for reactive state management:

```
WakalaProvider
├── networks         (List of payment networks)
├── capital          (Starting capital amount)
├── latestEntry      (Most recent daily entry)
├── history          (Historical entries)
└── isLoading        (Loading state indicator)
```

### Database Schema

**Networks Table:**
```sql
CREATE TABLE networks (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  icon_key TEXT NOT NULL,
  color_value INTEGER NOT NULL,
  sort_order INTEGER NOT NULL,
  is_cash INTEGER NOT NULL DEFAULT 0
)
```

**Daily Entries Table:**
```sql
CREATE TABLE daily_entries (
  id TEXT PRIMARY KEY,
  date TEXT NOT NULL,
  amounts_json TEXT NOT NULL,
  capital_at_entry REAL NOT NULL
)
```

**Settings Table:**
```sql
CREATE TABLE settings (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL
)
```

## Usage Guide

### Dashboard Screen
- View your current capital amount
- Check today's float total
- See balance status (surplus/deficit/balanced)
- View all configured networks with current amounts

### Adding Daily Entries
1. Tap the floating action button (+) on the dashboard
2. Enter amount for each network
3. Review the total amount
4. Tap "Hifadhi" (Save) to store the entry

### Managing Networks
1. Go to "Mitandao" (Networks) tab
2. To add: Tap "Ongeza mtandao mpya" (Add new network)
3. To edit: Tap the edit icon on any network
4. To delete: Tap the delete icon on any network
5. Customize name, color, and icon for each network

### Updating Capital
1. Go to "Mitandao" (Networks) tab
2. In the "Mtaji wa msingi" (Starting Capital) section
3. Tap the edit icon
4. Enter new capital amount
5. Tap "Hifadhi" (Save)

### Viewing History
1. Tap "Historia" (History) tab
2. Browse all previous daily entries
3. View total amounts and balance for each day
4. Swahili date labels (Leo = Today, Jana = Yesterday)

## Supported Networks

Default networks included:

| Network | Icon | Color | Type |
|---------|------|-------|------|
| M-Pesa | Mobile | Green | Mobile Money |
| Tigo-Pesa | Mobile | Blue | Mobile Money |
| Airtel Money | Mobile | Red | Mobile Money |
| Halo-Pesa | Mobile | Orange | Mobile Money |
| Cash mkononi | Cash | Teal | Physical Cash |
| Pending | Clock | Yellow | Pending Funds |

## Language & Localization

The application is primarily in **Swahili** with professional UI terminology:

- **Nyumbani** = Home/Dashboard
- **Historia** = History
- **Mitandao** = Networks
- **Mtaji** = Capital
- **Float** = Daily transaction amount
- **Hifadhi** = Save

## Dependencies

Key packages used:

- `provider: ^6.0.0` - State management
- `sqflite: ^2.0.0` - SQLite database
- `path: ^1.8.0` - File path operations
- `uuid: ^4.0.0` - Unique ID generation
- `intl: ^0.19.0` - Internationalization and formatting

See `pubspec.yaml` for complete dependency list.

## Build & Deployment

### Building for Production

**Android APK:**
```bash
flutter build apk --release
```

**Android App Bundle:**
```bash
flutter build appbundle --release
```

**iOS:**
```bash
flutter build ios --release
```

**Web:**
```bash
flutter build web --release
```

Built files will be in the `build/` directory.

## Troubleshooting

### Common Issues

**Issue: Database errors on first run**
- Solution: Delete app data and reinstall `flutter clean && flutter pub get && flutter run`

**Issue: Outdated dependencies**
- Solution: Update packages with `flutter pub upgrade`

**Issue: Platform-specific build errors**
- Solution: Run `flutter clean` and rebuild

## Performance Considerations

- ✅ Local SQLite storage for instant data access
- ✅ Efficient list rendering with indexed scrolling
- ✅ Lazy loading of historical data
- ✅ Minimal widget rebuilds with Provider selectors

## Security & Data Privacy

- 📱 All data stored locally on device
- 🔒 No external API calls or cloud syncing
- 🛡️ SQLite database stored in app-specific directory
- 👤 No user authentication required (single-user app)

## Contributing

Contributions are welcome! Please feel free to:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## Future Enhancements

Planned features for future versions:

- 📊 Advanced analytics and reporting
- 📱 Multi-device data synchronization
- 🔐 PIN/Biometric authentication
- 💾 Data backup and restore
- 📤 Export to CSV/PDF
- 🌙 Dark mode theme
- 🌍 Multiple language support

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Author

**Created:** 2026
**Platform:** Flutter (Cross-platform)
**Status:** Active Development

## Support

For issues, questions, or suggestions, please:

1. Check existing issues in the repository
2. Create a new issue with detailed description
3. Include screenshots or logs if applicable

## Changelog

### Version 1.0.0 (Initial Release)
- ✅ Core dashboard functionality
- ✅ Daily entry management
- ✅ Transaction history
- ✅ Network customization
- ✅ Capital management
- ✅ Swahili UI

---

**Built with ❤️ using Flutter**
