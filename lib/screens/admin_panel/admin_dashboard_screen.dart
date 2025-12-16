// screens/admin_panel/admin_dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../utils/constants.dart';
import '../user_app/auth/login_screen.dart';
import '../../services/order_service.dart';
import '../../services/user_service.dart'; // VRO FIX: Import UserService

// --- ADMIN FEATURE SCREENS ---
import 'product_management/product_list_screen.dart';
import 'category_management/category_management_screen.dart';
import 'order_management/order_management_screen.dart';
import 'user_management/user_management_screen.dart';
import 'settings/system_settings_screen.dart';
// --------------------------------

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {

  @override
  void initState() {
    super.initState();
    
    // VRO FIX & DEBUG: Use Future.microtask for safe context access in initState
    Future.microtask(() {
      if (mounted) {
        try {
          // Fetch all orders
          context.read<OrderService>().fetchAllOrders();
          // Fetch pending users from UserService
          context.read<UserService>().fetchPendingUserCount(); 
          // VRO DEBUG: Log initial fetch
          print('VRO DEBUG: ⚙️ Services accessed and initial fetch triggered in initState.');
        } catch (e) {
          // If this prints, the Provider registration is definitely the issue.
          print('VRO DEBUG ERROR: Provider access failed in initState: $e');
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    
    final authService = context.read<AuthService>();
    final adminName = authService.currentUser?.name ?? 'Admin';
    final colorScheme = Theme.of(context).colorScheme;

    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    final Color appBarBackgroundColor = isDarkMode
        ? colorScheme.surface
        : Colors.lightBlue.shade700;

    final Color appBarForegroundColor = isDarkMode
        ? colorScheme.onSurface
        : Colors.white;

    final Color logoutIconColor = isDarkMode
        ? colorScheme.primary
        : Colors.white;

    return Scaffold(
      backgroundColor: colorScheme.background,
      appBar: AppBar(
        backgroundColor: appBarBackgroundColor,
        foregroundColor: appBarForegroundColor,
        title: Text(
          'Admin Dashboard',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: appBarForegroundColor,
          ),
        ),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: Icon(Icons.logout, color: logoutIconColor),
            tooltip: 'Logout',
            onPressed: () => _handleLogout(context, authService),
          ),
          const SizedBox(width: kPadding / 2),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(kPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: kPadding),
              child: Text(
                'Welcome, $adminName!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.primary,
                ),
              ),
            ),
            Divider(color: colorScheme.primary.withOpacity(0.5)),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: kPadding,
              mainAxisSpacing: kPadding,
              children: [
                // Product Catalog Card
                _buildDashboardCard(
                  context,
                  title: 'Product Catalog',
                  subtitle: 'Manage inventory and pricing',
                  icon: Icons.inventory_2_outlined,
                  baseColor: Colors.green,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ProductListScreen(),
                      ),
                    );
                  },
                  notificationCount: 0, // No notification needed here
                ),

                // VRO FIX: Order Processing card wrapped in Selector
                Selector<OrderService, int>(
                  // Select the pending order count from the OrderService
                  selector: (context, orderService) => orderService.pendingOrderCount,
                  builder: (context, pendingCount, child) {
                    return _buildDashboardCard(
                      context,
                      title: 'Order Processing',
                      subtitle: 'View and update orders',
                      icon: Icons.assignment_turned_in_outlined,
                      baseColor: Colors.blue,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const OrderManagementScreen(),
                          ),
                        );
                      },
                      notificationCount: pendingCount, // PASSING THE LIVE COUNT
                    );
                  },
                ),

                // VRO FIX: Manage Users Card - Now wrapped in Selector and uses UserService
                Selector<UserService, int>(
                    // Listen to the pending user count from the UserService
                    selector: (context, userService) => userService.pendingUserCount,
                    builder: (context, pendingCount, child) {
                        return _buildDashboardCard(
                            context,
                            title: 'Manage Users',
                            subtitle: 'View & delete user accounts',
                            icon: Icons.group_outlined,
                            baseColor: Colors.purple,
                            // VRO FIX: The onTap now reads UserService INSIDE the builder context
                            onTap: () async {
                                // Read the service inside this local scope
                                final userServiceLocal = context.read<UserService>(); 
                                await Navigator.of(context).push(
                                    MaterialPageRoute(
                                        builder: (_) => const UserManagementScreen(),
                                    ),
                                );
                                // Once UserManagementScreen is popped, clear the notification state
                                if (mounted) {
                                    userServiceLocal.markUsersAsReviewed();
                                }
                            },
                            notificationCount: pendingCount, // VRO FIX: Using the live service count
                        );
                    },
                ),

                // Categories Card
                _buildDashboardCard(
                  context,
                  title: 'Categories',
                  subtitle: 'Add & edit categories',
                  icon: Icons.category_outlined,
                  baseColor: Colors.orange,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const CategoryManagementScreen(),
                      ),
                    );
                  },
                  notificationCount: 0,
                ),

                // System Settings Card
                _buildDashboardCard(
                  context,
                  title: 'System Settings',
                  subtitle: 'Configure application',
                  icon: Icons.settings_outlined,
                  baseColor: Colors.grey,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const SystemSettingsScreen(),
                      ),
                    );
                  },
                  notificationCount: 0,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _handleLogout(
      BuildContext context, AuthService authService) {
    
    // VRO DEBUG: Log the start of logout
    print('VRO LOGOUT START: Executing _handleLogout...');
    
    // VRO FIX: Read all necessary services to call their reset functions
    final userService = context.read<UserService>();
    final orderService = context.read<OrderService>();
    
    final colorScheme = Theme.of(context).colorScheme;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Logged out successfully!', style: TextStyle(color: colorScheme.onPrimary)),
        backgroundColor: colorScheme.primary,
      ),
    );

    // 1. CLEAR SERVICE STATE
    // This is the CRITICAL FIX for state persistence across login sessions.
    userService.resetState(); 
    orderService.resetState(); 

    // 2. Clear Auth Session
    authService.logout();
    
    // VRO DEBUG: Log the completion of cleanup
    print('VRO LOGOUT END: State cleanup and Auth logout complete. Navigating...');
    
    // 3. Navigate to Login
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
      (route) => false,
    );
  }

  // VRO FIX: Updated Card Builder to include notificationCount (No functional change from your provided code, just cleanup)
  Widget _buildDashboardCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required MaterialColor baseColor,
    required VoidCallback onTap,
    int notificationCount = 0,
  }) {

    final colorScheme = Theme.of(context).colorScheme;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    final Color cardColor;
    final Color iconColor;
    final Color titleColor;
    final Color subtitleColor;

    if (isDarkMode) {
      cardColor = colorScheme.surfaceContainerHigh;
      iconColor = colorScheme.primary;
      titleColor = colorScheme.onSurface;
      subtitleColor = colorScheme.onSurface.withOpacity(0.7);
    } else {
      cardColor = baseColor.shade700;
      iconColor = Colors.white;
      titleColor = Colors.white;
      subtitleColor = Colors.white.withOpacity(0.8);
    }

    // Define the icon/badge widget
    Widget iconWidget = Icon(icon, size: 40, color: iconColor);
    if (notificationCount > 0) {
        iconWidget = Stack(
          clipBehavior: Clip.none, // Allow badge to overflow
          children: [
            iconWidget,
            // Position the badge in the top right corner
            Positioned(
              right: -10,
              top: -10,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.redAccent, // Attention color
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: cardColor, width: 2), // Outline matches card color
                ),
                constraints: const BoxConstraints(
                  minWidth: 24,
                  minHeight: 24,
                ),
                child: Center(
                  child: Text(
                    // Show 99+ if count is huge
                    notificationCount > 99 ? '99+' : notificationCount.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
    }

    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kBorderRadius),
        ),
        child: Container(
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(kBorderRadius),
          ),
          padding: const EdgeInsets.all(kPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Use the iconWidget (which includes the badge/notification)
              iconWidget,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: titleColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: subtitleColor,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}