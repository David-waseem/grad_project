# Firebase Configuration Guide - Pick & Pay App

This comprehensive guide will help you set up and configure Firebase for the Pick & Pay Flutter application.

## Overview

The Pick & Pay app uses Firebase for:
- **Authentication** (Email/Password, Google Sign-in)
- **Firestore Database** (User data, products, orders)
- **Real-time data synchronization**
- **User session management**

## Prerequisites

1. **Google Account** with Firebase access
2. **Flutter SDK** installed and configured
3. **Firebase CLI** (optional but recommended)
4. **Android Studio** or **VS Code** with Flutter extensions

## Step 1: Firebase Project Setup

### 1.1 Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click **"Create a project"** or **"Add project"**
3. Enter project name: `pick-and-pay-139f1` (or your preferred name)
4. Enable Google Analytics (recommended)
5. Choose analytics account or create new one
6. Click **"Create project"**

### 1.2 Project Configuration

1. In Firebase Console, go to **Project Settings** (gear icon)
2. Note down your **Project ID** (e.g., `pick-and-pay-139f1`)
3. This will be used in your Firebase configuration

## Step 2: Firebase Authentication Setup

### 2.1 Enable Authentication Methods

1. In Firebase Console, go to **Authentication** > **Sign-in method**
2. Enable the following providers:

#### Email/Password Authentication
1. Click on **"Email/Password"**
2. Toggle **"Enable"** to ON
3. Enable **"Email link (passwordless sign-in)"** (optional)
4. Click **"Save"**

#### Google Sign-in
1. Click on **"Google"**
2. Toggle **"Enable"** to ON
3. Add your **Project support email**
4. Click **"Save"**

### 2.2 Configure Google Sign-in (Android)

1. **Get SHA-1 Fingerprint**:
   ```bash
   cd android
   ./gradlew signingReport
   ```
   Look for the SHA-1 fingerprint in the output.

2. **Add SHA-1 to Firebase**:
   - Go to Firebase Console > Project Settings
   - Scroll to **"Your apps"** section
   - Click on your Android app
   - Click **"Add fingerprint"**
   - Paste your SHA-1 fingerprint

## Step 3: Firestore Database Setup

### 3.1 Create Firestore Database

1. In Firebase Console, go to **Firestore Database**
2. Click **"Create database"**
3. Choose **"Start in test mode"** (for development)
4. Select a location (choose closest to your users)
5. Click **"Done"**

### 3.2 Configure Security Rules

Update your Firestore security rules in the Firebase Console:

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
    
    // Allow authenticated users to read public data
    match /{document=**} {
      allow read: if request.auth != null;
    }
  }
}
```

## Step 4: Flutter Firebase Configuration

### 4.1 Install Firebase CLI (Optional but Recommended)

```bash
npm install -g firebase-tools
firebase login
```

### 4.2 Configure Firebase in Flutter

1. **Install FlutterFire CLI**:
   ```bash
   dart pub global activate flutterfire_cli
   ```

2. **Configure Firebase for your app**:
   ```bash
   flutterfire configure --project=pick-and-pay-139f1
   ```

3. **This will create/update** `lib/firebase_options.dart`

### 4.3 Manual Configuration (Alternative)

If you prefer manual configuration, update `lib/firebase_options.dart`:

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
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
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

## Step 5: Platform-Specific Setup

### 5.1 Android Configuration

1. **Download `google-services.json`**:
   - Go to Firebase Console > Project Settings
   - Scroll to **"Your apps"** section
   - Click on your Android app
   - Download `google-services.json`

2. **Place the file**:
   - Put `google-services.json` in `android/app/`

3. **Update `android/build.gradle`**:
   ```gradle
   buildscript {
       dependencies {
           classpath 'com.google.gms:google-services:4.3.15'
       }
   }
   ```

4. **Update `android/app/build.gradle`**:
   ```gradle
   apply plugin: 'com.google.gms.google-services'
   
   android {
       defaultConfig {
           applicationId "com.example.pickandpay1"
           minSdkVersion 21
           targetSdkVersion 33
       }
   }
   ```

### 5.2 iOS Configuration

1. **Download `GoogleService-Info.plist`**:
   - Go to Firebase Console > Project Settings
   - Scroll to **"Your apps"** section
   - Click on your iOS app
   - Download `GoogleService-Info.plist`

2. **Add to Xcode project**:
   - Open `ios/Runner.xcworkspace` in Xcode
   - Drag `GoogleService-Info.plist` into the Runner folder
   - Make sure it's added to the Runner target

3. **Update `ios/Podfile`**:
   ```ruby
   platform :ios, '12.0'
   ```

### 5.3 Web Configuration

1. **Web configuration is automatically handled** by `firebase_options.dart`
2. **No additional setup required** for web deployment

## Step 6: Initialize Firebase in Flutter

### 6.1 Update `lib/main.dart`

Ensure Firebase is properly initialized:

```dart
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(MyApp());
}
```

### 6.2 Verify Dependencies

Ensure these dependencies are in `pubspec.yaml`:

```yaml
dependencies:
  firebase_core: ^3.15.2
  firebase_auth: ^5.7.0
  cloud_firestore: ^5.6.12
  google_sign_in: ^6.2.1
```

## Step 7: Database Schema Setup

### 7.1 Create Collections

The app uses the following Firestore collections:

#### Users Collection
```javascript
users/{userId}
{
  uid: string,
  email: string,
  displayName: string,
  phoneNumber: string,
  address: string,
  createdAt: timestamp,
  lastLoginAt: timestamp
}
```

#### Products Collection
```javascript
products/{productId}
{
  id: string,
  name: string,
  description: string,
  price: number,
  category: string,
  imageUrl: string,
  rating: number,
  reviewCount: number,
  inStock: boolean,
  createdAt: timestamp
}
```

#### Orders Collection
```javascript
orders/{orderId}
{
  id: string,
  userId: string,
  items: array,
  totalAmount: number,
  status: string,
  createdAt: timestamp,
  updatedAt: timestamp
}
```

#### Cart Collection
```javascript
carts/{userId}/items/{itemId}
{
  productId: string,
  quantity: number,
  price: number,
  addedAt: timestamp
}
```

### 7.2 Add Sample Data

Use the "Add Sample Products" feature in the app to populate your database with test data.

## Step 8: Testing Firebase Integration

### 8.1 Test Authentication

1. **Run the app**: `flutter run`
2. **Test registration**: Create a new user account
3. **Test login**: Sign in with the created account
4. **Test Google Sign-in**: Try signing in with Google
5. **Test logout**: Verify logout functionality

### 8.2 Test Firestore

1. **Add sample products**: Use the app's sample data feature
2. **Browse products**: Navigate through the product list
3. **View product details**: Check individual product pages
4. **Add to cart**: Test shopping cart functionality

## Step 9: Production Configuration

### 9.1 Update Security Rules

For production, update Firestore security rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Stricter rules for production
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    match /products/{productId} {
      allow read: if true; // Public read access
      allow write: if request.auth != null && request.auth.token.admin == true;
    }
    
    match /orders/{orderId} {
      allow read, write: if request.auth != null && 
        request.auth.uid == resource.data.userId;
    }
  }
}
```

### 9.2 Enable Authentication Methods

1. **Email verification**: Enable email verification in Firebase Console
2. **Phone verification**: Enable phone number verification if needed
3. **Password policies**: Configure password strength requirements

### 9.3 Monitoring and Analytics

1. **Enable Crashlytics**: For crash reporting
2. **Enable Analytics**: For user behavior tracking
3. **Set up alerts**: For authentication failures and errors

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
```

## Security Best Practices

1. **Never commit sensitive data** to version control
2. **Use environment variables** for API keys in production
3. **Implement proper authentication** checks
4. **Regularly update dependencies**
5. **Monitor Firebase usage** and costs
6. **Backup your data** regularly

## Next Steps

After Firebase setup:

1. **Test all authentication flows**
2. **Add sample data** to your database
3. **Customize security rules** for your needs
4. **Set up monitoring** and alerts
5. **Plan for scaling** as your app grows

## Support Resources

- [Firebase Documentation](https://firebase.google.com/docs)
- [FlutterFire Documentation](https://firebase.flutter.dev/)
- [Firebase Console](https://console.firebase.google.com/)
- [Firebase Support](https://firebase.google.com/support)

## Configuration Files Reference

- `firebase.json` - Firebase project configuration
- `firestore.rules` - Firestore security rules
- `firestore.indexes.json` - Firestore indexes
- `database.rules.json` - Realtime Database rules (if used)
- `lib/firebase_options.dart` - Flutter Firebase configuration
