// screens/user_app/orders/order_details_screen.dart

import 'package:flutter/material.dart';
import '../../../models/order.dart';
import '../../../models/order_item.dart';
import '../../../utils/constants.dart';
import '../../../widgets/custom_app_bar.dart';
import '../../../widgets/product_image_widget.dart'; // <<< NEW IMPORT

class OrderDetailsScreen extends StatelessWidget {
  final Order order;
  const OrderDetailsScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    // VRO FIX: Get ColorScheme
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      // VRO FIX: Use theme background color
      backgroundColor: colorScheme.background,
      appBar: CustomAppBar(title: 'Order #${order.id}'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(kPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Order Summary Card ---
            _buildSummaryCard(context),
            const SizedBox(height: kPadding),

            // --- Items List Section ---
            _buildSectionTitle(context, 'Items Ordered (${order.items.length})'),
            // Using the updated OrderItemTile
            ...order.items.map((item) => OrderItemTile(item: item)).toList(),

            const SizedBox(height: kPadding),
            // VRO FIX: Theme-aware Divider
            Divider(color: colorScheme.onSurface.withOpacity(0.15)),

            // --- Final Total ---
            _buildTotalRow(
              context,
              'Order Total:',
              '\$${order.totalAmount.toStringAsFixed(2)}',
              isTotal: true,
            ),
          ],
        ),
      ),
    );
  }

  // --- Widget Builders ---

  Widget _buildSummaryCard(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      // VRO FIX: Card will use colorScheme.surface implicitly or explicitly
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kBorderRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(kPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle(context, 'Order Summary'),
            _buildDetailRow(context, 'Order Date:', order.formattedDateTime),
            _buildDetailRow(
              context,
              'Status:',
              order.status,
              color: _getStatusColor(order.status),
            ),
            _buildDetailRow(
              context,
              'Total Items:',
              order.items.length.toString(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(
        bottom: kPadding / 2,
        top: kPadding / 2,
      ),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          // VRO FIX: Use theme primary color for section headings
          color: colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context,
    String label,
    String value, {
    Color? color,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // VRO FIX: Use onSurface for detail labels
          Text(
            label,
            style: TextStyle(
              fontSize: 15,
              color: colorScheme.onSurface.withOpacity(0.8),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              // VRO FIX: Use explicit color if provided (for status), else use theme primary
              color: color ?? colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalRow(
    BuildContext context,
    String label,
    String value, {
    required bool isTotal,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 20,
              fontWeight:
                  isTotal ? FontWeight.bold : FontWeight.normal,
              // VRO FIX: Use onBackground/onSurface for the total label
              color: colorScheme.onBackground,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight:
                  isTotal ? FontWeight.bold : FontWeight.normal,
              // VRO FIX: Use theme secondary/accent color for the final total value
              color: colorScheme.secondary,
            ),
          ),
        ],
      ),
    );
  }

  // Status colors can remain static as they represent fixed states
  Color _getStatusColor(String status) {
    switch (status) {
      case 'Pending':
        return Colors.orange;
      case 'Processing':
        return Colors.blue;
      case 'Delivered':
        return Colors.green;
      case 'Cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

// --- Widget for individual Order Item in Details List (UPDATED) ---

class OrderItemTile extends StatelessWidget {
  final OrderItem item;

  const OrderItemTile({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 8.0),
      child: ListTile(
        leading: SizedBox(
          // Use SizedBox to constrain the size for ProductImageWidget
          width: 50,
          height: 50,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: ProductImageWidget(
              // OrderItem has an imageUrl property
              imageUrl: item.imageUrl,
              fit: BoxFit.cover,
            ),
          ),
        ),
        // VRO FIX: Explicitly set title text color
        title: Text(
          item.productName ?? 'Unknown Product',
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: colorScheme.onSurface,
          ),
        ),
        // VRO FIX: Explicitly set subtitle text color
        subtitle: Text(
          '${item.quantity} x \$${item.unitPrice.toStringAsFixed(2)}',
          style: TextStyle(
            color: colorScheme.onSurface.withOpacity(0.7),
          ),
        ),
        trailing: Text(
          '\$${item.subTotal.toStringAsFixed(2)}',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            // VRO FIX: Use theme accent color for the item subtotal
            color: colorScheme.secondary,
          ),
        ),
      ),
    );
  }
}
