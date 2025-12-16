// screens/user_app/auth/signup_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../services/auth_service.dart';
import '../../../services/user_service.dart'; // VRO FIX: Import User Service
import '../../../utils/constants.dart';
import '../../user_app/home/user_home_screen.dart'; // Direct navigation after signup

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  void _showSnackBar(BuildContext context, String message, Color color) {
    final colorScheme = Theme.of(context).colorScheme;
    // Determine the foreground color based on the background color for better contrast
    final foregroundColor = color == Colors.red ? colorScheme.surface : colorScheme.onPrimary;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: TextStyle(color: foregroundColor)),
        backgroundColor: color,
      ),
    );
  }

  Future<void> _handleSignup() async {
    if (!_formKey.currentState!.validate()) return;

    // Dismiss the keyboard
    FocusScope.of(context).unfocus();

    final authService = Provider.of<AuthService>(context, listen: false);
    final colorScheme = Theme.of(context).colorScheme;

    bool success = await authService.signup(
      _nameController.text.trim(),
      _emailController.text.trim(),
      _passwordController.text,
    );

    if (success) {
      // VRO FIX START: Notify the UserService about the new pending user!
      // Using `mounted` check before context-dependent operations in an async block
      if (mounted) {
        final userService = Provider.of<UserService>(context, listen: false);
        await userService.addNewPendingUser(); 
      }
      // VRO FIX END
      
      if (mounted) {
        _showSnackBar(
          context,
          'Signup successful! Welcome ${authService.userName ?? 'User'} to $kAppName.',
          colorScheme.primary,
        );

        // Navigate to the home screen and remove all previous routes from the stack
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const UserHomeScreen()),
          (Route<dynamic> route) => false,
        );
      }
    } else {
      if (mounted) {
        _showSnackBar(
          context,
          authService.errorMessage ?? 'Signup failed. Please try again.',
          Colors.red,
        );
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.background,
      appBar: AppBar(
        title: const Text('Create Account'),
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
      ),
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
                    Text(
                      'Join $kAppName',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onBackground,
                      ),
                    ),
                    const SizedBox(height: 40),

                    // Name Field
                    TextFormField(
                      controller: _nameController,
                      keyboardType: TextInputType.name,
                      decoration: _inputDecoration(colorScheme, 'Full Name', Icons.person),
                      style: TextStyle(color: colorScheme.onSurface),
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Please enter your name';
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // Email Field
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

                    // Password Field
                    TextFormField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: _inputDecoration(colorScheme, 'Password (min 6 chars)', Icons.lock),
                      style: TextStyle(color: colorScheme.onSurface),
                      validator: (value) {
                        if (value == null || value.isEmpty || value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 30),

                    // Sign Up Button
                    ElevatedButton(
                      onPressed: authService.isLoading ? null : _handleSignup,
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
                              'Sign Up',
                              style: TextStyle(
                                fontSize: 18,
                                color: colorScheme.onSecondary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                    const SizedBox(height: 20),

                    // Login Link
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(), // Go back to the login screen
                      child: Text(
                        "Already have an account? Login",
                        style: TextStyle(color: colorScheme.primary),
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

  // Helper method for consistent input decoration styling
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