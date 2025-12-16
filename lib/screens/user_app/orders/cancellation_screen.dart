// screens/user_app/orders/cancellation_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/order.dart';
import '../../../services/order_service.dart';
import '../../../utils/constants.dart'; 
import '../../../widgets/custom_app_bar.dart';
import 'order_refund_screen.dart';
// VRO FIX: Import the new COD confirmation screen
import 'cancellation_confirmation_screen.dart';

class CancellationScreen extends StatefulWidget {
  final Order order;
  const CancellationScreen({super.key, required this.order});

  @override
  State<CancellationScreen> createState() => _CancellationScreenState();
}

class _CancellationScreenState extends State<CancellationScreen> {
  // Common cancellation reasons
  final List<String> _reasons = [
    'Ordered wrong product/size/color',
    'Found a better deal elsewhere',
    'Item no longer needed',
    'Delay in delivery time',
    'Other (Please specify)',
  ];

  String? _selectedReason;
  final TextEditingController _otherReasonController = TextEditingController();
  bool _isLoading = false;

  Future<void> _handleCancellation() async {
    final reason = _selectedReason == 'Other (Please specify)'
        ? 'Other: ${_otherReasonController.text}'
        : _selectedReason;

    if (reason == null || reason.isEmpty) {
      // VRO FIX: Use a theme-aware color for SnackBar text if possible, but default is fine here
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select or specify a reason.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final orderService = Provider.of<OrderService>(context, listen: false);
      final orderId = widget.order.id!;

      // 1. Call the service to update status and revert stock
      // VRO FIX: Pass the list of order items (widget.order.items) for stock reversal
      await orderService.cancelOrder(orderId, reason, widget.order.items);

      // VRO FIX: 2. CONDITIONAL NAVIGATION based on payment method
      final nextScreen;

      // Check if the order's payment method matches our COD constant
      if (widget.order.paymentMethod == kPaymentMethodCOD) {
        // COD: No refund needed, show simple confirmation
        nextScreen = CancellationConfirmationScreen(orderId: orderId);
      } else {
        // Digital Payment: Must initiate refund
        nextScreen = OrderRefundScreen(order: widget.order);
      }

      // 3. Navigate to the appropriate screen
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (ctx) => nextScreen,
        ),
      );
    } catch (e) {
      // VRO FIX: Use a theme-aware color for SnackBar text if possible, but default is fine here
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to cancel order: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _otherReasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // VRO FIX: Determine the button text based on payment method
    final String buttonText =
        widget.order.paymentMethod == kPaymentMethodCOD
            ? 'Confirm Cancellation'
            : 'Confirm Cancellation & Initiate Refund';

    return Scaffold(
      // VRO FIX: Use theme background color
      backgroundColor: colorScheme.background,
      appBar: const CustomAppBar(title: 'Cancel Order'),
      body: Padding(
        padding: const EdgeInsets.all(kPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order #${widget.order.id}',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                // VRO FIX: Use onBackground for the main heading text color
                color: colorScheme.onBackground,
              ),
            ),
            const SizedBox(height: kPadding / 2),
            Text(
              'Please select the main reason for cancelling your order.',
              style: TextStyle(
                fontSize: 16,
                // VRO FIX: Use a slightly transparent onBackground for instructional text
                color: colorScheme.onBackground.withOpacity(0.7),
              ),
            ),
            Divider(
              height: kPadding * 2,
              color: colorScheme.onSurface.withOpacity(0.1),
            ), // VRO FIX: Theme-aware divider

            // --- Reason Selection ---
            Expanded(
              child: ListView.builder(
                itemCount: _reasons.length,
                itemBuilder: (context, index) {
                  final reason = _reasons[index];
                  return RadioListTile<String>(
                    // VRO FIX: Explicitly set text color to ensure visibility in dark mode
                    title: Text(
                      reason,
                      style: TextStyle(color: colorScheme.onBackground),
                    ),
                    value: reason,
                    groupValue: _selectedReason,
                    // VRO FIX: Use primary color for the radio button selection
                    activeColor: colorScheme.primary,
                    onChanged: (String? value) {
                      setState(() {
                        _selectedReason = value;
                      });
                    },
                  );
                },
              ),
            ),

            // --- "Other" Input Field ---
            if (_selectedReason == 'Other (Please specify)')
              Padding(
                padding: const EdgeInsets.only(bottom: kPadding),
                child: TextField(
                  controller: _otherReasonController,
                  // VRO FIX: Use onBackground for input text color
                  style: TextStyle(color: colorScheme.onBackground),
                  decoration: InputDecoration(
                    labelText: 'Specify Reason',
                    // VRO FIX: Use onBackground for label/hint color
                    labelStyle: TextStyle(
                      color: colorScheme.onBackground.withOpacity(0.6),
                    ),
                    // VRO FIX: Theme-aware border colors
                    border: const OutlineInputBorder(),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(kBorderRadius),
                      borderSide: BorderSide(
                        color: colorScheme.onSurface.withOpacity(0.4),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(kBorderRadius),
                      borderSide: BorderSide(
                        color: colorScheme.primary,
                        width: 2,
                      ),
                    ),
                  ),
                  maxLines: 2,
                ),
              ),

            // --- Confirm Button ---
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleCancellation,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: kPadding),
                  backgroundColor: kDangerColor, // Keeping red for cancellation action
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(kBorderRadius),
                  ),
                ),
                child: _isLoading
                    ? SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          // VRO FIX: Use a light color (white) for the spinner on the red button
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        buttonText,
                        style: const TextStyle(
                          fontSize: 18,
                          // VRO FIX: Use a light color (white) for the text on the red button
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: kPadding),
          ],
        ),
      ),
    );
  }
}
