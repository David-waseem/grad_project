# Pick & Pay App - Project Structure & Architecture

This document provides a comprehensive overview of the Pick & Pay Flutter application's project structure, architecture, and organization.

## Project Overview

The Pick & Pay app is a Flutter-based e-commerce mobile application that provides:
- User authentication and registration
- Product browsing and search
- Shopping cart functionality
- Order management
- Payment processing
- User profile management

## Directory Structure

```
pickandpay1/
├── lib/                           # Main application code
│   ├── main.dart                  # Application entry point
│   ├── firebase_options.dart      # Firebase configuration
│   ├── models/                    # Data models and entities
│   ├── screens/                   # UI screens and pages
│   ├── services/                  # Business logic and API services
│   ├── widgets/                   # Reusable UI components
│   └── examples/                  # Example code and utilities
├── assets/                        # Static assets
│   └── images/                    # Images and graphics
├── android/                       # Android-specific configuration
├── ios/                          # iOS-specific configuration
├── web/                          # Web-specific configuration
├── windows/                      # Windows-specific configuration
├── macos/                        # macOS-specific configuration
├── linux/                        # Linux-specific configuration
├── test/                         # Test files
├── pubspec.yaml                  # Dependencies and project configuration
├── firebase.json                 # Firebase project configuration
├── firestore.rules               # Firestore security rules
├── firestore.indexes.json        # Firestore indexes
├── database.rules.json           # Realtime Database rules
└── README.md                     # Project overview
```

## Core Architecture

### 1. Main Application (`lib/main.dart`)

The main entry point of the application that:
- Initializes Firebase
- Sets up the app theme and configuration
- Handles routing and navigation
- Manages global state

### 2. Data Models (`lib/models/`)

Contains data structures and entities used throughout the application:

#### Product Model (`product_model.dart`)
```dart
class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String category;
  final String imageUrl;
  final double rating;
  final int reviewCount;
  final bool inStock;
  final DateTime createdAt;
}
```

#### User Model (`user_model.dart`)
```dart
class User {
  final String uid;
  final String email;
  final String displayName;
  final String phoneNumber;
  final String address;
  final DateTime createdAt;
  final DateTime lastLoginAt;
}
```

#### Order Model (`order_model.dart`)
```dart
class Order {
  final String id;
  final String userId;
  final List<OrderItem> items;
  final double totalAmount;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
}
```

### 3. UI Screens (`lib/screens/`)

The application contains the following screens:

#### Authentication Screens
- **`login_screen.dart`** - User login with email/password and Google Sign-in
- **`register_screen.dart`** - User registration form
- **`forgot_password_screen.dart`** - Password recovery

#### Main Application Screens
- **`home_screen.dart`** - Main dashboard with featured products and categories
- **`product_list_screen.dart`** - Product catalog with search and filtering
- **`product_detail_screen.dart`** - Detailed product information
- **`categories_screen.dart`** - Product category browsing
- **`shopping_cart_screen.dart`** - Shopping cart management
- **`checkout_screen.dart`** - Order checkout process
- **`order_confirmation_screen.dart`** - Order confirmation
- **`payment_processing_screen.dart`** - Payment processing

### 4. Services (`lib/services/`)

Business logic and external service integrations:

#### Authentication Service (`auth_service.dart`)
- User registration and login
- Google Sign-in integration
- Password reset functionality
- Session management

#### Product Service (`product_service.dart`)
- Product data management
- Search and filtering
- Category management
- Sample data generation

#### Cart Service (`cart_service.dart`)
- Shopping cart operations
- Add/remove items
- Quantity management
- Price calculations

#### Order Service (`order_service.dart`)
- Order creation and management
- Order status tracking
- Order history

### 5. Widgets (`lib/widgets/`)

Reusable UI components:

#### Common Widgets
- **`add_sample_products_button.dart`** - Button to add sample products
- **`product_card.dart`** - Product display card
- **`loading_widget.dart`** - Loading indicator
- **`error_widget.dart`** - Error display widget

## Firebase Integration

### Database Collections

#### Users Collection (`users/{userId}`)
```javascript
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

#### Products Collection (`products/{productId}`)
```javascript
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

#### Orders Collection (`orders/{orderId}`)
```javascript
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

#### Cart Collection (`carts/{userId}/items/{itemId}`)
```javascript
{
  productId: string,
  quantity: number,
  price: number,
  addedAt: timestamp
}
```

### Security Rules

The application uses Firestore security rules to ensure data protection:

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

## State Management

The application uses a combination of:
- **Provider Pattern** for global state management
- **StreamBuilder** for real-time data updates
- **FutureBuilder** for async operations
- **Local state** for component-specific state

## Navigation Structure

```
App Entry
├── Authentication Flow
│   ├── Login Screen
│   ├── Register Screen
│   └── Forgot Password Screen
└── Main App Flow
    ├── Home Screen
    │   ├── Product List Screen
    │   │   └── Product Detail Screen
    │   ├── Categories Screen
    │   └── Shopping Cart Screen
    │       └── Checkout Screen
    │           └── Payment Processing Screen
    │               └── Order Confirmation Screen
    └── Profile Management
```

## Dependencies

### Core Dependencies
```yaml
dependencies:
  flutter:
    sdk: flutter
  firebase_core: ^3.15.2
  firebase_auth: ^5.7.0
  cloud_firestore: ^5.6.12
  google_sign_in: ^6.2.1
  shared_preferences: ^2.2.2
  cupertino_icons: ^1.0.8
```

### Development Dependencies
```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^5.0.0
```

## Platform Support

The application supports multiple platforms:

### Mobile Platforms
- **Android** (API level 21+)
- **iOS** (iOS 12.0+)

### Desktop Platforms
- **Windows**
- **macOS**
- **Linux**

### Web Platform
- **Web** (Chrome, Firefox, Safari, Edge)

## Configuration Files

### Firebase Configuration
- **`firebase.json`** - Firebase project settings
- **`firestore.rules`** - Firestore security rules
- **`firestore.indexes.json`** - Database indexes
- **`database.rules.json`** - Realtime Database rules

### Flutter Configuration
- **`pubspec.yaml`** - Dependencies and project metadata
- **`analysis_options.yaml`** - Dart analyzer configuration
- **`.gitignore`** - Git ignore rules

### Platform-Specific Configuration
- **`android/`** - Android build and configuration files
- **`ios/`** - iOS build and configuration files
- **`web/`** - Web-specific configuration

## Development Workflow

### 1. Local Development
```bash
# Install dependencies
flutter pub get

# Run in debug mode
flutter run

# Run with hot reload
flutter run --hot
```

### 2. Testing
```bash
# Run unit tests
flutter test

# Run integration tests
flutter test integration_test/
```

### 3. Building
```bash
# Build for Android
flutter build apk --release

# Build for iOS
flutter build ios --release

# Build for Web
flutter build web --release
```

## Code Organization Principles

### 1. Separation of Concerns
- **Models**: Data structures and business entities
- **Services**: Business logic and external integrations
- **Screens**: UI presentation and user interaction
- **Widgets**: Reusable UI components

### 2. Single Responsibility Principle
- Each class has a single, well-defined responsibility
- Services handle specific domains (auth, products, cart)
- Widgets are focused and reusable

### 3. Dependency Injection
- Services are injected where needed
- Firebase services are centralized
- Configuration is externalized

### 4. Error Handling
- Comprehensive error handling throughout the app
- User-friendly error messages
- Graceful degradation for network issues

## Performance Considerations

### 1. Image Optimization
- Images are optimized for mobile devices
- Lazy loading for product images
- Caching strategies for frequently accessed data

### 2. Database Optimization
- Efficient Firestore queries
- Proper indexing for search functionality
- Pagination for large datasets

### 3. State Management
- Minimal state updates
- Efficient widget rebuilds
- Memory management for large lists

## Security Considerations

### 1. Authentication
- Secure user authentication with Firebase Auth
- Password strength requirements
- Session management

### 2. Data Protection
- Firestore security rules
- User data isolation
- Input validation and sanitization

### 3. API Security
- Secure API keys management
- HTTPS for all network requests
- Rate limiting considerations

## Future Enhancements

### Planned Features
- Push notifications
- Offline support
- Advanced search and filtering
- User reviews and ratings
- Wishlist functionality
- Social media integration
- Analytics and reporting

### Technical Improvements
- State management migration to Riverpod/Bloc
- Unit and integration test coverage
- Performance optimization
- Accessibility improvements
- Internationalization support

## Contributing Guidelines

### Code Style
- Follow Dart/Flutter style guidelines
- Use meaningful variable and function names
- Add comments for complex logic
- Keep functions small and focused

### Git Workflow
- Use feature branches for new development
- Write descriptive commit messages
- Review code before merging
- Maintain clean git history

### Testing
- Write unit tests for business logic
- Add integration tests for critical flows
- Test on multiple platforms
- Maintain good test coverage

## Documentation

### Code Documentation
- Inline comments for complex logic
- API documentation for public methods
- README files for major components

### User Documentation
- User guides and tutorials
- Feature documentation
- Troubleshooting guides

## Support and Maintenance

### Monitoring
- Firebase Analytics integration
- Error tracking and reporting
- Performance monitoring
- User feedback collection

### Updates
- Regular dependency updates
- Security patches
- Feature updates
- Bug fixes

This project structure provides a solid foundation for a scalable, maintainable, and feature-rich e-commerce application.
