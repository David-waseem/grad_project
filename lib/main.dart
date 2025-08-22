import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/product_list_screen.dart';
import 'screens/shopping_cart_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/payment_processing_screen.dart';
import 'screens/order_confirmation_screen.dart';
import 'screens/categories_screen.dart';
import 'services/cart_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pick & Pay',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF008080),
          primary: const Color(0xFF008080),
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const AuthWrapper(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/forgot-password': (context) => const ForgotPasswordScreen(),
        '/products': (context) => const ProductListScreen(),
        '/cart': (context) => const ShoppingCartScreen(),
        '/checkout': (context) => const CheckoutScreen(),
        '/payment-processing': (context) => const PaymentProcessingScreen(totalAmount: 0.0),
        '/order-confirmation': (context) => const OrderConfirmationScreen(totalAmount: 0.0),
        '/categories': (context) => const CategoriesScreen(),
      },
      debugShowCheckedModeBanner: false,
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  final CartService _cartService = CartService();
  bool _hasClearedCart = false;

  @override
  void initState() {
    super.initState();
    _clearCartOnFirstLaunch();
  }

  Future<void> _clearCartOnFirstLaunch() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isFirstLaunch = prefs.getBool('is_first_launch') ?? true;
      
      if (isFirstLaunch) {
        await _cartService.clearCart();
        await prefs.setBool('is_first_launch', false);
        print('Cart cleared on first app launch');
      }
      
      setState(() {
        _hasClearedCart = true;
      });
    } catch (e) {
      print('Error clearing cart on first launch: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Debug information
        print('AuthWrapper - Connection State: ${snapshot.connectionState}');
        print('AuthWrapper - Has Data: ${snapshot.hasData}');
        print('AuthWrapper - User: ${snapshot.data?.email}');
        
        if (snapshot.connectionState == ConnectionState.waiting) {
          print('AuthWrapper - Showing loading indicator');
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF008080)),
              ),
            ),
          );
        }
        
        if (snapshot.hasData && snapshot.data != null) {
          print('AuthWrapper - User authenticated, showing HomeScreen');
          return const HomeScreen();
        }
        
        print('AuthWrapper - No user, showing LoginScreen');
        return const LoginScreen();
      },
    );
  }
}
