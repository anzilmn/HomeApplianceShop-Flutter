// widgets/user_bottom_nav.dart

import 'package:flutter/material.dart';
import '../utils/constants.dart';

class UserBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const UserBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // VRO FIX: Get the ColorScheme to use theme-aware colors
    final colorScheme = Theme.of(context).colorScheme;

    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      // VRO FIX 1: Use theme surface color for the background
      backgroundColor: colorScheme.surface,
      // VRO FIX 2: Use theme secondary color for the selected item
      selectedItemColor: colorScheme.secondary,
      // VRO FIX 3: Use theme onSurface color for unselected items
      unselectedItemColor: colorScheme.onSurface.withOpacity(0.6),
      type: BottomNavigationBarType.fixed,
      // Ensure the text style also follows the theme
      selectedLabelStyle: TextStyle(
        fontWeight: FontWeight.bold,
        color: colorScheme.secondary,
      ),
      unselectedLabelStyle: TextStyle(
        color: colorScheme.onSurface.withOpacity(0.6),
      ),
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home),
          label: 'Shop',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.category_outlined),
          activeIcon: Icon(Icons.category),
          label: 'Categories',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.receipt_long_outlined),
          activeIcon: Icon(Icons.receipt_long),
          label: 'Orders',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          activeIcon: Icon(Icons.person),
          label: 'Account',
        ),
      ],
    );
  }
}
