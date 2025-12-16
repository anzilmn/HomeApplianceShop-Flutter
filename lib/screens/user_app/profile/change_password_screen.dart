// screens/user_app/profile/change_password_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../services/auth_service.dart';
import '../../../utils/constants.dart';
import '../../../widgets/custom_app_bar.dart';
import '../../../widgets/custom_text_field.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // We use this local state to display error messages returned by the AuthService
  String? _errorMessage;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // --- Change Password Logic ---
  Future<void> _handleChangePassword() async {
    if (_formKey.currentState!.validate()) {
      // Clear previous local error state before starting the operation
      setState(() {
        _errorMessage = null;
      });

      final authService = Provider.of<AuthService>(context, listen: false);

      // The AuthService implementation now accepts currentPassword and newPassword
      final success = await authService.changePassword(
        currentPassword: _currentPasswordController.text,
        newPassword: _newPasswordController.text,
      );

      if (success) {
        if (mounted) {
          // Note: The AuthService logout() is called upon success,
          // which is why we tell the user to log in again.
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Password changed successfully! Please log in again.',
              ),
            ),
          );

          // Go back to the initial login screen (clears the entire stack)
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      } else {
        // Use the error message set by AuthService
        if (mounted) {
          setState(() {
            _errorMessage = authService.errorMessage ??
                'Failed to change password. Please try again.';
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // Watch the AuthService to react to loading state and errors
    final authService = context.watch<AuthService>();

    // Combine local error message with service error message
    final displayError = _errorMessage ?? authService.errorMessage;

    return Scaffold(
      // VRO FIX: Use theme background color
      backgroundColor: colorScheme.background,
      appBar: const CustomAppBar(title: 'Change Password'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(kPadding * 2),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Update your account security.',
                style: TextStyle(
                  fontSize: 16,
                  // VRO FIX: Use theme onBackground color for informational text
                  color: colorScheme.onBackground.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: kPadding * 2),

              // --- Current Password Field ---
              CustomTextField(
                controller: _currentPasswordController,
                labelText: 'Current Password',
                prefixIcon: Icons.lock_outline,
                isPassword: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your current password.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: kPadding),

              // --- New Password Field ---
              CustomTextField(
                controller: _newPasswordController,
                labelText: 'New Password',
                prefixIcon: Icons.lock_open_outlined,
                isPassword: true,
                validator: (value) {
                  if (value == null || value.length < 6) {
                    return 'Password must be at least 6 characters.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: kPadding),

              // --- Confirm Password Field ---
              CustomTextField(
                controller: _confirmPasswordController,
                labelText: 'Confirm New Password',
                prefixIcon: Icons.check_circle_outline,
                isPassword: true,
                validator: (value) {
                  if (value != _newPasswordController.text) {
                    return 'Passwords do not match.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: kPadding * 2),

              // --- Error Message Display ---
              if (displayError != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: kPadding),
                  child: Text(
                    displayError,
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

              // --- Save Button / Loading ---
              authService.isLoading
                  ? Center(
                      child: CircularProgressIndicator(
                        // VRO FIX: Use theme secondary color
                        color: colorScheme.secondary,
                      ),
                    )
                  : ElevatedButton(
                      onPressed: _handleChangePassword,
                      style: ElevatedButton.styleFrom(
                        // VRO FIX: Use theme secondary color
                        backgroundColor: colorScheme.secondary,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(kBorderRadius),
                        ),
                      ),
                      child: Text(
                        'Change Password',
                        style: TextStyle(
                          fontSize: 18,
                          // VRO FIX: Use theme onSecondary color
                          color: colorScheme.onSecondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
