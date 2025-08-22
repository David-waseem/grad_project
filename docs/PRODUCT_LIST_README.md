# Product List Screen

This document describes the Product List Screen functionality added to the Pick & Pay Flutter app.

## Features

### 1. Product List Screen (`lib/screens/product_list_screen.dart`)
- **Search Functionality**: Real-time search through products
- **Category Filtering**: Filter products by category (All Products, Electronics, Fashion, Groceries, etc.)
- **Product Grid**: 2-column grid layout displaying products with images, names, prices, and ratings
- **Filter & Sort**: Placeholder buttons for future filtering and sorting functionality
- **Responsive Design**: Modern UI with clean design matching the app's theme
- **Product Navigation**: Tap any product card to view detailed product information

### 2. Product Detail Screen (`lib/screens/product_detail_screen.dart`)
- **Image Carousel**: Large product image with navigation indicators
- **Product Information**: Complete product details including name, price, rating, and reviews
- **Description Section**: Detailed product description with features and specifications
- **Availability Status**: Real-time stock status indicator
- **Add to Cart**: Fixed bottom button for adding products to cart
- **Responsive Design**: Clean, modern UI matching the app's design language

### 2. Product Model (`lib/models/product_model.dart`)
- Complete product data structure with all necessary fields
- Firebase Firestore integration
- Support for product images, ratings, categories, and inventory

### 3. Product Service (`lib/services/product_service.dart`)
- Firebase Firestore operations for products
- Search functionality
- Category-based filtering
- Sample product data for testing

## How to Use

### Navigation
1. **From Home Screen**: Tap the search bar or the search icon in the bottom navigation
2. **Direct Route**: Navigate to `/products` route

### Adding Sample Products
1. On the home screen, scroll down to find the "Add Sample Products" button
2. Tap the button to add sample products to your Firebase database
3. The products will appear in the product list screen

### Using the Product List Screen
1. **Search**: Type in the search bar to find specific products
2. **Categories**: Tap on category buttons to filter products
3. **Products**: Tap on any product card to view detailed product information

### Using the Product Detail Screen
1. **View Product**: See large product image, name, price, and rating
2. **Read Description**: Scroll to view detailed product description and features
3. **Check Availability**: See real-time stock status
4. **Add to Cart**: Tap the "Add to Cart" button to add the product to your cart

## Sample Products Included
- Premium Leather Tote Bag ($129.99) - Featured product with detailed description
- Smartwatch Pro X ($299.99)
- Organic Fresh Apples (1kg) ($3.50)
- Premium Coffee Maker ($75.00)
- Cozy Knit Throw Blanket ($45.00)
- Noise-Cancelling Headphones ($180.00)
- Stainless Steel Water Bottle ($20.00)
- Ergonomic Office Chair ($350.00)

## File Structure
```
lib/
├── models/
│   └── product_model.dart
├── screens/
│   ├── product_list_screen.dart
│   └── product_detail_screen.dart
├── services/
│   └── product_service.dart
└── widgets/
    └── add_sample_products_button.dart
```

## Firebase Setup
Make sure your Firebase project has Firestore enabled and the following collection:
- `products` - Collection for storing product data

## Future Enhancements
- Product detail screen
- Shopping cart functionality
- Advanced filtering (price range, rating, etc.)
- Sorting options (price, rating, name, etc.)
- Wishlist functionality
- Product reviews and ratings
