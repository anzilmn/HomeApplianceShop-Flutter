// screens/user_app/orders/order_refund_screen.dart

import 'package:flutter/material.dart';
import '../../../models/order.dart';
import '../../../utils/constants.dart';
import '../../../widgets/custom_app_bar.dart';

class OrderRefundScreen extends StatelessWidget {
  final Order order;
  const OrderRefundScreen({super.key, required this.order});

  void _initiateRefund(BuildContext context) {
    // 1. In a real app, you would call a RefundService API here.
    // This process usually takes time (3-7 business days).

    // 2. Show success message and navigate to the Home Screen
    // VRO FIX: SnackBar uses theme context by default, so hardcoded text color is okay here.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Refund process initiated. It may take 3-7 business days.'),
      ),
    );

    // VRO FIX: Pop back to the main Home Screen (root of the app stack)
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    // VRO FIX: Get ColorScheme
    final colorScheme = Theme.of(context).colorScheme;

    // VRO FIX: The Order model now includes 'paymentMethod', so we use it directly.
    final String paymentMethod = order.paymentMethod;

    return Scaffold(
      // VRO FIX: Use theme background color
      backgroundColor: colorScheme.background,
      appBar: const CustomAppBar(title: 'Refund Initiation'),
      body: Padding(
        padding: const EdgeInsets.all(kPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.currency_exchange_outlined,
              size: 80,
              // VRO FIX: Use theme secondary/accent color for the icon
              color: colorScheme.secondary,
            ),
            const SizedBox(height: kPadding),
            Text(
              'Order Cancellation Confirmed',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                // VRO FIX: Use theme primary color for the main heading
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: kPadding / 2),
            Text(
              // Using the real paymentMethod from the order object
              'Order #${order.id} has been cancelled. Since the payment was made digitally ($paymentMethod), we need to confirm the refund initiation.',
              style: TextStyle(
                fontSize: 16,
                // VRO FIX: Use theme onBackground color for body text
                color: colorScheme.onBackground.withOpacity(0.8),
              ),
            ),
            // VRO FIX: Theme-aware Divider
            Divider(
              height: kPadding * 2,
              color: colorScheme.onSurface.withOpacity(0.15),
            ),

            // Refund Details
            _buildDetailRow(context, 'Payment Method:', paymentMethod),
            _buildDetailRow(
              context,
              'Refund Amount:',
              '\$${order.totalAmount.toStringAsFixed(2)}',
              isAccent: true,
            ),
            _buildDetailRow(
              context,
              'Estimated Time:',
              '3-7 Business Days',
            ),

            const Spacer(),

            // Initiate Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _initiateRefund(context),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: kPadding),
                  // VRO FIX: Use theme secondary/accent color for button background
                  backgroundColor: colorScheme.secondary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(kBorderRadius),
                  ),
                ),
                child: Text(
                  'Confirm Refund Initiation',
                  style: TextStyle(
                    fontSize: 18,
                    // VRO FIX: Use theme onSecondary color for button text
                    color: colorScheme.onSecondary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context, // VRO FIX: Added context parameter
    String label,
    String value, {
    bool isAccent = false,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              // VRO FIX: Use onBackground for label color
              color: colorScheme.onBackground.withOpacity(0.8),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              // VRO FIX: Use theme secondary for accent, else use onBackground
              color:
                  isAccent ? colorScheme.secondary : colorScheme.onBackground,
            ),
          ),
        ],
      ),
    );
  }
}
