// screens/admin_panel/order_management/order_management_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../services/order_service.dart';
import '../../../models/order.dart';
import '../../../utils/constants.dart';
import 'order_details_screen.dart';

class OrderManagementScreen extends StatefulWidget {
  const OrderManagementScreen({super.key});

  @override
  State<OrderManagementScreen> createState() =>
      _OrderManagementScreenState();
}

class _OrderManagementScreenState
    extends State<OrderManagementScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch all orders when the screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<OrderService>(context, listen: false)
          .fetchAllOrders();
    });
  }

  Future<void> _refreshOrders(BuildContext context) async {
    await Provider.of<OrderService>(context, listen: false)
        .fetchAllOrders();
  }

  @override
  Widget build(BuildContext context) {
    // Theme setup
    final colorScheme = Theme.of(context).colorScheme;
    final isDarkMode =
        Theme.of(context).brightness == Brightness.dark;

    // VRO FIX: Conditional App Bar Background Color
    final Color appBarBackgroundColor = isDarkMode
        ? colorScheme.surface
        : Colors.lightBlue.shade700;

    // VRO FIX: Conditional App Bar Foreground Color
    final Color appBarForegroundColor = isDarkMode
        ? colorScheme.onSurface
        : Colors.white;

    final orderService = context.watch<OrderService>();
    final allOrders = orderService.allOrders;

    return Scaffold(
      // VRO FIX: Use theme background color
      backgroundColor: colorScheme.background,
      appBar: AppBar(
        title: const Text('Order Management'),
        backgroundColor: appBarBackgroundColor,
        foregroundColor: appBarForegroundColor,
        titleTextStyle: TextStyle(
          color: appBarForegroundColor,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => _refreshOrders(context),
        // VRO FIX: Indicator color
        color: colorScheme.secondary,
        child: orderService.isLoading
            // VRO FIX: Loading indicator color
            ? Center(
                child: CircularProgressIndicator(
                  color: colorScheme.secondary,
                ),
              )
            : allOrders.isEmpty
                // VRO FIX: Text color
                ? Center(
                    child: Text(
                      'No orders found.',
                      style: TextStyle(
                        color: colorScheme.onBackground,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding:
                        const EdgeInsets.all(kPadding),
                    itemCount: allOrders.length,
                    itemBuilder: (context, index) {
                      final order = allOrders[index];
                      return OrderListTile(order: order);
                    },
                  ),
      ),
    );
  }
}

// --- Widget for individual Order Tile (UPDATED FOR THEME) ---

class OrderListTile extends StatelessWidget {
  final Order order;
  const OrderListTile({super.key, required this.order});

  // VRO FIX: Theme-aware status color getter
  Color _getStatusColor(String status) {
    switch (status) {
      case 'Pending':
        return Colors.orange.shade700;
      case 'Processing':
        return Colors.blue.shade700;
      case 'Shipped':
        return Colors.teal.shade700;
      case 'Delivered':
        return Colors.green.shade700;
      case 'Cancelled':
        return Colors.red.shade700;
      default:
        return Colors.grey.shade700;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 2,
      margin:
          const EdgeInsets.only(bottom: kPadding / 2),
      // VRO FIX: Card background color
      color: colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius:
            BorderRadius.circular(kBorderRadius),
      ),
      child: ListTile(
        onTap: () {
          // Navigate to details screen
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) =>
                  OrderDetailsScreen(order: order),
            ),
          );
        },
        leading: Icon(
          Icons.shopping_bag_outlined,
          // VRO FIX: Leading icon color
          color: colorScheme.primary,
        ),
        title: Text(
          'Order #${order.id}',
          // VRO FIX: Title text color
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
          ),
        ),
        subtitle: Text(
          'Customer: ${order.userName ?? 'N/A'} | '
          'Date: ${order.formattedDate}',
          style: TextStyle(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        trailing: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '\$${order.totalAmount.toStringAsFixed(2)}',
              // VRO FIX: Total amount text color
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: colorScheme.secondary,
              ),
            ),
            const SizedBox(height: 4),
            // Status Chip
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 6,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: _getStatusColor(order.status),
                borderRadius:
                    BorderRadius.circular(10),
              ),
              child: Text(
                order.status,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
