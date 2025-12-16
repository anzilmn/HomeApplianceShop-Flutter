// screens/user_app/home/user_home_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../services/auth_service.dart';
import '../../../services/product_service.dart';
import '../../../utils/constants.dart';
import '../../../models/category.dart';
import '../../../widgets/product_card.dart';
import '../../../widgets/user_bottom_nav.dart'; 
import '../cart/cart_screen.dart';
import '../profile/user_profile_screen.dart';
import '../orders/order_history_screen.dart';
import '../category/category_browsing_screen.dart';

class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({super.key});

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  int _currentIndex = 0; // 0: Shop, 1: Categories, 2: Orders, 3: Account

  // List of main screens for the bottom navigation
  final List<Widget> _screens = [
    const _ProductListScreenContent(), // Tab 0: Shop/Products
    const CategoryBrowsingScreen(),    // Tab 1: Categories
    const OrderHistoryScreen(),        // Tab 2: Orders
    const UserProfileScreen(),         // Tab 3: Account (Profile)
  ];

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  // Custom titles for the AppBar based on the selected tab
  String _getAppBarTitle(int index) {
    switch (index) {
      case 0:
        return 'Shop';
      case 1:
        return 'Browse Categories';
      case 2:
        return 'My Orders';
      case 3:
        return 'My Account';
      default:
        return kAppName;
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();
    final userName =
        authService.currentUser?.name.split(' ').first ?? 'Shopper';

    // VRO FIX: Get ColorScheme for all theme-aware colors
    final colorScheme = Theme.of(context).colorScheme;

    // VRO FIX: Determine foreground color based on theme brightness
    final bool isDarkMode =
        Theme.of(context).brightness == Brightness.dark;

    final Color appBarForegroundColor =
        isDarkMode ? Colors.black : Colors.white;

    return Scaffold(
      backgroundColor: colorScheme.background,
      appBar: AppBar(
        backgroundColor: colorScheme.primary,
        foregroundColor: appBarForegroundColor,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome back, $userName!',
              style: TextStyle(
                fontSize: 16,
                color: appBarForegroundColor,
              ),
            ),
            Text(
              _getAppBarTitle(_currentIndex),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: appBarForegroundColor,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.shopping_cart_outlined,
              color: appBarForegroundColor,
            ),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const CartScreen(),
                ),
              );
            },
          ),
          const SizedBox(width: kPadding / 2),
        ],
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: UserBottomNav(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
      ),
    );
  }
}

// --- 0. SHOP TAB CONTENT: Product List and Filters (NOW STATEFUL) ---

class _ProductListScreenContent extends StatefulWidget {
  const _ProductListScreenContent();

  @override
  State<_ProductListScreenContent> createState() =>
      _ProductListScreenContentState();
}

// VRO FIX: Converted to State to manage pagination state
class _ProductListScreenContentState
    extends State<_ProductListScreenContent> {
  int _currentPage = 1;
  static const int _productsPerPage = 9; // VRO: 9 products per page

  void _nextPage() {
    setState(() {
      _currentPage++;
    });
  }

  void _previousPage() {
    if (_currentPage > 1) {
      setState(() {
        _currentPage--;
      });
    }
  }

  // Helper method to reset page when filters change
  void resetPage() {
    if (_currentPage != 1) {
      setState(() {
        _currentPage = 1;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final productService = context.watch<ProductService>();
    final colorScheme = Theme.of(context).colorScheme;

    if (productService.isLoading) {
      return Center(
        child: CircularProgressIndicator(
          color: colorScheme.secondary,
        ),
      );
    }

    final allFilteredProducts = productService.products;
    final totalProducts = allFilteredProducts.length;

    final totalPages =
        (totalProducts / _productsPerPage).ceil();

    final startIndex = (_currentPage - 1) * _productsPerPage;

    if (startIndex >= totalProducts &&
        totalProducts > 0 &&
        _currentPage > 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        resetPage();
      });
      return const SizedBox.shrink();
    }

    final endIndex = startIndex + _productsPerPage <= totalProducts
        ? startIndex + _productsPerPage
        : totalProducts;

    final productsOnPage =
        allFilteredProducts.sublist(startIndex, endIndex);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            top: kPadding,
            left: kPadding,
            right: kPadding,
            bottom: kPadding / 2,
          ),
          child: _SearchTextField(
            productService: productService,
            onFilterChange: resetPage,
          ),
        ),
        CategoryFilterBar(
          productService: productService,
          onFilterChange: resetPage,
        ),
        if (totalPages > 1)
          _PaginationControl(
            currentPage: _currentPage,
            totalPages: totalPages,
            onNext: _nextPage,
            onPrevious: _previousPage,
          ),
        Expanded(
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: kPadding),
            child: allFilteredProducts.isEmpty
                ? Center(
                    child: Text(
                      productService.searchQuery.isNotEmpty ||
                              productService.selectedCategoryId != null
                          ? 'No results found for current filters.'
                          : 'No products available.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colorScheme.onBackground
                            .withOpacity(0.6),
                      ),
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.only(
                      top: kPadding,
                      bottom: kPadding,
                    ),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.7,
                      crossAxisSpacing: kPadding,
                      mainAxisSpacing: kPadding,
                    ),
                    itemCount: productsOnPage.length,
                    itemBuilder: (context, index) {
                      final product = productsOnPage[index];
                      return ProductCard(product: product);
                    },
                  ),
          ),
        ),
      ],
    );
  }
}

// --- Pagination Control Widget ---

class _PaginationControl extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const _PaginationControl({
    required this.currentPage,
    required this.totalPages,
    required this.onNext,
    required this.onPrevious,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: kPadding,
        vertical: kPadding / 2,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: Icon(
              Icons.arrow_back_ios,
              color: currentPage > 1
                  ? colorScheme.primary
                  : colorScheme.onSurface.withOpacity(0.3),
            ),
            onPressed: currentPage > 1 ? onPrevious : null,
          ),
          Text(
            'Page $currentPage of $totalPages',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.arrow_forward_ios,
              color: currentPage < totalPages
                  ? colorScheme.primary
                  : colorScheme.onSurface.withOpacity(0.3),
            ),
            onPressed: currentPage < totalPages ? onNext : null,
          ),
        ],
      ),
    );
  }
}

// --- Search Text Field ---

class _SearchTextField extends StatefulWidget {
  final ProductService productService;
  final VoidCallback onFilterChange;

  const _SearchTextField({
    required this.productService,
    required this.onFilterChange,
  });

  @override
  State<_SearchTextField> createState() =>
      __SearchTextFieldState();
}

class __SearchTextFieldState extends State<_SearchTextField> {
  final TextEditingController _controller =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.text = widget.productService.searchQuery;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return TextField(
      controller: _controller,
      style: TextStyle(color: colorScheme.onSurface),
      onChanged: (value) {
        widget.onFilterChange();
        widget.productService.searchProducts(value);
      },
      decoration: InputDecoration(
        labelText: 'Search Products...',
        hintText: 'e.g., Samsung TV or Fridge',
        prefixIcon:
            Icon(Icons.search, color: colorScheme.primary),
        suffixIcon: _controller.text.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _controller.clear();
                  widget.onFilterChange();
                  widget.productService.searchProducts('');
                },
              )
            : null,
        filled: true,
        fillColor: colorScheme.surface,
        border: OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(kBorderRadius),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

// --- Category Filter Bar ---

class CategoryFilterBar extends StatelessWidget {
  final ProductService productService;
  final VoidCallback onFilterChange;

  const CategoryFilterBar({
    super.key,
    required this.productService,
    required this.onFilterChange,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final allCategory =
        Category(id: null, name: 'All', iconPath: null);

    final categories = [
      allCategory,
      ...productService.categories,
    ];

    return Container(
      height: 50,
      color: colorScheme.surface,
      padding:
          const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected =
              category.id == productService.selectedCategoryId;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: ChoiceChip(
              label: Text(category.name),
              selected: isSelected,
              selectedColor:
                  colorScheme.secondary.withOpacity(0.8),
              onSelected: (_) {
                onFilterChange();
                productService.filterProducts(category.id);
              },
            ),
          );
        },
      ),
    );
  }
}
