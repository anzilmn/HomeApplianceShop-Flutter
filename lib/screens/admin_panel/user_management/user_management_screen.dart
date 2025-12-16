// screens/admin_panel/user_management/user_management_screen.dart

import 'package:flutter/material.dart';
import '../../../../utils/constants.dart';
import '../../../../data/repositories/user_repository.dart';
import '../../../../data/repositories/order_repository.dart'; 
import '../../../../models/user.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  // Repositories needed for this screen
  final UserRepository _userRepository = UserRepository();
  final OrderRepository _orderRepository = OrderRepository(); 

  Future<List<User>>? _userListFuture;

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  // --- Data Fetching ---
  void _fetchUsers() {
    setState(() {
      _userListFuture = _userRepository.getAllUsers();
    });
  }

  // --- Delete Logic ---
  Future<void> _deleteUser(int userId) async {
    final colorScheme = Theme.of(context).colorScheme;

    // Confirmation dialog uses theme colors (already good)
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Deletion'),
          content: const Text(
              'Are you sure you want to permanently delete this user? This cannot be undone.'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text('Cancel', style: TextStyle(color: colorScheme.primary)), 
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Delete', style: TextStyle(color: Colors.white)), 
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      try {
        final success = await _userRepository.deleteUser(userId);

        if (success) {
          if (mounted) {
            // VRO FIX: SnackBar theme colors
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'User deleted successfully!',
                  style: TextStyle(color: colorScheme.onPrimary),
                ),
                backgroundColor: colorScheme.primary,
              ),
            );
          }
          _fetchUsers();
        } else {
          throw Exception(
              'Deletion failed at database level. User might not exist.');
        }
      } catch (e) {
        if (mounted) {
          // VRO FIX: SnackBar theme colors
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Failed to delete user: ${e.toString()}',
                style: TextStyle(color: colorScheme.onError),
              ),
              backgroundColor: colorScheme.error,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    // VRO FIX: Conditional AppBar Background using the specific dark blue for Light Mode
    final Color appBarBackgroundColor = isDarkMode 
        ? colorScheme.surface // Dark Mode: Use theme surface
        : Colors.lightBlue.shade700;// Light Mode: Use specified dark blue

    // VRO FIX: Conditional AppBar Foreground (text/icons)
    final Color appBarForegroundColor = isDarkMode
        ? colorScheme.onSurface // Dark Mode: Use onSurface
        : Colors.white; // Light Mode: Use white for contrast on dark blue
    
    return Scaffold(
      // VRO FIX: Ensure scaffold background uses theme color
      backgroundColor: colorScheme.background,
      appBar: AppBar(
        title: const Text('Manage Customers'),
        backgroundColor: appBarBackgroundColor,
        foregroundColor: appBarForegroundColor,
        titleTextStyle: TextStyle(
          color: appBarForegroundColor,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      body: FutureBuilder<List<User>>(
        future: _userListFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: colorScheme.primary),
            );
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error loading users: ${snapshot.error}',
                style: TextStyle(color: colorScheme.error),
              ),
            );
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No customers found.'));
          }

          final users = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(kPadding),
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              
              // VRO FIX: Use surfaceContainer for cards in dark mode for contrast
              final cardColor = isDarkMode
                  ? colorScheme.surfaceContainerHigh
                  : colorScheme.surface;

              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: kPadding),
                color: cardColor, 
                child: FutureBuilder<int>(
                  future: _orderRepository
                      .getOrdersCountByUserId(user.id!),
                  builder: (context, orderSnapshot) {
                    final int orderCount = orderSnapshot.data ?? 0;

                    return ListTile(
                      leading: Icon(
                        Icons.person_outline,
                        color: colorScheme.primary,
                      ),
                      title: Text(
                        user.name,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurface, // VRO FIX
                        ),
                      ),
                      subtitle: Text(
                        'Email: ${user.email}\nTotal Orders: $orderCount',
                        style: TextStyle(
                          color: colorScheme.onSurfaceVariant, // VRO FIX
                        ),
                      ),
                      isThreeLine: true,
                      trailing: IconButton(
                        icon: const Icon(
                          Icons.delete_forever,
                          color: Colors.red,
                        ),
                        onPressed: () {
                          if (user.id != null) {
                            _deleteUser(user.id!);
                          }
                        },
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
