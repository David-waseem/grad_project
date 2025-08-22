# Pick & Pay Flutter App - Installation Guide

This guide will help you set up and run the Pick & Pay Flutter mobile application on your local development environment.

## Prerequisites

Before you begin, ensure you have the following installed:

### Required Software
- **Flutter SDK** (version 3.8.1 or higher)
- **Dart SDK** (included with Flutter)
- **Android Studio** or **VS Code** with Flutter extensions
- **Git** for version control

### Platform-Specific Requirements

#### For Android Development:
- **Android Studio** with Android SDK
- **Android SDK** (API level 21 or higher)
- **Android Emulator** or physical Android device

#### For iOS Development (macOS only):
- **Xcode** (latest version)
- **iOS Simulator** or physical iOS device
- **CocoaPods**

#### For Web Development:
- **Chrome** browser (for testing)

## Installation Steps

### 1. Clone the Repository

```bash
git clone <repository-url>
cd pickandpay1
```

### 2. Install Flutter Dependencies

```bash
flutter pub get
```

### 3. Verify Flutter Installation

```bash
flutter doctor
```

This command will check your Flutter installation and report any issues. Resolve any problems before proceeding.

### 4. Firebase Setup

The project uses Firebase for authentication and database. Follow the Firebase setup guide in `FIREBASE_CONFIGURATION.md` before running the app.

### 5. Platform-Specific Setup

#### Android Setup

1. **Configure Android SDK**:
   - Open Android Studio
   - Go to Settings/Preferences > Appearance & Behavior > System Settings > Android SDK
   - Ensure you have API level 21 or higher installed

2. **Set up Android Emulator**:
   ```bash
   flutter emulators --create --name android_emulator
   flutter emulators --launch android_emulator
   ```

3. **Check Android Setup**:
   ```bash
   flutter doctor --android-licenses
   ```

#### iOS Setup (macOS only)

1. **Install CocoaPods**:
   ```bash
   sudo gem install cocoapods
   ```

2. **Set up iOS Simulator**:
   ```bash
   open -a Simulator
   ```

3. **Install iOS Dependencies**:
   ```bash
   cd ios
   pod install
   cd ..
   ```

### 6. Run the Application

#### For Android:
```bash
flutter run -d android
```

#### For iOS:
```bash
flutter run -d ios
```

#### For Web:
```bash
flutter run -d chrome
```

## Project Dependencies

The project uses the following key dependencies:

### Core Dependencies
- **flutter**: ^3.8.1 - Flutter SDK
- **firebase_core**: ^3.15.2 - Firebase core functionality
- **firebase_auth**: ^5.7.0 - Firebase authentication
- **cloud_firestore**: ^5.6.12 - Firestore database
- **google_sign_in**: ^6.2.1 - Google Sign-in integration
- **shared_preferences**: ^2.2.2 - Local data storage

### Development Dependencies
- **flutter_test**: Flutter testing framework
- **flutter_lints**: ^5.0.0 - Code linting rules

## Project Structure

```
pickandpay1/
├── lib/
│   ├── main.dart                 # App entry point
│   ├── firebase_options.dart     # Firebase configuration
│   ├── models/                   # Data models
│   ├── screens/                  # UI screens
│   ├── services/                 # Business logic services
│   └── widgets/                  # Reusable UI components
├── assets/
│   └── images/                   # App images and assets
├── android/                      # Android-specific files
├── ios/                          # iOS-specific files
├── web/                          # Web-specific files
├── test/                         # Test files
├── pubspec.yaml                  # Dependencies configuration
├── firebase.json                 # Firebase configuration
└── README.md                     # Project overview
```

## Available Screens

The application includes the following screens:

1. **Login Screen** (`login_screen.dart`) - User authentication
2. **Register Screen** (`register_screen.dart`) - User registration
3. **Forgot Password Screen** (`forgot_password_screen.dart`) - Password recovery
4. **Home Screen** (`home_screen.dart`) - Main dashboard
5. **Product List Screen** (`product_list_screen.dart`) - Product catalog
6. **Product Detail Screen** (`product_detail_screen.dart`) - Product information
7. **Shopping Cart Screen** (`shopping_cart_screen.dart`) - Cart management
8. **Checkout Screen** (`checkout_screen.dart`) - Order checkout
9. **Order Confirmation Screen** (`order_confirmation_screen.dart`) - Order confirmation
10. **Categories Screen** (`categories_screen.dart`) - Product categories
11. **Payment Processing Screen** (`payment_processing_screen.dart`) - Payment handling

## Development Workflow

### 1. Starting Development
```bash
# Start the app in debug mode
flutter run

# Start with hot reload enabled
flutter run --hot
```

### 2. Building for Production

#### Android APK:
```bash
flutter build apk --release
```

#### Android App Bundle:
```bash
flutter build appbundle --release
```

#### iOS:
```bash
flutter build ios --release
```

### 3. Testing
```bash
# Run unit tests
flutter test

# Run integration tests
flutter test integration_test/
```

## Troubleshooting

### Common Issues

1. **"Flutter command not found"**:
   - Add Flutter to your PATH environment variable
   - Restart your terminal/command prompt

2. **"No devices connected"**:
   - Start an emulator or connect a physical device
   - Run `flutter devices` to see available devices

3. **"Firebase not initialized"**:
   - Follow the Firebase setup guide
   - Check `firebase_options.dart` configuration

4. **"Dependencies not found"**:
   - Run `flutter pub get`
   - Check `pubspec.yaml` for correct dependency versions

5. **"Build failed"**:
   - Run `flutter clean`
   - Run `flutter pub get`
   - Check for platform-specific issues

### Platform-Specific Issues

#### Android Issues:
- **Gradle build failed**: Update Android SDK and build tools
- **Permission denied**: Check Android manifest permissions
- **Emulator not starting**: Check virtualization settings in BIOS

#### iOS Issues:
- **CocoaPods error**: Run `pod install` in the ios directory
- **Signing issues**: Configure code signing in Xcode
- **Simulator not available**: Install additional iOS simulators

## Environment Variables

Create a `.env` file in the project root for environment-specific configuration:

```env
# Firebase Configuration
FIREBASE_API_KEY=your_api_key
FIREBASE_PROJECT_ID=your_project_id
FIREBASE_MESSAGING_SENDER_ID=your_sender_id
FIREBASE_APP_ID=your_app_id

# App Configuration
APP_NAME=Pick & Pay
APP_VERSION=1.0.0
```

## Next Steps

After successful installation:

1. **Configure Firebase**: Follow the Firebase setup guide
2. **Test Authentication**: Verify login and registration work
3. **Add Sample Data**: Use the "Add Sample Products" feature
4. **Customize UI**: Modify colors, fonts, and branding
5. **Add Features**: Implement additional functionality as needed

## Support

If you encounter issues:

1. Check the troubleshooting section above
2. Review Flutter documentation: https://flutter.dev/docs
3. Check Firebase documentation: https://firebase.google.com/docs
4. Review project-specific documentation in the `docs/` folder

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Run tests to ensure everything works
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.
