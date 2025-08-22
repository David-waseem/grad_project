import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';

class ProductService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get all products
  Stream<List<ProductModel>> getProducts() {
    return _firestore
        .collection('products')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return ProductModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  // Get products by category
  Stream<List<ProductModel>> getProductsByCategory(String category) {
    if (category == 'All Products') {
      return getProducts();
    }
    
    return _firestore
        .collection('products')
        .where('category', isEqualTo: category)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return ProductModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  // Search products
  Stream<List<ProductModel>> searchProducts(String query) {
    if (query.isEmpty) {
      return getProducts();
    }

    return _firestore
        .collection('products')
        .orderBy('name')
        .startAt([query])
        .endAt([query + '\uf8ff'])
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return ProductModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  // Get product by ID
  Future<ProductModel?> getProductById(String productId) async {
    try {
      final doc = await _firestore.collection('products').doc(productId).get();
      if (doc.exists) {
        final product = ProductModel.fromMap(doc.data()!, doc.id);
        return product;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Add sample products for testing
  Future<void> addSampleProducts() async {
    try {
      final sampleProducts = [
        {
          'name': 'iPhone 15 Pro',
          'description': 'Latest iPhone with advanced camera system and A17 Pro chip',
          'price': 999.99,
          'category': 'Electronics',
          'imageURL': 'https://images.unsplash.com/photo-1592750475338-74b7b21085ab?w=400&h=400&fit=crop&crop=center',
          'rating': 4.8,
          'reviewCount': 125,
          'stock': 50,
          'isAvailable': true,
          'tags': ['smartphone', 'apple', 'camera'],
          'createdAt': Timestamp.now(),
          'updatedAt': Timestamp.now(),
        },
        {
          'name': 'Samsung Galaxy S24',
          'description': 'Premium Android smartphone with AI features',
          'price': 899.99,
          'category': 'Electronics',
          'imageURL': 'https://images.unsplash.com/photo-1610945265064-0e34e5519bbf?w=400&h=400&fit=crop&crop=center',
          'rating': 4.7,
          'reviewCount': 98,
          'stock': 45,
          'isAvailable': true,
          'tags': ['smartphone', 'android', 'samsung'],
          'createdAt': Timestamp.now(),
          'updatedAt': Timestamp.now(),
        },
        {
          'name': 'Nike Air Max 270',
          'description': 'Comfortable running shoes with Air Max technology',
          'price': 129.99,
          'category': 'Clothing',
          'imageURL': 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=400&h=400&fit=crop&crop=center',
          'rating': 4.6,
          'reviewCount': 234,
          'stock': 100,
          'isAvailable': true,
          'tags': ['shoes', 'nike', 'running'],
          'createdAt': Timestamp.now(),
          'updatedAt': Timestamp.now(),
        },
        {
          'name': 'Adidas Ultraboost 22',
          'description': 'High-performance running shoes with Boost technology',
          'price': 179.99,
          'category': 'Clothing',
          'imageURL': 'https://images.unsplash.com/photo-1608231387042-66d1773070a5?w=400&h=400&fit=crop&crop=center',
          'rating': 4.5,
          'reviewCount': 156,
          'stock': 75,
          'isAvailable': true,
          'tags': ['shoes', 'adidas', 'running'],
          'createdAt': Timestamp.now(),
          'updatedAt': Timestamp.now(),
        },
        {
          'name': 'MacBook Pro 16"',
          'description': 'Professional laptop with M3 Pro chip and Liquid Retina display',
          'price': 2499.99,
          'category': 'Electronics',
          'imageURL': 'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=400&h=400&fit=crop&crop=center',
          'rating': 4.9,
          'reviewCount': 89,
          'stock': 25,
          'isAvailable': true,
          'tags': ['laptop', 'apple', 'macbook'],
          'createdAt': Timestamp.now(),
          'updatedAt': Timestamp.now(),
        },
        {
          'name': 'Sony WH-1000XM5',
          'description': 'Premium noise-canceling wireless headphones',
          'price': 349.99,
          'category': 'Electronics',
          'imageURL': 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=400&h=400&fit=crop&crop=center',
          'rating': 4.8,
          'reviewCount': 203,
          'stock': 60,
          'isAvailable': true,
          'tags': ['headphones', 'sony', 'wireless'],
          'createdAt': Timestamp.now(),
          'updatedAt': Timestamp.now(),
        },
        {
          'name': 'Levi\'s 501 Original Jeans',
          'description': 'Classic straight-fit jeans in blue denim',
          'price': 89.99,
          'category': 'Clothing',
          'imageURL': 'https://images.unsplash.com/photo-1542272604-787c3835535d?w=400&h=400&fit=crop&crop=center',
          'rating': 4.4,
          'reviewCount': 445,
          'stock': 200,
          'isAvailable': true,
          'tags': ['jeans', 'levis', 'denim'],
          'createdAt': Timestamp.now(),
          'updatedAt': Timestamp.now(),
        },
        {
          'name': 'Uniqlo Cotton T-Shirt',
          'description': 'Comfortable cotton t-shirt in various colors',
          'price': 19.99,
          'category': 'Clothing',
          'imageURL': 'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=400&h=400&fit=crop&crop=center',
          'rating': 4.3,
          'reviewCount': 678,
          'stock': 300,
          'isAvailable': true,
          'tags': ['tshirt', 'cotton', 'casual'],
          'createdAt': Timestamp.now(),
          'updatedAt': Timestamp.now(),
        },
      ];

      for (final productData in sampleProducts) {
        final docRef = await _firestore.collection('products').add(productData);
      }
      
    } catch (e) {
      rethrow;
    }
  }
}
