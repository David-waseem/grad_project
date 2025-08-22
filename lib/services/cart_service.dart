import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/cart_item_model.dart';
import '../models/product_model.dart';
import 'product_service.dart';

class CartService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final ProductService _productService = ProductService();

  String get _userId => _auth.currentUser?.uid ?? '';

  // Get user's cart items
  Stream<List<CartItemModel>> getCartItems() {
    if (_userId.isEmpty) return Stream.value([]);

    return _firestore
        .collection('users')
        .doc(_userId)
        .collection('cart')
        .snapshots()
        .asyncMap((snapshot) async {
      List<CartItemModel> cartItems = [];
      
      for (var doc in snapshot.docs) {
        try {
          final productId = doc.data()['productId'] as String;
          final product = await _productService.getProductById(productId);
          
          if (product != null) {
            cartItems.add(CartItemModel.fromMap(doc.data(), doc.id, product));
          }
        } catch (e) {
          print('Error loading cart item: $e');
        }
      }
      
      return cartItems;
    });
  }

  // Add item to cart
  Future<void> addToCart(ProductModel product, {int quantity = 1}) async {
    if (_userId.isEmpty) return;

    try {
      // Check if item already exists in cart
      final existingDoc = await _firestore
          .collection('users')
          .doc(_userId)
          .collection('cart')
          .where('productId', isEqualTo: product.id)
          .get();

      if (existingDoc.docs.isNotEmpty) {
        // Update existing item quantity
        final docId = existingDoc.docs.first.id;
        final currentQuantity = existingDoc.docs.first.data()['quantity'] ?? 0;
        
        await _firestore
            .collection('users')
            .doc(_userId)
            .collection('cart')
            .doc(docId)
            .update({
          'quantity': currentQuantity + quantity,
          'updatedAt': Timestamp.now(),
        });
      } else {
        // Add new item to cart
        await _firestore
            .collection('users')
            .doc(_userId)
            .collection('cart')
            .add({
          'productId': product.id,
          'quantity': quantity,
          'addedAt': Timestamp.now(),
          'updatedAt': Timestamp.now(),
        });
      }
    } catch (e) {
      print('Error adding to cart: $e');
      rethrow;
    }
  }

  // Update item quantity
  Future<void> updateQuantity(String cartItemId, int quantity) async {
    if (_userId.isEmpty) return;

    try {
      if (quantity <= 0) {
        await removeFromCart(cartItemId);
      } else {
        await _firestore
            .collection('users')
            .doc(_userId)
            .collection('cart')
            .doc(cartItemId)
            .update({
          'quantity': quantity,
          'updatedAt': Timestamp.now(),
        });
      }
    } catch (e) {
      print('Error updating quantity: $e');
      rethrow;
    }
  }

  // Remove item from cart
  Future<void> removeFromCart(String cartItemId) async {
    if (_userId.isEmpty) return;

    try {
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('cart')
          .doc(cartItemId)
          .delete();
    } catch (e) {
      print('Error removing from cart: $e');
      rethrow;
    }
  }

  // Clear entire cart
  Future<void> clearCart() async {
    if (_userId.isEmpty) return;

    try {
      final cartSnapshot = await _firestore
          .collection('users')
          .doc(_userId)
          .collection('cart')
          .get();

      for (var doc in cartSnapshot.docs) {
        await doc.reference.delete();
      }
    } catch (e) {
      print('Error clearing cart: $e');
      rethrow;
    }
  }

  // Get cart total
  Future<double> getCartTotal() async {
    if (_userId.isEmpty) return 0.0;

    try {
      final cartItemsStream = getCartItems();
      final cartItems = await cartItemsStream.first;
      double total = 0.0;
      for (var item in cartItems) {
        total += item.totalPrice;
      }
      return total;
    } catch (e) {
      print('Error calculating cart total: $e');
      return 0.0;
    }
  }

  // Get cart item count
  Future<int> getCartItemCount() async {
    if (_userId.isEmpty) return 0;

    try {
      final cartItemsStream = getCartItems();
      final cartItems = await cartItemsStream.first;
      int totalCount = 0;
      for (var item in cartItems) {
        totalCount += item.quantity;
      }
      return totalCount;
    } catch (e) {
      print('Error calculating cart count: $e');
      return 0;
    }
  }
}
