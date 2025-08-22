import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/category_model.dart';

class CategoryService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get all categories
  Stream<List<CategoryModel>> getCategories() {
    return _firestore
        .collection('categories')
        .orderBy('name')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return CategoryModel.fromFirestore(doc);
      }).toList();
    });
  }

  // Get categories as Future (for one-time fetching)
  Future<List<CategoryModel>> getCategoriesFuture() async {
    try {
      final snapshot = await _firestore
          .collection('categories')
          .orderBy('name')
          .get();
      
      return snapshot.docs.map((doc) {
        return CategoryModel.fromFirestore(doc);
      }).toList();
    } catch (e) {
      print('Error getting categories: $e');
      return [];
    }
  }

  // Get category by ID
  Future<CategoryModel?> getCategoryById(String categoryId) async {
    try {
      final doc = await _firestore.collection('categories').doc(categoryId).get();
      if (doc.exists) {
        return CategoryModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting category by ID: $e');
      return null;
    }
  }

  // Add new category
  Future<void> addCategory(CategoryModel category) async {
    try {
      await _firestore.collection('categories').add(category.toFirestore());
    } catch (e) {
      print('Error adding category: $e');
      rethrow;
    }
  }

  // Update category
  Future<void> updateCategory(String categoryId, CategoryModel category) async {
    try {
      final updatedData = category.toFirestore();
      updatedData['updatedAt'] = Timestamp.now();
      
      await _firestore.collection('categories').doc(categoryId).update(updatedData);
    } catch (e) {
      print('Error updating category: $e');
      rethrow;
    }
  }

  // Delete category (soft delete by setting isActive to false)
  Future<void> deleteCategory(String categoryId) async {
    try {
      await _firestore.collection('categories').doc(categoryId).update({
        'isActive': false,
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      print('Error deleting category: $e');
      rethrow;
    }
  }

  // Add sample categories for testing
  Future<void> addSampleCategories() async {
    final sampleCategories = [
      {
        'name': 'Electronics',
        'description': 'Latest gadgets and electronic devices',
        'iconURL': 'https://images.unsplash.com/photo-1498049794561-7780e7231661?w=100&h=100&fit=crop&crop=center',
        'isActive': true,
        'createdAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      },
      {
        'name': 'Clothing',
        'description': 'Fashion and apparel for all ages',
        'iconURL': 'https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=100&h=100&fit=crop&crop=center',
        'isActive': true,
        'createdAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      },
      {
        'name': 'Groceries',
        'description': 'Fresh food and household essentials',
        'iconURL': 'https://images.unsplash.com/photo-1542838132-92c53300491e?w=100&h=100&fit=crop&crop=center',
        'isActive': true,
        'createdAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      },
      {
        'name': 'Home & Garden',
        'description': 'Home improvement and garden supplies',
        'iconURL': 'https://images.unsplash.com/photo-1586023492125-27b2c045efd7?w=100&h=100&fit=crop&crop=center',
        'isActive': true,
        'createdAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      },
      {
        'name': 'Sports & Outdoors',
        'description': 'Sports equipment and outdoor gear',
        'iconURL': 'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=100&h=100&fit=crop&crop=center',
        'isActive': true,
        'createdAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      },
      {
        'name': 'Books & Media',
        'description': 'Books, movies, and entertainment',
        'iconURL': 'https://images.unsplash.com/photo-1481627834876-b7833e8f5570?w=100&h=100&fit=crop&crop=center',
        'isActive': true,
        'createdAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      },
    ];

    try {
      for (final category in sampleCategories) {
        await _firestore.collection('categories').add(category);
      }
      print('Sample categories added successfully');
    } catch (e) {
      print('Error adding sample categories: $e');
    }
  }
}
