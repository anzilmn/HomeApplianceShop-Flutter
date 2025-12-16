// services/order_service.dart

import 'package:flutter/material.dart';

import '../models/order.dart';
import '../models/cart_item.dart';
import '../models/order_item.dart';

import '../data/repositories/order_repository.dart';
import 'auth_service.dart';
import 'cart_service.dart';
import 'product_service.dart';

class OrderService with ChangeNotifier {
  final OrderRepository _orderRepository = OrderRepository();

  // Dependencies (Injected via ProxyProvider)
  final AuthService authService;
  final CartService cartService;
  final ProductService productService;

  // ---------------------------------------------------------------------------
  // STATE
  // ---------------------------------------------------------------------------
  List<Order> _userOrders = [];
  List<Order> _allOrders = [];
  bool _isLoading = false;

  // ---------------------------------------------------------------------------
  // GETTERS
  // ---------------------------------------------------------------------------
  List<Order> get userOrders => _userOrders;
  List<Order> get allOrders => _allOrders;
  bool get isLoading => _isLoading;

  // VRO FIX: 7. GET PENDING ORDER COUNT (for Admin Dashboard notification)
  int get pendingOrderCount {
    // We assume orders with status 'Pending' are new and require action.
    return _allOrders.where((order) => order.status == 'Pending').length;
  }

  OrderService(
    this.authService,
    this.cartService,
    this.productService,
  );

  // ---------------------------------------------------------------------------
  // SAFE NOTIFY (prevents "called after dispose")
  // ---------------------------------------------------------------------------
  void safeNotifyListeners() {
    if (hasListeners) {
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // 1. PLACE ORDER
  // FINAL FIX: Local stock update + single loading notifier
  // ---------------------------------------------------------------------------
  Future<bool> placeOrder({
    required List<CartItem> items,
    required double total,
    required String paymentMethod,
    required String address,
  }) async {
    if (!authService.isAuthenticated ||
        authService.currentUser?.id == null ||
        items.isEmpty) {
      return false;
    }

    _isLoading = true;
    safeNotifyListeners();

    bool result = false;

    try {
      final userId = authService.currentUser!.id!;

      final orderId = await _orderRepository.createOrder(
        userId: userId,
        totalAmount: total,
        items: items,
        paymentMethod: paymentMethod,
      );

      if (orderId > 0) {
        // Update local product stock immediately
        await productService.updateLocalStockAfterPurchase(items);

        // Refresh orders silently
        await fetchUserOrders(notify: false);

        if (authService.isAdmin) {
          // VRO FIX: Update all orders so the admin dashboard count is accurate
          await fetchAllOrders(notify: false); 
        }
        
        // VRO FINAL FIX: Clear the cart after a successful order!
        cartService.clearCart();

        result = true;
      }
    } catch (e) {
      debugPrint('OrderService Error (placeOrder): $e');
      result = false;
    } finally {
      _isLoading = false;
      safeNotifyListeners();
    }

    return result;
  }

  // ---------------------------------------------------------------------------
  // 2. FETCH USER ORDERS
  // Added notify flag to avoid UI flicker
  // ---------------------------------------------------------------------------
  Future<void> fetchUserOrders({bool notify = true}) async {
    if (!authService.isAuthenticated ||
        authService.currentUser?.id == null) {
      _userOrders = []; // VRO FIX: Clear state if not authenticated
      if (notify) safeNotifyListeners();
      return;
    }

    if (notify) {
      _isLoading = true;
      safeNotifyListeners();
    }

    _userOrders = await _orderRepository.getOrdersByUserId(
      authService.currentUser!.id!,
    );

    if (notify) {
      _isLoading = false;
      safeNotifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // 3. ADMIN: FETCH ALL ORDERS
  // VRO FIX: Added notify flag
  // ---------------------------------------------------------------------------
  Future<void> fetchAllOrders({bool notify = true}) async {
    if (!authService.isAdmin) {
      _allOrders = []; // VRO FIX: Clear state if not admin
      if (notify) safeNotifyListeners();
      return;
    }

    if (notify) {
      _isLoading = true;
      safeNotifyListeners();
    }

    _allOrders = await _orderRepository.getAllOrders();

    if (notify) {
      _isLoading = false;
      safeNotifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // 4. UPDATE ORDER STATUS (ADMIN)
  // ---------------------------------------------------------------------------
  Future<void> updateOrderStatus(int orderId, String newStatus) async {
    await _orderRepository.updateOrderStatus(orderId, newStatus);
    // This helper automatically updates _allOrders, triggering the pendingOrderCount getter to refresh via notifyListeners()
    _updateLocalOrderStatus(orderId, newStatus);
    safeNotifyListeners();
  }

  // ---------------------------------------------------------------------------
  // 5. CANCEL ORDER (USER)
  // Correct stock reversal + single notifier
  // ---------------------------------------------------------------------------
  Future<void> cancelOrder(
    int orderId,
    String reason,
    List<OrderItem> items,
  ) async {
    try {
      debugPrint(
        'OrderService: Reversing stock for cancelled order $orderId',
      );

      // 1. Reverse product stock
      await productService.revertStock(items);

      // 2. Update DB order status + reason
      await _orderRepository.cancelOrder(orderId, reason);

      // 3. Update local state
      _updateLocalOrderStatus(orderId, 'Cancelled');

      // 4. Refresh silently
      await fetchUserOrders(notify: false);

      // 5. Notify ONCE
      safeNotifyListeners();
    } catch (e) {
      debugPrint('OrderService Error (cancelOrder): $e');
      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // 6. DELETE ALL USER ORDER HISTORY
  // ---------------------------------------------------------------------------
  Future<void> deleteAllOrders() async {
    if (!authService.isAuthenticated ||
        authService.currentUser?.id == null) return;

    _isLoading = true;
    safeNotifyListeners();

    try {
      final userId = authService.currentUser!.id!;
      await _orderRepository.deleteAllOrdersForUser(userId);

      // Clear local state immediately
      _userOrders = [];
    } catch (e) {
      debugPrint('OrderService Error (deleteAllOrders): $e');
      rethrow;
    } finally {
      _isLoading = false;
      safeNotifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // 7. VRO FIX: RESET STATE ON LOGOUT (CRITICAL)
  // ---------------------------------------------------------------------------
  void resetState() {
    _userOrders = [];
    _allOrders = [];
    _isLoading = false;
    // Do NOT notifyListeners here, it will be done once by the Auth service
    // after all services have been reset. However, calling it here is safe too.
    safeNotifyListeners(); 
  }

  // ---------------------------------------------------------------------------
  // HELPER: Update order in both user & admin lists
  // VRO FIX: Reverted from copyWith to manual object creation
  // ---------------------------------------------------------------------------
  void _updateLocalOrderStatus(int orderId, String newStatus) {
    // Update user orders
    final userIndex = _userOrders.indexWhere((o) => o.id == orderId);
    if (userIndex != -1) {
      final oldOrder = _userOrders[userIndex];
      _userOrders[userIndex] = Order(
        id: oldOrder.id,
        userId: oldOrder.userId,
        totalAmount: oldOrder.totalAmount,
        items: oldOrder.items,
        orderDate: oldOrder.orderDate,
        paymentMethod: oldOrder.paymentMethod,
        status: newStatus,
        userName: oldOrder.userName,
        cancellationReason: oldOrder.cancellationReason,
      );
    }

    // Update admin orders
    final allIndex = _allOrders.indexWhere((o) => o.id == orderId);
    if (allIndex != -1) {
      final oldOrder = _allOrders[allIndex];
      _allOrders[allIndex] = Order(
        id: oldOrder.id,
        userId: oldOrder.userId,
        totalAmount: oldOrder.totalAmount,
        items: oldOrder.items,
        orderDate: oldOrder.orderDate,
        paymentMethod: oldOrder.paymentMethod,
        status: newStatus,
        userName: oldOrder.userName,
        cancellationReason: oldOrder.cancellationReason,
      );
    }
  }
}