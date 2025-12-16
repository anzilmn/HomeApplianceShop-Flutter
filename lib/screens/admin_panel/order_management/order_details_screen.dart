// screens/admin_panel/order_management/order_details_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../services/order_service.dart';
import '../../../models/order.dart';
import '../../../models/order_item.dart';
import '../../../utils/constants.dart';

class OrderDetailsScreen extends StatefulWidget {
  final Order order;
  const OrderDetailsScreen({super.key, required this.order});

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  late String _currentStatus;
  final List<String> _statusOptions = [
    'Pending',
    'Processing',
    'Shipped',
    'Delivered',
    'Cancelled'
  ];

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.order.status;
  }

  // --- Update Status Handler ---
  Future<void> _updateStatus() async {
    final colorScheme = Theme.of(context).colorScheme;
    final orderService = Provider.of<OrderService>(context, listen: false);

    // Only update if status has changed
    if (_currentStatus != widget.order.status) {
      await orderService.updateOrderStatus(
        widget.order.id!,
        _currentStatus,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Order #${widget.order.id} status updated to $_currentStatus',
          ),
          backgroundColor: colorScheme.primary,
        ),
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDarkMode =
        Theme.of(context).brightness == Brightness.dark;

    final Color appBarBackgroundColor = isDarkMode
        ? colorScheme.surface
        : Colors.lightBlue.shade700;

    final Color appBarForegroundColor = isDarkMode
        ? colorScheme.onSurface
        : Colors.white;

    return Scaffold(
      backgroundColor: colorScheme.background,
      appBar: AppBar(
        title: Text('Order #${widget.order.id} Details'),
        backgroundColor: appBarBackgroundColor,
        foregroundColor: appBarForegroundColor,
        titleTextStyle: TextStyle(
          color: appBarForegroundColor,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(kPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Customer and Date Info ---
            _buildInfoCard(
              context,
              title: 'Order Information',
              children: [
                _infoRow(
                  'Customer:',
                  widget.order.userName ?? 'N/A',
                ),
                _infoRow(
                  'Order Date:',
                  widget.order.formattedDateTime,
                ),
                _infoRow(
                  'Total Amount:',
                  '\$${widget.order.totalAmount.toStringAsFixed(2)}',
                  isTotal: true,
                ),
              ],
            ),
            const SizedBox(height: kPadding),

            // --- Status Update Section ---
            _buildStatusUpdateSection(),
            const SizedBox(height: kPadding),

            // --- Order Items List ---
            _buildSectionTitle(
              'Items Ordered (${widget.order.items.length})',
            ),
            ...widget.order.items
                .map((item) => OrderItemTile(item: item))
                .toList(),

            const SizedBox(height: kPadding * 2),

            // --- Save Button ---
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _updateStatus,
                icon: Icon(
                  Icons.check_circle,
                  color: colorScheme.onSecondary,
                ),
                label: Text(
                  'Save Status Change',
                  style: TextStyle(
                    fontSize: 18,
                    color: colorScheme.onSecondary,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.secondary,
                  padding:
                      const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(kBorderRadius),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Widget Builders ---

  Widget _buildSectionTitle(String title) {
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
          color: colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildInfoCard(
    BuildContext context, {
    required String title,
    required List<Widget> children,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 2,
      color: colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kBorderRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(kPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle(title),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _infoRow(
    String label,
    String value, {
    bool isTotal = false,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 15,
              color: colorScheme.onSurface,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isTotal ? 16 : 15,
              fontWeight:
                  isTotal ? FontWeight.bold : FontWeight.w500,
              color: isTotal
                  ? colorScheme.secondary
                  : colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusUpdateSection() {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 2,
      color: colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kBorderRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(kPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Update Status'),
            DropdownButtonFormField<String>(
              value: _currentStatus,
              dropdownColor: colorScheme.surface,
              decoration: InputDecoration(
                labelText: 'Order Status',
                labelStyle:
                    TextStyle(color: colorScheme.primary),
                prefixIcon: Icon(
                  Icons.update,
                  color: colorScheme.primary,
                ),
                filled: true,
                fillColor: colorScheme.background,
                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(kBorderRadius),
                  borderSide: BorderSide(
                    color: colorScheme.outline,
                    width: 1,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(kBorderRadius),
                  borderSide: BorderSide(
                    color: colorScheme.secondary,
                    width: 2,
                  ),
                ),
              ),
              items: _statusOptions.map((status) {
                return DropdownMenuItem<String>(
                  value: status,
                  child: Text(
                    status,
                    style: TextStyle(
                      color: colorScheme.onSurface,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (String? newValue) {
                if (newValue != null) {
                  setState(() {
                    _currentStatus = newValue;
                  });
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

// --- Widget for individual Order Item in Details List ---

class OrderItemTile extends StatelessWidget {
  final OrderItem item;

  const OrderItemTile({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 8.0),
      color: colorScheme.surface,
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: colorScheme.background,
            borderRadius: BorderRadius.circular(8),
            image: item.imageUrl != null &&
                    item.imageUrl!.isNotEmpty
                ? DecorationImage(
                    image: NetworkImage(item.imageUrl!),
                    fit: BoxFit.cover,
                  )
                : null,
          ),
          child: item.imageUrl == null ||
                  item.imageUrl!.isEmpty
              ? Icon(
                  Icons.inventory,
                  color: colorScheme.primary,
                )
              : null,
        ),
        title: Text(
          item.productName ?? 'Unknown Product',
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: colorScheme.onSurface,
          ),
        ),
        subtitle: Text(
          '${item.quantity} x \$${item.unitPrice.toStringAsFixed(2)}',
          style: TextStyle(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        trailing: Text(
          '\$${item.subTotal.toStringAsFixed(2)}',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: colorScheme.secondary,
          ),
        ),
      ),
    );
  }
}
