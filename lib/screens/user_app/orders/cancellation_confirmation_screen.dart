// screens/user_app/orders/cancellation_confirmation_screen.dart

import 'package:flutter/material.dart';
import '../../../utils/constants.dart';
import '../../../widgets/custom_app_bar.dart';

// VRO FIX: Import the home screen, assuming the path is correct relative to this file
// If your UserHomeScreen is registered as a named route, this import might not be needed
// and you can use the route name directly.
import '../home/user_home_screen.dart';

class CancellationConfirmationScreen extends StatelessWidget {
  final int orderId;
  const CancellationConfirmationScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    // VRO FIX: Get ColorScheme for theme-aware colors
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      // VRO FIX: Use theme background color
      backgroundColor: colorScheme.background,
      appBar: const CustomAppBar(title: 'Order Cancelled'),
      body: Padding(
        padding: const EdgeInsets.all(kPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // --- Success Header ---
            Icon(
              Icons.done_all,
              color: kSuccessColor, // Success color can remain hardcoded if it's a static status color
              size: 80,
            ),
            const SizedBox(height: kPadding),
            Text(
              'Order #$orderId is Cancelled',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                // VRO FIX: Use theme primary color
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: kPadding),
            Text(
              'Since this was a Cash on Delivery order, no refund is necessary. Your items were removed, and the stock has been reversed.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                // VRO FIX: Use theme onBackground color for body text
                color: colorScheme.onBackground,
              ),
            ),
            const SizedBox(height: kPadding * 4),

            // --- Go Back Button ---
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // Navigate back to the home screen by popping all routes
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: kPadding),
                  // VRO FIX: Use theme primary color for button background
                  backgroundColor: colorScheme.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(kBorderRadius),
                  ),
                ),
                child: Text(
                  'Back to orders',
                  style: TextStyle(
                    fontSize: 18,
                    // VRO FIX: Use theme onPrimary color for button text
                    color: colorScheme.onPrimary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
