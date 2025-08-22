# Firebase Setup Guide for Pick & Pay App

This guide will help you set up Firebase Authentication and Firestore for your Flutter app.

## Prerequisites

1. A Firebase project (already created: `pick-and-pay-139f1`)
2. Flutter SDK installed
3. Firebase CLI installed (optional but recommended)

## Step 1: Configure Firebase Authentication

1. Go to the [Firebase Console](https://console.firebase.google.com/)
2. Select your project: `pick-and-pay-139f1`
3. Navigate to **Authentication** > **Sign-in method**
4. Enable the following sign-in providers:
   - **Email/Password**: Enable and configure
   - **Google**: Enable and configure (for Google Sign-in)

### For Google Sign-in:
1. In the Google sign-in provider settings, add your app's SHA-1 fingerprint
2. Download the `google-services.json` file for Android
3. For iOS, download the `GoogleService-Info.plist` file

## Step 2: Configure Firestore Database

1. In Firebase Console, go to **Firestore Database**
2. Create a database if not already created
3. Start in test mode (for development)
4. Set up security rules (see `firestore.rules` file)

## Step 3: Update Firebase Configuration

1. Replace the placeholder values in `lib/firebase_options.dart` with your actual Firebase configuration:

```dart
// Example for Android
static const FirebaseOptions android = FirebaseOptions(
  apiKey: 'your-actual-api-key',
  appId: 'your-actual-app-id',
  messagingSenderId: 'your-sender-id',
  projectId: 'pick-and-pay-139f1',
  storageBucket: 'pick-and-pay-139f1.appspot.com',
);
```

2. For each platform (Android, iOS, Web), you'll need to:
   - Get the configuration from Firebase Console
   - Replace the placeholder values in `firebase_options.dart`

## Step 4: Platform-Specific Setup

### Android Setup
1. Place `google-services.json` in `android/app/`
2. Update `android/build.gradle`:
```gradle
buildscript {
    dependencies {
        classpath 'com.google.gms:google-services:4.3.15'
    }
}
```

3. Update `android/app/build.gradle`:
```gradle
apply plugin: 'com.google.gms.google-services'
```

### iOS Setup
1. Place `GoogleService-Info.plist` in `ios/Runner/`
2. Add it to your Xcode project

### Web Setup
1. The web configuration is already included in `firebase_options.dart`

## Step 5: Firestore Security Rules

Update your Firestore security rules in the Firebase Console:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can read and write their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Allow authenticated users to read public data
    match /{document=**} {
      allow read: if request.auth != null;
    }
  }
}
```

## Step 6: Test the Integration

1. Run the app: `flutter run`
2. Try registering a new user
3. Try logging in with the registered user
4. Test Google Sign-in (if configured)

## Features Implemented

### Authentication Features:
- ✅ Email/Password registration and login
- ✅ Google Sign-in
- ✅ Password reset functionality
- ✅ User session management
- ✅ Automatic navigation based on auth state

### Firestore Integration:
- ✅ User data storage in Firestore
- ✅ User profile management
- ✅ Login history tracking
- ✅ Secure data access rules

### UI Features:
- ✅ Loading states during authentication
- ✅ Error handling and user feedback
- ✅ Responsive design
- ✅ User profile display
- ✅ Logout functionality

## Troubleshooting

### Common Issues:

1. **"Firebase not initialized" error**:
   - Make sure Firebase is properly initialized in `main.dart`
   - Check that `firebase_options.dart` has correct configuration

2. **Google Sign-in not working**:
   - Verify SHA-1 fingerprint is added to Firebase project
   - Check that `google-services.json` is in the correct location
   - Ensure Google Sign-in is enabled in Firebase Console

3. **Firestore permission denied**:
   - Check Firestore security rules
   - Verify user is authenticated before accessing data

4. **Build errors**:
   - Run `flutter clean` and `flutter pub get`
   - Check that all dependencies are properly installed

## Next Steps

After completing the setup:

1. Test all authentication flows
2. Customize the UI to match your brand
3. Add additional user profile fields as needed
4. Implement additional features like:
   - Phone number verification
   - Email verification
   - Social media login (Facebook, Twitter, etc.)
   - User profile editing
   - Password change functionality

## Support

If you encounter any issues:
1. Check the Firebase Console for error logs
2. Verify your configuration matches the Firebase project
3. Test with a simple Firebase app first
4. Consult Firebase documentation for platform-specific issues
