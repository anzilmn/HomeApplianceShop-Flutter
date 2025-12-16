// widgets/admin_drawer.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/constants.dart';
import '../services/auth_service.dart';
import '../screens/user_app/auth/login_screen.dart';
import '../screens/admin_panel/product_management/product_list_screen.dart'; // Admin Dashboard Link
import '../screens/admin_panel/order_management/order_management_screen.dart'; // Admin Dashboard Link
import '../screens/admin_panel/category_management/category_management_screen.dart'; // Admin Dashboard Link

class AdminDrawer extends StatelessWidget {
  const AdminDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = context.read<AuthService>().currentUser;
    final adminName = currentUser?.name ?? 'Administrator';

    return Drawer(
      child: Container(
        color: kBackgroundColor,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // --- Drawer Header ---
            UserAccountsDrawerHeader(
              accountName: Text(adminName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: kCardColor)),
              accountEmail: Text(currentUser?.email ?? 'admin@ecommerce.com', style: const TextStyle(color: kCardColor)),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: kAccentColor,
                child: Icon(Icons.shield_outlined, size: 40, color: kCardColor),
              ),
              decoration: const BoxDecoration(
                color: kPrimaryColor,
              ),
            ),
            
            // --- Dashboard Link (Optional, if not already on dashboard) ---
            _buildListTile(
              context, 
              title: 'Dashboard', 
              icon: Icons.dashboard, 
              onTap: () => Navigator.of(context).pop(), // Close drawer and stay
            ),
            
            const Divider(),

            // --- Management Links ---
            _buildListTile(
              context, 
              title: 'Products', 
              icon: Icons.inventory_2_outlined, 
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(MaterialPageRoute(
                  builder: (context) => const ProductListScreen(),
                ));
              },
            ),
            _buildListTile(
              context, 
              title: 'Orders', 
              icon: Icons.assignment_turned_in_outlined, 
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(MaterialPageRoute(
                  builder: (context) => const OrderManagementScreen(),
                ));
              },
            ),
            _buildListTile(
              context, 
              title: 'Categories', 
              icon: Icons.category_outlined, 
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(MaterialPageRoute(
                  builder: (context) => const CategoryManagementScreen(),
                ));
              },
            ),

            const Divider(),

            // --- Logout ---
            _buildListTile(
              context, 
              title: 'Logout', 
              icon: Icons.logout, 
              color: Colors.red,
              onTap: () => _handleLogout(context),
            ),
          ],
        ),
      ),
    );
  }

  // --- Helper Widget for Drawer Tiles ---
  Widget _buildListTile(BuildContext context, {required String title, required IconData icon, required VoidCallback onTap, Color color = kPrimaryColor}) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: TextStyle(color: color)),
      onTap: onTap,
    );
  }

  // --- Logout Handler ---
  void _handleLogout(BuildContext context) {
    context.read<AuthService>().logout();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (Route<dynamic> route) => false,
    );
  }
}