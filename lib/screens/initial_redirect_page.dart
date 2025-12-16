// lib/screens/initial_redirect_page.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async'; // Import for StreamController

import '../services/auth_service.dart'; 
import '../utils/constants.dart'; // Import for kAdminRole

// Import the actual screen files needed for navigation
import 'user_app/auth/login_screen.dart';             // Class: LoginScreen
import 'user_app/home/user_home_screen.dart';        // Class: UserHomeScreen (Used as MainAppScreen)
import 'admin_panel/admin_dashboard_screen.dart';    // Class: AdminDashboardScreen

class InitialRedirectPage extends StatefulWidget {
  const InitialRedirectPage({super.key});

  @override
  State<InitialRedirectPage> createState() => _InitialRedirectPageState();
}

class _InitialRedirectPageState extends State<InitialRedirectPage> {
  late AuthService _authService;
  
  // Stream controller for the loading animation (dots: ., .., ...)
  final StreamController<String> _loadingTextController = StreamController<String>();
  late Timer _loadingTimer;
  int _dotCount = 0;

  @override
  void initState() {
    super.initState();
    
    // Start the dot animation immediately
    _startLoadingAnimation();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _authService = Provider.of<AuthService>(context, listen: false);
      _initializeApp();
    });
  }

  void _startLoadingAnimation() {
    // Cycles the loading text every 300ms
    _loadingTimer = Timer.periodic(const Duration(milliseconds: 300), (timer) {
      _dotCount = (_dotCount + 1) % 4; // Cycles from 0 to 3
      String dots = '.' * _dotCount;
      _loadingTextController.add('Loading$dots');
    });
  }

  void _initializeApp() async {
    // Minimum delay to ensure the splash screen is visible
    await Future.delayed(const Duration(milliseconds: 3000)); 

    // Stop the animation before navigating
    _loadingTimer.cancel();
    
    final bool isLoggedIn = _authService.isAuthenticated;
    final bool isAdmin = _authService.currentUser?.role == kAdminRole;
    
    if (!mounted) return;

    Widget nextScreen;
    if (isLoggedIn) {
      nextScreen = isAdmin ? const AdminDashboardScreen() : const UserHomeScreen();
    } else {
      nextScreen = const LoginScreen(); 
    }
    
    // Navigate to the next screen, replacing the current screen
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => nextScreen,
      ),
    );
  }
  
  @override
  void dispose() {
    // Dispose timers and streams to prevent memory leaks
    _loadingTimer.cancel();
    _loadingTextController.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Use StreamBuilder to update the text widget dynamically
    return Scaffold(
      backgroundColor: Colors.white, 
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.kitchen, size: 80, color: Colors.blue),
            const SizedBox(height: 16),
            StreamBuilder<String>(
              stream: _loadingTextController.stream,
              initialData: 'Loading', // Initial text before dots start
              builder: (context, snapshot) {
                return Text(
                  snapshot.data!,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
