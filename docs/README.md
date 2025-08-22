# Pick & Pay Mobile App

A Flutter mobile application for the Pick & Pay e-commerce platform with modern login and registration screens.

## Features

- **Login Screen**: Clean interface with email/password authentication
- **Registration Screen**: Complete user registration form with validation
- **Modern UI**: Teal color scheme with clean, minimalist design
- **Form Validation**: Comprehensive input validation for all fields
- **Responsive Design**: Optimized for mobile devices

## Setup Instructions

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Add Background Pattern Image
Replace the placeholder file `assets/images/dotted_pattern.png` with an actual PNG image of a subtle dotted pattern. The image should be:
- Light gray in color
- Subtle enough to not interfere with text readability
- Seamlessly tileable for background use

### 3. Run the App
```bash
flutter run
```

## Screen Descriptions

### Login Screen
- Email and password input fields with validation
- Google sign-in option
- Phone number login link
- Navigation to registration screen
- Clean, modern design with teal accent colors

### Registration Screen
- Full name, email, password, and confirm password fields
- Phone number and delivery address inputs
- Form validation with error messages
- Password visibility toggle
- Responsive layout with scroll support

## Project Structure

```
lib/
├── main.dart              # App entry point
└── screens/
    ├── login_screen.dart  # Login screen implementation
    └── register_screen.dart # Registration screen implementation
```

## Dependencies

- Flutter SDK
- Material Design components
- No additional external dependencies required

## Development Notes

- The app uses Material 3 design system
- Teal color scheme (#008080) for branding consistency
- Form validation includes email format checking and password matching
- Placeholder implementations for authentication logic (marked with TODO comments)
- Responsive design that works on various screen sizes
