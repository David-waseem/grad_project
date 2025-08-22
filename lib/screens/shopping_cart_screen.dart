import 'package:flutter/material.dart';
import '../models/cart_item_model.dart';
import '../services/cart_service.dart';
import 'checkout_screen.dart';
import 'home_screen.dart';
import 'product_list_screen.dart';

class ShoppingCartScreen extends StatefulWidget {
  const ShoppingCartScreen({super.key});

  @override
  State<ShoppingCartScreen> createState() => _ShoppingCartScreenState();
}

class _ShoppingCartScreenState extends State<ShoppingCartScreen> {
  final CartService _cartService = CartService();
  List<CartItemModel> _cartItems = [];
  List<CartItemModel> _savedItems = [];
  bool _isLoading = true;
  bool _isUpdating = false;
  double _total = 0.0;
  int _totalItems = 0;
  int _selectedIndex = 2;

  @override
  void initState() {
    super.initState();
    _loadCartItems();
  }

  void _loadCartItems() {
    _cartService.getCartItems().listen((cartItems) {
      if (mounted) {
        setState(() {
          _cartItems = cartItems;
          _isLoading = false;
          _calculateTotals();
        });
      }
    });
  }

  void _calculateTotals() {
    _total = _cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);
    _totalItems = _cartItems.fold(0, (sum, item) => sum + item.quantity);
  }

  Future<void> _updateQuantity(String cartItemId, int newQuantity) async {
    if (_isUpdating) return; // Prevent multiple simultaneous updates
    
    setState(() {
      _isUpdating = true;
    });

    try {
      // Validate quantity
      if (newQuantity <= 0) {
        await _removeItem(cartItemId);
        return;
      }

      // Check stock availability
      final cartItem = _cartItems.firstWhere((item) => item.id == cartItemId);
      if (newQuantity > cartItem.product.stock) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Only ${cartItem.product.stock} items available in stock'),
              backgroundColor: Colors.orange,
              duration: const Duration(seconds: 2),
            ),
          );
        }
        return;
      }

      await _cartService.updateQuantity(cartItemId, newQuantity);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Quantity updated successfully'),
            backgroundColor: Color(0xFF008080),
            duration: Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating quantity: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  Future<void> _removeItem(String cartItemId) async {
    if (_isUpdating) return;

    setState(() {
      _isUpdating = true;
    });

    try {
      final cartItem = _cartItems.firstWhere((item) => item.id == cartItemId);
      
      // Show confirmation dialog
      final shouldRemove = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Remove Item'),
          content: Text('Are you sure you want to remove "${cartItem.product.name}" from your cart?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Remove'),
            ),
          ],
        ),
      );

      if (shouldRemove == true) {
        await _cartService.removeFromCart(cartItemId);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${cartItem.product.name} removed from cart'),
              backgroundColor: const Color(0xFF008080),
              duration: const Duration(seconds: 2),
              action: SnackBarAction(
                label: 'Undo',
                textColor: Colors.white,
                onPressed: () => _addBackToCart(cartItem),
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error removing item: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  Future<void> _addBackToCart(CartItemModel cartItem) async {
    try {
      await _cartService.addToCart(cartItem.product, quantity: cartItem.quantity);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${cartItem.product.name} added back to cart'),
            backgroundColor: const Color(0xFF008080),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error adding item back: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _saveForLater(CartItemModel cartItem) async {
    try {
      // Add to saved items (you might want to implement a separate service for this)
      setState(() {
        _savedItems.add(cartItem);
      });
      
      // Remove from cart
      await _cartService.removeFromCart(cartItem.id);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${cartItem.product.name} saved for later'),
            backgroundColor: const Color(0xFF008080),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving item: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _moveToCart(CartItemModel cartItem) async {
    try {
      await _cartService.addToCart(cartItem.product, quantity: cartItem.quantity);
      
      setState(() {
        _savedItems.removeWhere((item) => item.id == cartItem.id);
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${cartItem.product.name} moved to cart'),
            backgroundColor: const Color(0xFF008080),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error moving item to cart: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _checkout() {
    if (_cartItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your cart is empty'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Check for out of stock items before checkout
    final outOfStockItems = _cartItems.where((item) => item.product.stock <= 0).toList();
    if (outOfStockItems.isNotEmpty) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Out of Stock Items'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('The following items are out of stock:'),
              const SizedBox(height: 8),
              ...outOfStockItems.map((item) => Text('• ${item.product.name}')),
              const SizedBox(height: 8),
              const Text('Please remove these items or save them for later before proceeding to checkout.'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const CheckoutScreen(),
      ),
    );
  }

  void _clearCart() async {
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Cart'),
        content: const Text('Are you sure you want to remove all items from your cart?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );

    if (shouldClear == true) {
      try {
        await _cartService.clearCart();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Cart cleared successfully'),
              backgroundColor: Color(0xFF008080),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error clearing cart: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  void _saveAllForLater() async {
    if (_cartItems.isEmpty) return;

    try {
      setState(() {
        _isUpdating = true;
      });

      // Move all items to saved items
      for (var item in _cartItems) {
        _savedItems.add(item);
      }

      // Clear the cart
      await _cartService.clearCart();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${_cartItems.length} items saved for later'),
            backgroundColor: const Color(0xFF008080),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving items: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  void _moveAllToCart() async {
    if (_savedItems.isEmpty) return;

    try {
      setState(() {
        _isUpdating = true;
      });

      // Move all saved items back to cart
      for (var item in _savedItems) {
        await _cartService.addToCart(item.product, quantity: item.quantity);
      }

      // Clear saved items
      setState(() {
        _savedItems.clear();
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${_savedItems.length} items moved to cart'),
            backgroundColor: const Color(0xFF008080),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error moving items to cart: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });

    // Handle navigation based on selected index
    switch (index) {
      case 0: // Home
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
        break;
      case 1: // Search - already here
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => const ProductListScreen()),
        );
        break;
      case 2: // Cart
        break;
      case 3: // Orders
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Orders feature coming soon!')),
        );
        break;
      case 4: // Profile
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile feature coming soon!')),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _cartItems.isEmpty && _savedItems.isEmpty
                ? _buildEmptyCart()
                : SingleChildScrollView(
                    child: Column(
                      children: [
                        _buildHeader(),
                        _buildCartContent(),
                      ],
                    ),
                  ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back),
          ),
          const Expanded(
            child: Text(
              'Your Cart',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
          if (_cartItems.isNotEmpty || _savedItems.isNotEmpty)
            PopupMenuButton<String>(
              onSelected: (value) {
                switch (value) {
                  case 'clear':
                    _clearCart();
                    break;
                  case 'save_all':
                    _saveAllForLater();
                    break;
                  case 'move_all':
                    _moveAllToCart();
                    break;
                }
              },
              itemBuilder: (context) => [
                if (_cartItems.isNotEmpty) ...[
                  const PopupMenuItem(
                    value: 'save_all',
                    child: Row(
                      children: [
                        Icon(Icons.bookmark_add, color: Color(0xFF008080)),
                        SizedBox(width: 8),
                        Text('Save All for Later', style: TextStyle(color: Color(0xFF008080))),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'clear',
                    child: Row(
                      children: [
                        Icon(Icons.clear_all, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Clear Cart', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
                if (_savedItems.isNotEmpty)
                  const PopupMenuItem(
                    value: 'move_all',
                    child: Row(
                      children: [
                        Icon(Icons.shopping_cart, color: Color(0xFF008080)),
                        SizedBox(width: 8),
                        Text('Move All to Cart', style: TextStyle(color: Color(0xFF008080))),
                      ],
                    ),
                  ),
              ],
              child: const Icon(Icons.more_vert),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyCart() {
    return Column(
      children: [
        _buildHeader(),
        Expanded(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.shopping_cart_outlined, size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text('Your cart is empty', style: TextStyle(fontSize: 18, color: Colors.grey[600])),
                const SizedBox(height: 8),
                Text('Add some items to get started', style: TextStyle(fontSize: 14, color: Colors.grey[500])),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => Navigator.of(context).pop(),
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF008080)),
                      icon: const Icon(Icons.shopping_bag, color: Colors.white, size: 18),
                      label: const Text('Start Shopping', style: TextStyle(color: Colors.white)),
                    ),
                    if (_savedItems.isNotEmpty) ...[
                      const SizedBox(width: 12),
                      OutlinedButton.icon(
                        onPressed: _moveAllToCart,
                        style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFF008080)),
                        icon: const Icon(Icons.shopping_cart, size: 18),
                        label: const Text('Move Saved Items'),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCartContent() {
    return Column(
      children: [
        if (_cartItems.isNotEmpty) ...[
          // Cart items list
          ...List.generate(_cartItems.length, (index) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildCartItemCard(_cartItems[index]),
            );
          }),
          const SizedBox(height: 16),
          _buildOrderSummary(),
          _buildCheckoutButton(),
        ],
        if (_savedItems.isNotEmpty) ...[
          const Divider(height: 32),
          _buildSavedItemsSection(),
        ],
        // Add some bottom padding for the bottom navigation bar
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildCartItemCard(CartItemModel cartItem) {
    final isOutOfStock = cartItem.product.stock <= 0;
    final isLowStock = cartItem.product.stock < cartItem.quantity;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 8)],
        border: isOutOfStock || isLowStock 
            ? Border.all(color: Colors.orange, width: 1)
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.grey[100],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  cartItem.product.imageURL,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(Icons.image_not_supported, color: Colors.grey);
                  },
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cartItem.product.name,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '\$${cartItem.product.price.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF008080)),
                  ),
                  if (isOutOfStock || isLowStock) ...[
                    const SizedBox(height: 4),
                    Text(
                      isOutOfStock 
                          ? 'Out of stock' 
                          : 'Only ${cartItem.product.stock} left',
                      style: const TextStyle(fontSize: 12, color: Colors.orange, fontWeight: FontWeight.w500),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[300]!),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: _isUpdating 
                                  ? null 
                                  : () => _updateQuantity(cartItem.id, cartItem.quantity - 1),
                              icon: const Icon(Icons.remove, size: 18),
                              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                cartItem.quantity.toString(),
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                            IconButton(
                              onPressed: _isUpdating || cartItem.quantity >= cartItem.product.stock
                                  ? null 
                                  : () => _updateQuantity(cartItem.id, cartItem.quantity + 1),
                              icon: const Icon(Icons.add, size: 18),
                              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: _isUpdating ? null : () => _saveForLater(cartItem),
                        icon: const Icon(Icons.bookmark_border, color: Colors.grey),
                        tooltip: 'Save for later',
                      ),
                      IconButton(
                        onPressed: _isUpdating ? null : () => _removeItem(cartItem.id),
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        tooltip: 'Remove item',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSavedItemsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Saved for Later (${_savedItems.length})',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _savedItems.length,
            itemBuilder: (context, index) {
              return _buildSavedItemCard(_savedItems[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSavedItemCard(CartItemModel cartItem) {
    return Container(
      width: 200,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: Colors.grey[100],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Image.network(
                  cartItem.product.imageURL,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(Icons.image_not_supported, color: Colors.grey, size: 20);
                  },
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    cartItem.product.name,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '\$${cartItem.product.price.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF008080)),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _moveToCart(cartItem),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF008080),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            minimumSize: const Size(0, 24),
                          ),
                          child: const Text('Move to Cart', style: TextStyle(fontSize: 10)),
                        ),
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _savedItems.removeWhere((item) => item.id == cartItem.id);
                          });
                        },
                        icon: const Icon(Icons.delete_outline, color: Colors.red, size: 16),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderSummary() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 8)],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Subtotal (${_totalItems} items)', style: const TextStyle(fontSize: 16, color: Colors.grey)),
              Text('\$${_total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 16)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Shipping', style: TextStyle(fontSize: 16, color: Colors.grey)),
              const Text('Free', style: TextStyle(fontSize: 16, color: Color(0xFF008080), fontWeight: FontWeight.w600)),
            ],
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text(
                '\$${_total.toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF008080)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCheckoutButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _cartItems.isEmpty || _isUpdating ? null : _checkout,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF008080),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: _isUpdating
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                )
              : Text(
                  'Checkout (\$${_total.toStringAsFixed(2)})',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
        ),
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: const Color(0xFF008080),
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        elevation: 0,
        items: [
          const BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          const BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Stack(
              children: [
                const Icon(Icons.shopping_cart),
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 12,
                      minHeight: 12,
                    ),
                    child: const Text(
                      '1',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
            label: 'Cart',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.inventory),
            label: 'Orders',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}