// screens/admin_panel/admin_login_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../utils/constants.dart';
import '../../models/user.dart'; // <<< ASSUMED IMPORT
import 'admin_dashboard_screen.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Default admin credentials
  @override
  void initState() {
    super.initState();
    _emailController.text = 'admin@shop.com';
    _passwordController.text = 'admin123';
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // --- SnackBar Helper ---
  void _showSnackBar(BuildContext context, String message, Color color) {
    final colorScheme = Theme.of(context).colorScheme;
    final foregroundColor =
        color == colorScheme.error ? colorScheme.onError : colorScheme.onPrimary;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: TextStyle(color: foregroundColor)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // --- Admin Login Handler ---
  Future<void> _handleAdminLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    final authService = Provider.of<AuthService>(context, listen: false);
    final colorScheme = Theme.of(context).colorScheme;

    try {
      final bool success = await authService.login(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );

      if (success) {
        if (authService.isAdmin) {
          // ✅ SUCCESS MESSAGE
          _showSnackBar(
            context,
            'Welcome Admin! Login successful.',
            colorScheme.primary,
          );

          // Small delay so user can see snackbar
          await Future.delayed(const Duration(milliseconds: 600));

          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (context) => const AdminDashboardScreen(),
            ),
            (Route<dynamic> route) => false,
          );
        } else {
          authService.logout();
          _showSnackBar(
            context,
            'Login successful, but this account is not authorized as an Admin.',
            colorScheme.error,
          );
        }
      } else {
        _showSnackBar(
          context,
          authService.errorMessage ??
              'Invalid credentials. Please check admin email and password.',
          colorScheme.error,
        );
      }
    } catch (e) {
      _showSnackBar(
        context,
        'Login failed unexpectedly: ${e.toString()}',
        colorScheme.error,
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // --- Input Decoration Helper ---
  InputDecoration _inputDecoration(
      ColorScheme colorScheme, String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: colorScheme.onSurface.withOpacity(0.6)),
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
      errorStyle: TextStyle(color: colorScheme.error),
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
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.admin_panel_settings,
                  size: 80,
                  color: colorScheme.primary,
                ),
                const SizedBox(height: kPadding),
                Text(
                  'Admin Portal Login',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onBackground,
                  ),
                ),
                const SizedBox(height: kPadding * 2),
                Card(
                  color: colorScheme.surface,
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(kBorderRadius),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(kPadding * 1.5),
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: _inputDecoration(
                              colorScheme, 'Admin Email', Icons.email),
                          style:
                              TextStyle(color: colorScheme.onSurface),
                          validator: (value) {
                            if (value == null ||
                                value.isEmpty ||
                                !value.contains('@')) {
                              return 'Please enter a valid email';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: kPadding),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: true,
                          decoration: _inputDecoration(
                              colorScheme, 'Password', Icons.lock),
                          style:
                              TextStyle(color: colorScheme.onSurface),
                          validator: (value) {
                            if (value == null ||
                                value.isEmpty ||
                                value.length < 6) {
                              return 'Password must be at least 6 characters';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: kPadding * 2),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed:
                                _isLoading ? null : _handleAdminLogin,
                            icon: _isLoading
                                ? SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      color: colorScheme.onSecondary,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Icon(Icons.login,
                                    color: colorScheme.onSecondary),
                            label: Text(
                              _isLoading
                                  ? 'Authenticating...'
                                  : 'LOG IN AS ADMIN',
                              style: TextStyle(
                                fontSize: 18,
                                color: colorScheme.onSecondary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  colorScheme.secondary,
                              padding: const EdgeInsets.symmetric(
                                  vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(kBorderRadius),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
