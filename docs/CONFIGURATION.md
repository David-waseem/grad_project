# Pick & Pay App - Configuration Guide

## Environment Setup

### Prerequisites
- Flutter SDK (version 3.8.1 or higher)
- Dart SDK (included with Flutter)
- IDE (Android Studio, VS Code, or IntelliJ IDEA)
- Git for version control

### Platform Requirements
- **Android**: Android Studio with Android SDK (API level 21+)
- **iOS**: Xcode (macOS only), iOS Simulator or device
- **Web**: Chrome browser for testing

## Firebase Configuration

### Project Setup
1. Create Firebase project: `pick-and-pay-139f1`
2. Enable Authentication (Email/Password, Google Sign-in)
3. Create Firestore Database
4. Configure security rules

### Configuration Files

#### `lib/firebase_options.dart`
```dart
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'your-android-api-key',
    appId: 'your-android-app-id',
    messagingSenderId: 'your-sender-id',
    projectId: 'pick-and-pay-139f1',
    storageBucket: 'pick-and-pay-139f1.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'your-ios-api-key',
    appId: 'your-ios-app-id',
    messagingSenderId: 'your-sender-id',
    projectId: 'pick-and-pay-139f1',
    storageBucket: 'pick-and-pay-139f1.appspot.com',
    iosClientId: 'your-ios-client-id',
    iosBundleId: 'com.example.pickandpay1',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'your-web-api-key',
    appId: 'your-web-app-id',
    messagingSenderId: 'your-sender-id',
    projectId: 'pick-and-pay-139f1',
    storageBucket: 'pick-and-pay-139f1.appspot.com',
    authDomain: 'pick-and-pay-139f1.firebaseapp.com',
  );
}
```

#### `firestore.rules`
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can read and write their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Products are readable by authenticated users
    match /products/{productId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.token.admin == true;
    }
    
    // Orders are readable/writable by the user who created them
    match /orders/{orderId} {
      allow read, write: if request.auth != null && 
        request.auth.uid == resource.data.userId;
    }
    
    // Cart items are user-specific
    match /carts/{userId}/items/{itemId} {
      allow read, write: if request.auth != null && 
        request.auth.uid == userId;
    }
  }
}
```

## Platform-Specific Configuration

### Android Configuration

#### `android/app/build.gradle`
```gradle
android {
    compileSdkVersion 33
    
    defaultConfig {
        applicationId "com.example.pickandpay1"
        minSdkVersion 21
        targetSdkVersion 33
        versionCode 1
        versionName "1.0.0"
    }
    
    buildTypes {
        release {
            signingConfig signingConfigs.release
            minifyEnabled true
            proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'
        }
    }
}

dependencies {
    implementation platform('com.google.firebase:firebase-bom:32.0.0')
    implementation 'com.google.firebase:firebase-analytics'
    implementation 'com.google.firebase:firebase-auth'
    implementation 'com.google.firebase:firebase-firestore'
}

apply plugin: 'com.google.gms.google-services'
```

### iOS Configuration

#### `ios/Podfile`
```ruby
platform :ios, '12.0'

ENV['COCOAPODS_DISABLE_STATS'] = 'true'

project 'Runner', {
  'Debug' => :debug,
  'Profile' => :release,
  'Release' => :release,
}

def flutter_root
  generated_xcode_build_settings_path = File.expand_path(File.join('..', 'Flutter', 'Generated.xcconfig'), __FILE__)
  unless File.exist?(generated_xcode_build_settings_path)
    raise "#{generated_xcode_build_settings_path} must exist. If you're running pod install manually, make sure flutter pub get is executed first"
  end

  File.foreach(generated_xcode_build_settings_path) do |line|
    matches = line.match(/FLUTTER_ROOT\=(.*)/)
    return matches[1].strip if matches
  end
  raise "FLUTTER_ROOT not found in #{generated_xcode_build_settings_path}. Try deleting Generated.xcconfig, then run flutter pub get"
end

require File.expand_path(File.join('packages', 'flutter_tools', 'bin', 'podhelper'), flutter_root)

flutter_ios_podfile_setup

target 'Runner' do
  use_frameworks!
  use_modular_headers!

  flutter_install_all_ios_pods File.dirname(File.realpath(__FILE__))
end

post_install do |installer|
  installer.pods_project.targets.each do |target|
    flutter_additional_ios_build_settings(target)
    
    target.build_configurations.each do |config|
      config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '12.0'
    end
  end
end
```

## App Configuration

### Theme Configuration

#### `lib/theme/app_theme.dart`
```dart
import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryColor = Color(0xFF008080);
  static const Color secondaryColor = Color(0xFF006666);
  static const Color accentColor = Color(0xFF00B3B3);
  static const Color backgroundColor = Color(0xFFF5F5F5);
  static const Color textColor = Color(0xFF333333);
  static const Color errorColor = Color(0xFFD32F2F);
  static const Color successColor = Color(0xFF388E3C);

  static ThemeData get lightTheme {
    return ThemeData(
      primarySwatch: Colors.teal,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: backgroundColor,
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
      ),
      cardTheme: CardTheme(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
```

### App Configuration

#### `lib/config/app_config.dart`
```dart
class AppConfig {
  // App Information
  static const String appName = 'Pick & Pay';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'A modern e-commerce mobile application';
  
  // Firebase Configuration
  static const String firebaseProjectId = 'pick-and-pay-139f1';
  static const String firebaseStorageBucket = 'pick-and-pay-139f1.appspot.com';
  
  // Feature Flags
  static const bool enableAnalytics = true;
  static const bool enableCrashlytics = true;
  static const bool enablePushNotifications = false;
  
  // UI Configuration
  static const double defaultPadding = 16.0;
  static const double defaultRadius = 8.0;
  static const Duration animationDuration = Duration(milliseconds: 300);
  
  // Cart Configuration
  static const int maxCartItems = 100;
  static const double minimumOrderAmount = 10.0;
  
  // Search Configuration
  static const int searchDebounceMs = 500;
  static const int maxSearchResults = 50;
  
  // Image Configuration
  static const String defaultProductImage = 'assets/images/placeholder.png';
  static const double productImageAspectRatio = 1.0;
}
```

## Environment Variables

Create a `.env` file in the project root:

```env
# App Configuration
APP_NAME=Pick & Pay
APP_VERSION=1.0.0
APP_DESCRIPTION=A modern e-commerce mobile application

# Firebase Configuration
FIREBASE_API_KEY=your_api_key_here
FIREBASE_PROJECT_ID=pick-and-pay-139f1
FIREBASE_MESSAGING_SENDER_ID=your_sender_id
FIREBASE_APP_ID=your_app_id
FIREBASE_STORAGE_BUCKET=pick-and-pay-139f1.appspot.com

# Development Configuration
DEBUG_MODE=true
LOG_LEVEL=debug
ENABLE_ANALYTICS=false

# Production Configuration
PRODUCTION_API_URL=https://api.pickandpay.com
PRODUCTION_FIREBASE_PROJECT_ID=pick-and-pay-prod
```

## Security Configuration

### Password Policy
```dart
class PasswordPolicy {
  static const int minLength = 8;
  static const int maxLength = 128;
  static const bool requireUppercase = true;
  static const bool requireLowercase = true;
  static const bool requireNumbers = true;
  static const bool requireSpecialChars = true;
  
  static String? validatePassword(String password) {
    if (password.length < minLength) {
      return 'Password must be at least $minLength characters long';
    }
    if (password.length > maxLength) {
      return 'Password must be less than $maxLength characters';
    }
    if (requireUppercase && !password.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain at least one uppercase letter';
    }
    if (requireLowercase && !password.contains(RegExp(r'[a-z]'))) {
      return 'Password must contain at least one lowercase letter';
    }
    if (requireNumbers && !password.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain at least one number';
    }
    if (requireSpecialChars && !password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      return 'Password must contain at least one special character';
    }
    return null;
  }
}
```

## Performance Configuration

### Database Configuration
```dart
class DatabaseConfig {
  static const int maxQueryResults = 50;
  static const Duration queryTimeout = Duration(seconds: 30);
  static const bool enableOfflinePersistence = true;
  static const int maxOfflineCacheSize = 100 * 1024 * 1024; // 100MB
  
  static const List<String> indexedFields = [
    'products.category',
    'products.price',
    'products.rating',
    'orders.userId',
    'orders.createdAt',
  ];
}
```

## Troubleshooting

### Common Issues

1. **"Firebase not initialized"**:
   - Check `main.dart` initialization
   - Verify `firebase_options.dart` configuration
   - Run `flutter clean` and `flutter pub get`

2. **"Google Sign-in not working"**:
   - Verify SHA-1 fingerprint is added to Firebase
   - Check `google-services.json` is in correct location
   - Ensure Google Sign-in is enabled in Firebase Console

3. **"Firestore permission denied"**:
   - Check security rules
   - Verify user is authenticated
   - Check collection/document paths

4. **"Build errors"**:
   - Update dependencies: `flutter pub upgrade`
   - Clean build: `flutter clean`
   - Check platform-specific configuration

### Debug Commands

```bash
# Check Firebase configuration
flutterfire configure

# Verify Firebase setup
flutter doctor

# Test Firebase connection
flutter run --verbose

# Clean and rebuild
flutter clean
flutter pub get
flutter run
```

## Next Steps

After configuration:

1. **Test all authentication flows**
2. **Add sample data** to your database
3. **Customize security rules** for your needs
4. **Set up monitoring** and alerts
5. **Plan for scaling** as your app grows

This configuration guide provides all the necessary settings to get your Pick & Pay Flutter app running in development and production environments.
