// main.dart (VRO FINAL FIX for Hot Restart Issue)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart'; 

import 'data/database/db_helper.dart';
import 'services/auth_service.dart';
import 'services/product_service.dart';
import 'services/cart_service.dart';
import 'services/order_service.dart';
import 'services/user_service.dart'; 

import 'screens/initial_redirect_page.dart'; 

import 'utils/constants.dart';
import 'utils/app_theme.dart'; 

Future<void> main() async {
  // Ensure Flutter bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize database (creates tables, admin user, categories, etc.)
  await DbHelper().database;

  // Initialize core services (must be done before providing them)
  final AuthService authService = AuthService();
  final ProductService productService = ProductService();
  final UserService userService = UserService(); 
  final AppTheme appTheme = AppTheme();
  
  // Load initial product & category data
  await productService.fetchInitialData();

  // Load persisted user session (if any)
  await authService.loadCurrentUser();
  
  // VRO FIX 1: Load the persisted status from storage first!
  // This ensures that the user's review status is available immediately.
  await userService.loadReviewedStatus(); 
  
  // VRO FIX 2: Now fetchPendingUserCount will read the status saved above.
  // This is crucial for synchronizing local state with remote state after loading.
  await userService.fetchPendingUserCount(); 

  runApp(
    MultiProvider(
      providers: [
        // 0. Theme Service (Independent)
        ChangeNotifierProvider<AppTheme>.value(value: appTheme),

        // 1. Independent Services (Must be instantiated here and passed by value)
        ChangeNotifierProvider<AuthService>.value(value: authService),
        ChangeNotifierProvider<UserService>.value(value: userService), 
        ChangeNotifierProvider<ProductService>.value(value: productService),

        // 2. Cart Service (depends on ProductService)
        // ProxyProvider is used here because CartService needs access to ProductService,
        // which may change (though less likely for ProductService in this setup).
        ChangeNotifierProxyProvider<ProductService, CartService>(
          // 'create' runs once. We pass the dependency manually.
          create: (context) =>
              CartService(context.read<ProductService>()), // Safe for 1 dependency
          // 'update' runs on dependency change or hot reload. We return the previous instance.
          update: (context, product, previousCartService) {
            if (previousCartService == null) {
              return CartService(product);
            }
            return previousCartService; 
          },
        ),

        // 3. Order Service (depends on Auth, Cart & Product services)
        // Using ProxyProvider3 for multiple dependencies.
        ChangeNotifierProxyProvider3<
            AuthService, CartService, ProductService, OrderService>(
          // 'create' runs once.
          create: (_) =>
              OrderService(authService, CartService(productService), productService),
          // 'update' runs on dependency change or hot reload.
          update: (_, auth, cart, product, previousOrderService) {
            // Re-instantiate OrderService with updated dependencies.
            return OrderService(auth, cart, product);
          },
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Watch the AppTheme to automatically rebuild MaterialApp when the theme changes
    final appTheme = context.watch<AppTheme>();

    return MaterialApp(
      title: kAppName,
      debugShowCheckedModeBanner: false,
      theme: appTheme.themeData,
      // The starting point that determines where to send the user (Login, Admin, or User Home)
      home: const InitialRedirectPage(), 
    );
  }
}