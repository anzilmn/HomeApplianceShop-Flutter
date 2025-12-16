// screens/user_app/auth/login_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../services/auth_service.dart';
import '../../../utils/constants.dart';
import '../../user_app/home/user_home_screen.dart';
import '../../admin_panel/admin_dashboard_screen.dart';
import '../../admin_panel/admin_login_screen.dart'; // <<< ADDED IMPORT
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showSnackBar(BuildContext context, String message, Color color) {
    // VRO FIX: Ensure SnackBar text color contrasts with the background color
    final foregroundColor = color == Colors.red ? Theme.of(context).colorScheme.surface : Theme.of(context).colorScheme.onPrimary;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: TextStyle(color: foregroundColor)),
        backgroundColor: color,
      ),
    );
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    
    // Dismiss the keyboard
    FocusScope.of(context).unfocus();

    final authService = Provider.of<AuthService>(context, listen: false);
    
    // Attempt login
    bool success = await authService.login(
      _emailController.text.trim(),
      _passwordController.text,
    );
    
    // VRO FIX: Get ColorScheme for SnackBar colors
    final colorScheme = Theme.of(context).colorScheme;

    if (success) {
      // Show success message
      _showSnackBar(
        context,
        'Login successful. Welcome, ${authService.userName ?? 'User'}!',
        colorScheme.primary, 
      );
      
      // Login successful, navigate based on role
      if (authService.isAdmin) {
        _navigateTo(const AdminDashboardScreen());
      } else {
        _navigateTo(const UserHomeScreen());
      }
    } else {
      // Show error message if login failed
      _showSnackBar(
        context,
        authService.errorMessage ?? 'Login failed. Check credentials.',
        Colors.red,
      );
    }
  }

  void _navigateTo(Widget screen) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.background,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(kPadding * 2),
          child: Consumer<AuthService>(
            builder: (context, authService, child) {
              return Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Icon(
                      Icons.shopping_bag_rounded,
                      color: colorScheme.primary,
                      size: 80,
                    ),
                    const SizedBox(height: 24),
                    
                    Text(
                      'Welcome to $kAppName',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onBackground,
                      ),
                    ),
                    const SizedBox(height: 40),

                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: _inputDecoration(colorScheme, 'Email', Icons.email),
                      style: TextStyle(color: colorScheme.onSurface),
                      validator: (value) {
                        if (value == null || value.isEmpty || !value.contains('@')) {
                          return 'Please enter a valid email';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    TextFormField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: _inputDecoration(colorScheme, 'Password', Icons.lock),
                      style: TextStyle(color: colorScheme.onSurface),
                      validator: (value) {
                        if (value == null || value.isEmpty || value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 30),

                    ElevatedButton(
                      onPressed: authService.isLoading ? null : _handleLogin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorScheme.secondary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(kBorderRadius),
                        ),
                      ),
                      child: authService.isLoading
                          ? CircularProgressIndicator(color: colorScheme.onSecondary)
                          : Text(
                              'Login',
                              style: TextStyle(
                                fontSize: 18,
                                color: colorScheme.onSecondary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                    const SizedBox(height: 20),

                    TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const SignupScreen(),
                          ),
                        );
                      },
                      child: Text(
                        "Don't have an account? Sign Up",
                        style: TextStyle(color: colorScheme.primary),
                      ),
                    ),

                    TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const AdminLoginScreen(),
                          ),
                        );
                      },
                      child: const Text(
                        "Admin Portal Login",
                        style: TextStyle(
                          color: Colors.red, 
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(ColorScheme colorScheme, String label, IconData icon) {
    return InputDecoration(
      labelStyle: TextStyle(color: colorScheme.onSurface.withOpacity(0.6)),
      labelText: label,
      prefixIcon: Icon(icon, color: colorScheme.primary),
      filled: true,
      fillColor: colorScheme.surfaceVariant,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(kBorderRadius),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(kBorderRadius),
        borderSide: BorderSide(
          color: colorScheme.primaryContainer.withOpacity(0.5),
          width: 1,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(kBorderRadius),
        borderSide: BorderSide(
          color: colorScheme.secondary,
          width: 2,
        ),
      ),
      helperStyle: TextStyle(color: colorScheme.onSurface.withOpacity(0.6)),
      hintStyle: TextStyle(color: colorScheme.onSurface.withOpacity(0.4)),
      errorStyle: TextStyle(color: colorScheme.error),
    );
  }
}
