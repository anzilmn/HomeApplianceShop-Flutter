// user_profile_screen.dart (Updated)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'dart:developer' as developer;

import '../../../services/auth_service.dart';
import '../../../utils/constants.dart';
import '../../../utils/app_theme.dart'; // VRO FIX: Import AppTheme
import '../../../widgets/custom_app_bar.dart';
import '../../../widgets/profile_image_widget.dart';

import '../auth/login_screen.dart';
import '../orders/order_history_screen.dart';

// --- IMPORTS FOR SUB-SCREENS ---
import 'address_list_screen.dart';
import 'edit_profile_screen.dart';
import 'change_password_screen.dart';
// --- END IMPORTS ---

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  String? _localImagePath;
  final ImagePicker _picker = ImagePicker();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? pickedFile =
        await _picker.pickImage(source: source, imageQuality: 75, maxWidth: 400);

    if (mounted) Navigator.of(context).pop();

    if (pickedFile != null) {
      final String localPath = pickedFile.path;

      print('>>> VRO DEBUG: Picked local file path: $localPath');
      developer.log('PICK IMAGE START: Image selected. Local Path: $localPath');

      try {
        setState(() {
          _localImagePath = localPath;
        });
        print('>>> VRO DEBUG: Local image state set successfully.');
      } catch (e) {
        print('>>> VRO DEBUG CRASH: Failed to set local image state: $e');
        return;
      }

      developer.log(
          'PICK IMAGE STATE 1: _localImagePath set for preview. UI should show local file.');
      ScaffoldMessenger.of(context).removeCurrentSnackBar();

      try {
        print(
            '>>> VRO DEBUG: Entered try block. Upload attempt starting.');

        developer.log(
            'PICK IMAGE UPLOAD: Starting upload to AuthService...');

        await context
            .read<AuthService>()
            .updateProfilePicture(File(localPath));

        print('>>> VRO DEBUG: Upload SUCCESS. Preparing final UI update.');

        final newUserUrl =
            context.read<AuthService>().currentUser?.imageUrl;
        developer.log(
            'PICK IMAGE UPLOAD SUCCESS: AuthService update complete. New URL in model: $newUserUrl');

        if (mounted) {
          print('>>> VRO DEBUG: Final setState starting now.');
          setState(() {
            _localImagePath = null;
          });
          print(
              '>>> VRO DEBUG: Final setState finished. Showing Snackbar.');

          developer.log(
              'PICK IMAGE STATE 2: _localImagePath cleared. UI should now switch to network URL.');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                  '✅ Profile picture updated! Loading new image from server...'),
              // VRO FIX: Use theme accent/secondary color for Snackbar
              backgroundColor: Theme.of(context).colorScheme.secondary,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } catch (e) {
        developer.log('PICK IMAGE ERROR: Upload FAILED: $e');
        print('>>> VRO DEBUG ERROR: Upload FAILED: $e');

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update picture: $e'),
            backgroundColor: Colors.red,
          ),
        );
        if (mounted) {
          developer.log(
              'PICK IMAGE ERROR: Clearing local path after failure.');
          setState(() {
            _localImagePath = null;
          });
        }
      }
    } else {
      developer.log(
          'PICK IMAGE CANCELLED: User did not pick an image.');
    }
  }

  void _showImageSourceActionSheet(BuildContext context) {
    // VRO FIX: Use Theme background color for the modal
    showModalBottomSheet(
      context: context,
      // The theme is already correctly applied here!
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: Icon(
                  Icons.photo_library,
                  color:
                      Theme.of(context).colorScheme.onSurface,
                ),
                title: Text(
                  'Photo Library',
                  // The theme is already correctly applied here!
                  style: TextStyle(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface),
                ),
                onTap: () =>
                    _pickImage(ImageSource.gallery),
              ),
              ListTile(
                leading: Icon(
                  Icons.camera_alt,
                  color:
                      Theme.of(context).colorScheme.onSurface,
                ),
                title: Text(
                  'Camera',
                  // The theme is already correctly applied here!
                  style: TextStyle(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface),
                ),
                onTap: () =>
                    _pickImage(ImageSource.camera),
              ),
            ],
          ),
        );
      },
    );
  }

  void _handleLogout(BuildContext context) {
    context.read<AuthService>().logout();
    // VRO FIX: Use green color for success in snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('👋 Logged out successfully!'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );
    // VRO FIX: Navigate and clear history using pushAndRemoveUntil
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
          builder: (context) => const LoginScreen()),
      (Route<dynamic> route) => false,
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    final authService = context.watch<AuthService>();
    final user = authService.currentUser;
    final colorScheme = Theme.of(context).colorScheme;

    if (user == null) return const SizedBox.shrink();

    developer.log('BUILD HEADER RENDER: Start');
    developer.log(
        'BUILD HEADER STATE: _localImagePath: $_localImagePath');
    developer.log(
        'BUILD HEADER STATE: user.imageUrl from AuthService: ${user.imageUrl}');

    final String? imageSource =
        _localImagePath ?? user.imageUrl;

    developer.log(
        'BUILD HEADER RESULT: imageSource passed to ProfileImageWidget: $imageSource');

    return Card(
      // VRO FIX: Use theme surface color for the card
      color: colorScheme.surface,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius:
            BorderRadius.circular(kBorderRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(kPadding),
        child: Row(
          children: [
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                SizedBox(
                  width: 80,
                  height: 80,
                  child: ClipOval(
                    child: ProfileImageWidget(
                      key: imageSource != null
                          ? ValueKey(imageSource)
                          : null,
                      imageUrl: imageSource,
                      size: 80,
                    ),
                  ),
                ),
                if (_localImagePath != null &&
                    authService.isLoading)
                  Positioned.fill(
                    child: Center(
                      child: CircularProgressIndicator(
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: () =>
                        _showImageSourceActionSheet(
                            context),
                    child: Container(
                      padding:
                          const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color:
                            colorScheme.secondary,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color:
                              colorScheme.surface,
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        Icons.camera_alt,
                        color: colorScheme
                            .onSecondary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: kPadding),
            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight:
                          FontWeight.bold,
                      color:
                          colorScheme.onSurface,
                    ),
                    overflow:
                        TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.email,
                    style: TextStyle(
                      fontSize: 16,
                      color: colorScheme
                          .onSurface
                          .withOpacity(0.7),
                    ),
                    overflow:
                        TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(Icons.edit,
                  color: colorScheme.primary),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) =>
                        const EditProfileScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();
    final themeProvider =
        context.watch<AppTheme>();
    final user = authService.currentUser;
    // VRO FIX: Get color scheme for screen background
    final colorScheme = Theme.of(context).colorScheme;

    if (user == null) {
      // VRO FIX: Handle navigation outside of build to avoid frame scheduling issues
      WidgetsBinding.instance
          .addPostFrameCallback((_) {
        // Use pushAndRemoveUntil to clear the navigation stack
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
              builder: (context) =>
                  const LoginScreen()),
          (Route<dynamic> route) => false,
        );
      });
      return Container(
          // Return a simple loading placeholder while navigation occurs
          color: colorScheme.background,
          child: const Center(
              child: Text('Loading user data...')));
    }

    // VRO FIX: REMOVED Scaffold and AppBar to prevent double app bar issue.
    // The screen only returns the body content, using the parent's Scaffold/AppBar.
    return Container(
      // Set background color for the screen body
      color: colorScheme.background,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(kPadding),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            _buildProfileHeader(context),
            const SizedBox(height: kPadding * 2),

            _buildSectionTitle(
                'Personal Settings'),

            _buildOptionTile(
              context,
              title: 'Edit Profile Details',
              icon: Icons.person_outline,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) =>
                        const EditProfileScreen(),
                  ),
                );
              },
            ),

            _buildOptionTile(
              context,
              title: 'Change Password',
              icon: Icons.lock_outline,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) =>
                        const ChangePasswordScreen(),
                  ),
                );
              },
            ),

            // VRO FIX: Dark Mode Toggle
            _buildToggleTile(
              context,
              title: 'Dark Mode',
              icon: Icons.brightness_6_outlined,
              value: themeProvider.isDarkMode,
              onChanged: (_) =>
                  themeProvider.toggleTheme(),
            ),

            const Divider(height: 40),

            _buildSectionTitle(
                'Purchases & Locations'),

            _buildOptionTile(
              context,
              title: 'Order History',
              icon: Icons.receipt_long,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) =>
                        const OrderHistoryScreen(),
                  ),
                );
              },
            ),

            _buildOptionTile(
              context,
              title: 'Saved Addresses',
              icon: Icons.location_on_outlined,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) =>
                        const AddressListScreen(),
                  ),
                );
              },
            ),

            const Divider(height: 40),

            _buildOptionTile(
              context,
              title: 'Logout',
              icon: Icons.logout,
              color: Colors.red,
              onTap: () =>
                  _handleLogout(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    final colorScheme =
        Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(
          bottom: kPadding, top: kPadding / 2),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: colorScheme.onBackground,
        ),
      ),
    );
  }

  Widget _buildOptionTile(
    BuildContext context, {
    required String title,
    required IconData icon,
    required VoidCallback onTap,
    Color color = Colors.transparent, // Changed default to transparent
  }) {
    final colorScheme =
        Theme.of(context).colorScheme;

    // VRO FIX: Determine the color dynamically.
    // If the tile is 'Logout' (color is explicitly set to Colors.red), use red. 
    // Otherwise, use the standard onSurface color.
    final finalColor = color == Colors.red
        ? Colors.red
        : colorScheme.onSurface;

    return Card(
      // VRO FIX: Use theme surface color for the card background
      color: colorScheme.surface,
      elevation: 1,
      margin:
          const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon, color: finalColor),
        title: Text(
          title,
          style: TextStyle(
            color: finalColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: colorScheme.onSurface
              .withOpacity(0.5),
        ),
        onTap: onTap,
      ),
    );
  }

  // VRO FIX: Dark Mode Toggle Tile
  Widget _buildToggleTile(
    BuildContext context, {
    required String title,
    required IconData icon,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final colorScheme =
        Theme.of(context).colorScheme;

    return Card(
      // VRO FIX: Use theme surface color for the card background
      color: colorScheme.surface,
      elevation: 1,
      margin:
          const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon,
            color: colorScheme.onSurface),
        title: Text(
          title,
          style: TextStyle(
            color: colorScheme.onSurface,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: Switch(
          value: value,
          onChanged: onChanged,
          activeColor: colorScheme.primary,
          inactiveThumbColor:
              colorScheme.onSurface
                  .withOpacity(0.5),
        ),
        onTap: () => onChanged(!value),
      ),
    );
  }
}
