import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../services/cart_service.dart';
import '../../../services/order_service.dart';
import '../../../utils/constants.dart';
import '../home/user_home_screen.dart'; // To navigate back to home

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final TextEditingController _addressController = TextEditingController(
    text: '123 Tech Lane, Silicon Valley, CA 94043',
  );

  String? _selectedPaymentMethod = 'Credit Card'; 
  bool _isLoading = false;
  
  // VRO NEW STATE VARIABLES FOR MOCK PAYMENT DETAILS
  String? _creditCardNumber;
  String? _paypalEmail;

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  // --- Payment Prompt Dialog Function (VRO ADDITION) ---
  Future<void> _promptForPaymentDetails(String method) async {
    final colorScheme = Theme.of(context).colorScheme;
    final formKey = GlobalKey<FormState>();
    
    // Local controllers for the dialog
    TextEditingController tempController1 = TextEditingController();
    TextEditingController tempController2 = TextEditingController();
    TextEditingController tempController3 = TextEditingController();

    if (method == 'Credit Card' && _creditCardNumber != null) {
      // In a real app, only partial data would be pre-filled for security
    } else if (method == 'PayPal' && _paypalEmail != null) {
      tempController1.text = _paypalEmail!;
    }
    
    // Set field configuration based on payment method
    List<Widget> formFields;
    String dialogTitle;

    if (method == 'Credit Card') {
      dialogTitle = 'Enter Card Details';
      formFields = [
        TextFormField(
          controller: tempController1,
          keyboardType: TextInputType.number,
          maxLength: 16,
          decoration: _inputDecoration('Card Number', colorScheme).copyWith(counterText: ''),
          style: TextStyle(color: colorScheme.onSurface),
          validator: (value) => value!.length != 16 ? 'Enter 16 digits' : null,
        ),
        const SizedBox(height: kPadding / 2),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: tempController2,
                keyboardType: TextInputType.text,
                decoration: _inputDecoration('MM/YY', colorScheme),
                style: TextStyle(color: colorScheme.onSurface),
                validator: (value) => value!.isEmpty ? 'Req' : null,
              ),
            ),
            const SizedBox(width: kPadding),
            Expanded(
              child: TextFormField(
                controller: tempController3,
                keyboardType: TextInputType.number,
                maxLength: 3,
                obscureText: true,
                decoration: _inputDecoration('CVV', colorScheme).copyWith(counterText: ''),
                style: TextStyle(color: colorScheme.onSurface),
                validator: (value) => value!.length != 3 ? '3 digits' : null,
              ),
            ),
          ],
        ),
      ];
    } else if (method == 'PayPal') {
      dialogTitle = 'Enter PayPal Login';
      formFields = [
        TextFormField(
          controller: tempController1,
          keyboardType: TextInputType.emailAddress,
          decoration: _inputDecoration('PayPal Email', colorScheme),
          style: TextStyle(color: colorScheme.onSurface),
          validator: (value) => value!.isEmpty || !value.contains('@') ? 'Enter valid email' : null,
        ),
        const SizedBox(height: kPadding / 2),
        TextFormField(
          controller: tempController2,
          obscureText: true,
          decoration: _inputDecoration('Password', colorScheme),
          style: TextStyle(color: colorScheme.onSurface),
          validator: (value) => value!.isEmpty ? 'Password required' : null,
        ),
      ];
    } else {
      return; // Should not happen
    }


    await showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: colorScheme.surface,
        title: Text(dialogTitle, style: TextStyle(color: colorScheme.onSurface)),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: formFields,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: Text('Cancel', style: TextStyle(color: colorScheme.onSurface.withOpacity(0.7))),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                if (method == 'Credit Card') {
                  setState(() {
                    // Save card number (mock saving)
                    _creditCardNumber = tempController1.text;
                  });
                } else if (method == 'PayPal') {
                  setState(() {
                    // Save PayPal email (mock saving)
                    _paypalEmail = tempController1.text;
                  });
                }
                Navigator.of(dialogCtx).pop();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.secondary,
            ),
            child: Text('Save Details', style: TextStyle(color: colorScheme.onSecondary)),
          ),
        ],
      ),
    );
  }

  // --- Place Order Handler (VRO UPDATED LOGIC) ---
  Future<void> _handlePlaceOrder() async {
    final cartService = context.read<CartService>();
    final orderService = context.read<OrderService>();
    final colorScheme = Theme.of(context).colorScheme;

    if (_addressController.text.isEmpty || _selectedPaymentMethod == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill in all details.')),
        );
      }
      return;
    }
    
    // VRO FIX: Enforce payment detail entry for non-COD methods
    if (_selectedPaymentMethod == 'Credit Card' && _creditCardNumber == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter your Credit Card details.')),
        );
      }
      return;
    }

    if (_selectedPaymentMethod == 'PayPal' && _paypalEmail == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter your PayPal details.')),
        );
      }
      return;
    }
    // VRO FIX END

    if (cartService.itemCount == 0 || cartService.subtotal == 0.0) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Your cart is empty. Please add items to place an order.')),
        );
      }
      return;
    }

    if (mounted) {
      setState(() {
        _isLoading = true;
      });
    }

    bool success = false;
    try {
      print('*** DEBUG: Attempting to place order...');
      success = await orderService.placeOrder(
        items: cartService.cartItems,
        total: cartService.totalAmount,
        paymentMethod: _selectedPaymentMethod!,
        address: _addressController.text,
        // In a real app, you would pass the actual payment tokens/data here
      ); 
      print('*** DEBUG: Order success status: $success');
    } catch (e) {
      print('Order placement failed due to unexpected exception: $e');
      success = false;
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false; 
        });
      }
    }

    if (mounted) { 
      if (success) {
        print('*** DEBUG: Order SUCCESS! Preparing to show dialog.');
        _showOrderSuccessDialog();
      } else {
        print('*** DEBUG: Order FAILURE! Showing SnackBar.');
        // VRO FIX: Ensure SnackBar text is visible on red background
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Order placement failed. The transaction could not be completed.', 
                style: TextStyle(color: colorScheme.surface) // Light text on dark/red background
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
  
  // --- Success Dialog (No Change) ---
  void _showOrderSuccessDialog() {
    print('*** DEBUG: Showing Order Success Dialog.');
    final totalAmount = context.read<CartService>().totalAmount.toStringAsFixed(2);
    final cartService = context.read<CartService>(); 
    final colorScheme = Theme.of(context).colorScheme;

    showDialog(
      context: context, 
      barrierDismissible: false,
      builder: (dialogCtx) => AlertDialog(
        // VRO FIX: Use theme colors for AlertDialog elements
        backgroundColor: colorScheme.surface,
        title: Text('🎉 Order Placed Successfully!', style: TextStyle(color: colorScheme.primary)),
        content: Text(
          _selectedPaymentMethod == 'Cash on Delivery'
            ? 'Your order will be delivered to you soon. Please keep \$$totalAmount ready for Cash on Delivery.'
            : 'Your order has been placed and payment confirmed. Thank you for shopping with us!',
            style: TextStyle(color: colorScheme.onSurface.withOpacity(0.8)),
        ),
        actions: [
          TextButton(
            onPressed: () {
              print('*** DEBUG: Continue Shopping pressed. Navigating to Home.');
              
              // 1. Dismiss the dialog first.
              Navigator.of(dialogCtx).pop(); 
              
              // VRO FINAL FIX: Defer clearing the cart to a microtask.
              // This ensures that the cart update is processed after the dialog dismissal and
              // subsequent navigation, avoiding potential widget tree rebuild conflicts.
              Future.microtask(() {
                cartService.clearCart(); 
              });
              
              // 2. Navigate to Home
              if (mounted) {
                // Pop until the first route (UserHomeScreen)
                Navigator.of(context).popUntil((route) => route.isFirst);
              }
            },
            // VRO FIX: Use primary color for text button
            child: Text('Continue Shopping', style: TextStyle(color: colorScheme.primary)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cartService = context.watch<CartService>();
    final colorScheme = Theme.of(context).colorScheme;
    final bool isCartEmpty = cartService.itemCount == 0 || cartService.subtotal == 0.0;

    return Scaffold(
      backgroundColor: colorScheme.background,
      appBar: AppBar(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary, // Changed to onPrimary for contrast
        title: const Text('Checkout'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(kPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Shipping Information', Icons.local_shipping),
            _buildShippingForm(context),
            const SizedBox(height: kPadding * 1.5),
            _buildSectionTitle('Payment Method', Icons.credit_card),
            _buildPaymentOptions(context),
            const SizedBox(height: kPadding * 1.5),
            _buildSectionTitle('Final Summary', Icons.receipt),
            _buildOrderSummary(context, cartService),
            const SizedBox(height: kPadding * 2),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: (_isLoading || isCartEmpty) ? null : _handlePlaceOrder, 
                icon: _isLoading 
                    ? SizedBox(
                        height: 20, width: 20, 
                        child: CircularProgressIndicator(color: colorScheme.onPrimary, strokeWidth: 2)
                      ) 
                    : Icon(Icons.check_circle_outline, color: colorScheme.onPrimary),
                label: Text(
                  _isLoading ? 'Placing Order...' : 'Confirm & Place Order',
                  style: TextStyle(fontSize: 18, color: colorScheme.onPrimary),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.secondary, // Changed to secondary for action button
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(kBorderRadius),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // VRO FIX: Added context parameter to access Theme
  Widget _buildSectionTitle(String title, IconData icon) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: kPadding / 2),
      child: Row(
        children: [
            // VRO FIX: Use primary color for icon
          Icon(icon, color: colorScheme.primary),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle( 
              fontSize: 18,
              fontWeight: FontWeight.bold,
              // VRO FIX: Use primary color for text
              color: colorScheme.primary,
            ),
          ),
          // VRO ADDITION: Show status for payment methods
          if (title == 'Payment Method') 
            Padding(
              padding: const EdgeInsets.only(left: kPadding / 2),
              child: Text(
                _getPaymentStatusText(colorScheme),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _getPaymentStatusColor(colorScheme),
                ),
              ),
            ),
        ],
      ),
    );
  }
  
  // VRO ADDITION: Helper to show payment status
  String _getPaymentStatusText(ColorScheme colorScheme) {
    if (_selectedPaymentMethod == 'Cash on Delivery') return '(Ready)';
    if (_selectedPaymentMethod == 'Credit Card' && _creditCardNumber != null) return '(Details Saved)';
    if (_selectedPaymentMethod == 'PayPal' && _paypalEmail != null) return '(Details Saved)';
    if (_selectedPaymentMethod == 'Credit Card' || _selectedPaymentMethod == 'PayPal') return '(Required)';
    return '';
  }

  // VRO ADDITION: Helper to color payment status
  Color _getPaymentStatusColor(ColorScheme colorScheme) {
    if (_selectedPaymentMethod == 'Cash on Delivery') return colorScheme.secondary;
    if (_selectedPaymentMethod == 'Credit Card' && _creditCardNumber != null) return colorScheme.secondary;
    if (_selectedPaymentMethod == 'PayPal' && _paypalEmail != null) return colorScheme.secondary;
    return colorScheme.error;
  }

  // VRO FIX: Added context parameter to access Theme
  Widget _buildShippingForm(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
        // VRO FIX: Use theme surface color for Card background
        color: colorScheme.surface,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kBorderRadius)),
      child: Padding(
        padding: const EdgeInsets.all(kPadding),
        child: TextFormField(
          controller: _addressController,
          maxLines: 3,
          decoration: _inputDecoration('Shipping Address', colorScheme),
          // VRO FIX: Set input text color
          style: TextStyle(color: colorScheme.onSurface),
          validator: (value) => value!.isEmpty ? 'Address is required.' : null,
        ),
      ),
    );
  }

  // VRO FIX: Added context parameter to access Theme
  Widget _buildPaymentOptions(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
        // VRO FIX: Use theme surface color for Card background
        color: colorScheme.surface,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kBorderRadius)),
      child: Column(
        children: [
          RadioListTile<String>(
              // VRO FIX: Use onSurface for text color
            title: Text('Credit Card', style: TextStyle(color: colorScheme.onSurface)),
            value: 'Credit Card',
            groupValue: _selectedPaymentMethod,
            // VRO FIX: Use accent color for active radio button
            activeColor: colorScheme.secondary,
            onChanged: (value) {
              setState(() => _selectedPaymentMethod = value);
              // VRO ACTION: If selected, prompt for details
              if (value == 'Credit Card') {
                _promptForPaymentDetails('Credit Card');
              }
            },
          ),
          RadioListTile<String>(
              // VRO FIX: Use onSurface for text color
            title: Text('PayPal', style: TextStyle(color: colorScheme.onSurface)),
            value: 'PayPal',
            groupValue: _selectedPaymentMethod,
            // VRO FIX: Use accent color for active radio button
            activeColor: colorScheme.secondary,
            onChanged: (value) {
              setState(() => _selectedPaymentMethod = value);
              // VRO ACTION: If selected, prompt for details
              if (value == 'PayPal') {
                _promptForPaymentDetails('PayPal');
              }
            },
          ),
          RadioListTile<String>(
              // VRO FIX: Use onSurface for text color
            title: Text('Cash on Delivery', style: TextStyle(color: colorScheme.onSurface)),
            value: 'Cash on Delivery',
            groupValue: _selectedPaymentMethod,
            // VRO FIX: Use accent color for active radio button
            activeColor: colorScheme.secondary,
            onChanged: (value) {
              setState(() {
                _selectedPaymentMethod = value;
                // VRO ACTION: Clear details if switching to COD
                _creditCardNumber = null;
                _paypalEmail = null;
              });
            },
          ),
        ],
      ),
    );
  }
  
  // VRO FIX: Added context parameter to access Theme
  Widget _buildOrderSummary(BuildContext context, CartService cartService) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
        // VRO FIX: Use theme surface color for Card background
        color: colorScheme.surface,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kBorderRadius)),
      child: Padding(
        padding: const EdgeInsets.all(kPadding),
        child: Column(
          children: [
            _summaryRow(context, 'Subtotal:', cartService.subtotal),
            _summaryRow(context, 'Shipping:', CartService.shippingFee),
            // VRO FIX: Use onSurface for divider color
            Divider(color: colorScheme.onSurface.withOpacity(0.5)),
            _summaryRow(context, 'Total Amount:', cartService.totalAmount, isTotal: true),
          ],
        ),
      ),
    );
  }

  // VRO FIX: Added context parameter to access Theme
  Widget _summaryRow(BuildContext context, String title, double amount, {bool isTotal = false}) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: isTotal ? 18 : 16,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              // VRO FIX: Use onSurface color for text
              color: isTotal ? colorScheme.onSurface : colorScheme.onSurface.withOpacity(0.8),
            ),
          ),
          Text(
            '\$${amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: isTotal ? 18 : 16,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
              // VRO FIX: Use accent color for total, onSurface for others
              color: isTotal ? colorScheme.secondary : colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
  
  // VRO FIX: Added colorScheme parameter
  InputDecoration _inputDecoration(String label, ColorScheme colorScheme) {
    return InputDecoration(
      labelText: label,
        // VRO FIX: Set label text color
        labelStyle: TextStyle(color: colorScheme.onSurface.withOpacity(0.7)),
        // VRO FIX: Use surface color as fill color
      fillColor: colorScheme.surface,
        // VRO FIX: Must be true for fillColor to work
        filled: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(kBorderRadius),
        // VRO FIX: Use onSurface for border color
        borderSide: BorderSide(color: colorScheme.onSurface.withOpacity(0.3)),
      ),
        // VRO FIX: Use primary color for focus border
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(kBorderRadius),
          borderSide: BorderSide(color: colorScheme.primary, width: 2.0),
        ),
    );
  }
}