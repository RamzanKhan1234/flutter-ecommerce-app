import 'package:ecommerce_app/core/config/app_config.dart';
import 'package:ecommerce_app/screens/auth/ForgotPasswordScreen.dart';
import 'package:ecommerce_app/screens/auth/change_password_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/cart/cart_screen.dart';
import 'screens/orders/orders_screen.dart';
import 'screens/profile/profile_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  Stripe.publishableKey = AppConfig.stripePublishableKey;
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      routes: {
        "/": (context) => const HomeScreen(),
        "/login": (context) => const LoginScreen(),
        "/home": (context) => const HomeScreen(),
        "/cart": (context) => const CartScreen(),
        "/orders": (context) => const OrdersScreen(),
        "/register": (context) => const RegisterScreen(),
        "/profile": (context) => const ProfileScreen(),
        "/forgot-password": (context) => const ForgotPasswordScreen(),
        "/change-password": (context) => const ChangePasswordScreen(),
      },
    );
  }
}
