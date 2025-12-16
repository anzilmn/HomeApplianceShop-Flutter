  // screens/user_app/orders/order_history_screen.dart

  import 'package:flutter/material.dart';
  import 'package:provider/provider.dart';

  import '../../../services/order_service.dart';
  import '../../../models/order.dart';
  import '../../../utils/constants.dart';
  import '../../../widgets/loading_indicator.dart';

  import 'order_details_screen.dart';

  // <<< UPDATED IMPORTS FOR CANCELLATION SCREENS >>>
  import 'cancellation_confirmation_screen.dart'; // COD confirmation
  import 'order_refund_screen.dart'; // Online payment refund screen

  // -----------------------------------------------------------------------------
  // Cancel Order Dialog
  // -----------------------------------------------------------------------------

  class CancelOrderDialog extends StatefulWidget {
    final Order order;
    final VoidCallback onCancellationComplete;

    const CancelOrderDialog({
      super.key,
      required this.order,
      required this.onCancellationComplete,
    });

    @override
    State<CancelOrderDialog> createState() => _CancelOrderDialogState();
  }

  class _CancelOrderDialogState extends State<CancelOrderDialog> {
    String _reason = '';
    bool _isCancelling = false;

    Future<void> _submitCancellation(BuildContext context) async {
      if (_reason.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please provide a reason for cancellation.'),
          ),
        );
        return;
      }

      setState(() => _isCancelling = true);

      try {
        final orderService =
            Provider.of<OrderService>(context, listen: false);

        // DEBUG LOGS
        debugPrint('--- CANCELLATION DEBUG START ---');
        debugPrint('Order ID: ${widget.order.id}');
        debugPrint('Reason: $_reason');
        for (var item in widget.order.items) {
          debugPrint(
            'Product ID: ${item.productId}, Qty: ${item.quantity}',
          );
        }
        debugPrint('--- CANCELLATION DEBUG END ---');

        await orderService.cancelOrder(
          widget.order.id!,
          _reason,
          widget.order.items,
        );

        await orderService.fetchUserOrders(notify: false);

        if (mounted) Navigator.of(context).pop();

        final paymentMethod = widget.order.paymentMethod;

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Order successfully cancelled.')),
          );

          if (paymentMethod == kPaymentMethodCOD) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => CancellationConfirmationScreen(
                  orderId: widget.order.id!,
                ),
              ),
            );
          } else {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => OrderRefundScreen(order: widget.order),
              ),
            );
          }

          widget.onCancellationComplete();
        }
      } catch (e) {
        if (mounted) {
          if (Navigator.of(context).canPop()) Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to cancel order: $e')),
          );
        }
      } finally {
        if (mounted) setState(() => _isCancelling = false);
      }
    }

    @override
    Widget build(BuildContext context) {
      final colorScheme = Theme.of(context).colorScheme;
      final textTheme = Theme.of(context).textTheme;

      return AlertDialog(
        backgroundColor: colorScheme.surface,
        title: Text('Cancel Order?', style: textTheme.titleLarge),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order #${widget.order.id} will be cancelled.',
              style: textTheme.bodyLarge!
                  .copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: kPadding),
            Text(
              'Please tell us why you are cancelling:',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: kPadding / 2),
            TextField(
              maxLines: 3,
              onChanged: (value) => _reason = value,
              decoration: InputDecoration(
                hintText: 'Enter reason...',
                fillColor: colorScheme.background,
                hintStyle: TextStyle(
                  color: colorScheme.onBackground.withOpacity(0.5),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(kBorderRadius),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child:
                Text('Back', style: TextStyle(color: colorScheme.onSurface)),
          ),
          TextButton(
            onPressed:
                _isCancelling ? null : () => _submitCancellation(context),
            child: _isCancelling
                ? SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colorScheme.primary,
                    ),
                  )
                : const Text(
                    'Confirm Cancellation',
                    style: TextStyle(color: Colors.red),
                  ),
          ),
        ],
      );
    }
  }

  // -----------------------------------------------------------------------------
  // Order History Screen
  // -----------------------------------------------------------------------------

  class OrderHistoryScreen extends StatefulWidget {
    const OrderHistoryScreen({super.key});

    @override
    State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
  }

  class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
    @override
    void initState() {
      super.initState();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Provider.of<OrderService>(context, listen: false)
            .fetchUserOrders();
      });
    }

    Future<void> _refreshOrders() async {
      await Provider.of<OrderService>(context, listen: false)
          .fetchUserOrders();
    }

    void _triggerOrderRefresh() {
      Provider.of<OrderService>(context, listen: false)
          .fetchUserOrders(notify: false);
    }

    Future<void> _deleteAllOrders() async {
      try {
        final orderService =
            Provider.of<OrderService>(context, listen: false);

        await orderService.deleteAllOrders();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('All order history deleted successfully.'),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to delete history: $e')),
          );
        }
      }
    }

    void _showDeleteAllConfirmationDialog(BuildContext context) {
      final colorScheme = Theme.of(context).colorScheme;

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: colorScheme.surface,
          title: Text(
            'Delete ALL History?',
            style: TextStyle(color: colorScheme.onSurface),
          ),
          content: Text(
            'This will permanently delete all your order history.',
            style: TextStyle(color: colorScheme.onSurface),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child:
                  Text('Cancel', style: TextStyle(color: colorScheme.onSurface)),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _deleteAllOrders();
              },
              child: const Text(
                'Delete All',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      );
    }

    @override
    Widget build(BuildContext context) {
      final orderService = context.watch<OrderService>();
      final userOrders = orderService.userOrders;
      final colorScheme = Theme.of(context).colorScheme;
      final textTheme = Theme.of(context).textTheme;

      return Scaffold(
        backgroundColor: colorScheme.background,
        appBar: AppBar(
          title: Text(
            '',
            style: textTheme.titleMedium!
                .copyWith(color: colorScheme.onPrimary),
          ),
          backgroundColor: colorScheme.primary,
          elevation: 0,
          automaticallyImplyLeading: true,
          iconTheme: IconThemeData(color: colorScheme.onPrimary),
          actions: [
            if (userOrders.isNotEmpty && !orderService.isLoading)
              IconButton(
                icon: const Icon(
                  Icons.delete_forever_outlined,
                  color: Colors.red,
                ),
                onPressed: () =>
                    _showDeleteAllConfirmationDialog(context),
              ),
          ],
        ),
        body: RefreshIndicator(
          color: colorScheme.primary,
          onRefresh: _refreshOrders,
          child: orderService.isLoading
              ? const LoadingIndicator()
              : userOrders.isEmpty
                  ? Center(
                      child: Text(
                        'You have no order history yet.',
                        style: TextStyle(
                          fontSize: 18,
                          color: colorScheme.onBackground,
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(kPadding),
                      itemCount: userOrders.length,
                      itemBuilder: (_, index) => OrderHistoryTile(
                        order: userOrders[index],
                        onCancellationComplete:
                            _triggerOrderRefresh,
                      ),
                    ),
        ),
      );
    }
  }

  // -----------------------------------------------------------------------------
  // Order History Tile
  // -----------------------------------------------------------------------------

  class OrderHistoryTile extends StatelessWidget {
    final Order order;
    final VoidCallback onCancellationComplete;

    const OrderHistoryTile({
      super.key,
      required this.order,
      required this.onCancellationComplete,
    });

    bool get _isCancellable =>
        order.status != 'Delivered' && order.status != 'Cancelled';

    int get _totalItemQuantity =>
        order.items.fold(0, (sum, item) => sum + item.quantity);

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

    void _showCancellationDialog(BuildContext context) {
      showDialog(
        context: context,
        builder: (_) => CancelOrderDialog(
          order: order,
          onCancellationComplete: onCancellationComplete,
        ),
      );
    }

    @override
    Widget build(BuildContext context) {
      final colorScheme = Theme.of(context).colorScheme;
      final textTheme = Theme.of(context).textTheme;

      return Card(
        color: colorScheme.surface,
        margin: const EdgeInsets.only(bottom: kPadding / 2),
        child: ListTile(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => OrderDetailsScreen(order: order),
            ),
          ),
          leading: Icon(
            Icons.shopping_bag_outlined,
            color: _getStatusColor(order.status),
          ),
          title: Text(
            'Order #${order.id}',
            style: textTheme.titleMedium!
                .copyWith(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            'Items: $_totalItemQuantity | ${order.formattedDate}',
            style: textTheme.bodyMedium,
          ),
          trailing: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '\$${order.totalAmount.toStringAsFixed(2)}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.secondary,
                ),
              ),
              const SizedBox(height: 6),
              if (_isCancellable)
                SizedBox(
                  height: 28,
                  child: OutlinedButton(
                    onPressed: () =>
                        _showCancellationDialog(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }
  }
