import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/cart.dart';
import '../widgets/product_card.dart';
import '../widgets/category_chip.dart';
import '../widgets/cart_drawer.dart';

class HomePage extends StatefulWidget {
  final Cart cart;
  final Function(String) onNavigate;
  final String? loggedInUser;
  final String userRole;
  final VoidCallback? onLogout;

  const HomePage({
    Key? key,
    required this.cart,
    required this.onNavigate,
    this.loggedInUser,
    this.userRole = 'users',
    this.onLogout,
  }) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _selectedCategory = 'All';
  bool _isCartOpen = false;

  @override
  Widget build(BuildContext context) {
    final cart = widget.cart;
    final allProducts = cart.productsList;
    final categories = Product.categories;

    // Filter products
    final filteredProducts = _selectedCategory == 'All'
        ? allProducts
        : allProducts.where((p) => p.category == _selectedCategory).toList();

    // Check screen size for responsiveness
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 950;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: AnimatedBuilder(
        animation: cart,
        builder: (context, child) {
          return Stack(
            children: [
              // Main content scroll
              CustomScrollView(
                slivers: [
                  // Store Closed Banner Overlay
                  if (!cart.isStoreOpen)
                    SliverToBoxAdapter(
                      child: Container(
                        margin: const EdgeInsets.only(left: 24, right: 24, top: 16),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        decoration: BoxDecoration(
                          color: Colors.redAccent.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.redAccent.withOpacity(0.2),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            )
                          ],
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.error_outline, color: Colors.white, size: 24),
                            SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'STORE CLOSED TEMPORARILY',
                                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                                  ),
                                  Text(
                                    'We are currently closed and not accepting new orders. You can browse our products!',
                                    style: TextStyle(color: Colors.white70, fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  // 1. Beautiful Styled App Bar / Header with wave elements
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: HomeHeaderDelegate(
                      cart: cart,
                      isCartOpen: _isCartOpen,
                      onCartToggle: () {
                        setState(() {
                          _isCartOpen = !_isCartOpen;
                        });
                      },
                      topPadding: MediaQuery.of(context).padding.top,
                      onNavigate: widget.onNavigate,
                      loggedInUser: widget.loggedInUser,
                      userRole: widget.userRole,
                      onLogout: widget.onLogout,
                    ),
                  ),

                  // 2. New Arrivals Showcase Slider/Banner (As shown in Image 1 top half)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.star, color: Colors.orangeAccent, size: 22),
                              const SizedBox(width: 8),
                              Text(
                                'Fresh Arrivals',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: Theme.of(context).brightness == Brightness.dark ? Colors.white : const Color(0xFF1A1F36),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          
                          // Responsive New Arrivals Row
                          isDesktop
                              ? Row(
                                  children: [
                                    Expanded(
                                      child: _buildNewArrivalBanner(
                                        name: 'Lazy Cat',
                                        price: '250/-',
                                        desc: 'Biscuit chocolate cold cake sliced perfectly.',
                                        color: const Color(0xFF1545A5),
                                        icon: Icons.cookie,
                                        onAdd: () => cart.addItem(allProducts.firstWhere((p) => p.id == 'new_1')),
                                      ),
                                    ),
                                    const SizedBox(width: 20),
                                    Expanded(
                                      child: _buildNewArrivalBanner(
                                        name: 'Fazea Chocola Cake',
                                        price: '490/-',
                                        desc: 'Deluxe multi-layered chocolate cake slice.',
                                        color: const Color(0xFF8D6E63),
                                        icon: Icons.cake,
                                        onAdd: () => cart.addItem(allProducts.firstWhere((p) => p.id == 'new_2')),
                                      ),
                                    ),
                                  ]
                                )
                              : Column(
                                  children: [
                                    _buildNewArrivalBanner(
                                      name: 'Lazy Cat',
                                      price: '250/-',
                                      desc: 'Biscuit chocolate cold cake sliced perfectly.',
                                      color: const Color(0xFF1545A5),
                                      icon: Icons.cookie,
                                      onAdd: () => cart.addItem(allProducts.firstWhere((p) => p.id == 'new_1')),
                                    ),
                                    const SizedBox(height: 16),
                                    _buildNewArrivalBanner(
                                      name: 'Fazea Chocola Cake',
                                      price: '490/-',
                                      desc: 'Deluxe multi-layered chocolate cake slice.',
                                      color: const Color(0xFF8D6E63),
                                      icon: Icons.cake,
                                      onAdd: () => cart.addItem(allProducts.firstWhere((p) => p.id == 'new_2')),
                                    ),
                                  ],
                                ),
                        ],
                      ),
                    ),
                  ),

                  // 3. Category Horizontal Filter Chips (Salankatia, Koshari, Specials etc.)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 24, bottom: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Explore Categories',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).brightness == Brightness.dark ? Colors.white : const Color(0xFF1A1F36),
                            ),
                          ),
                          const SizedBox(height: 12),
                          
                          // Horizontal list
                          SizedBox(
                            height: 50,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: categories.length,
                              itemBuilder: (context, index) {
                                return CategoryChip(
                                  category: categories[index],
                                  isSelected: _selectedCategory == categories[index],
                                  onTap: () {
                                    setState(() {
                                      _selectedCategory = categories[index];
                                    });
                                  },
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 4. Products Grid Columns matching responsive grid widths
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: size.width < 600
                            ? 1
                            : (size.width < 900
                                ? 2
                                : (size.width < 1250 ? 3 : 4)),
                        crossAxisSpacing: 20,
                        mainAxisSpacing: 24,
                        childAspectRatio: 0.76,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final product = filteredProducts[index];
                          return ProductCard(
                            product: product,
                            onAddToCart: () {
                              if (!cart.isStoreOpen) {
                                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: const Text('Store is currently closed and not accepting new orders.'),
                                    backgroundColor: Colors.redAccent,
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                );
                                return;
                              }
                              cart.addItem(product);
                              ScaffoldMessenger.of(context).hideCurrentSnackBar();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('${product.name} added to cart!'),
                                  backgroundColor: const Color(0xFF1545A5),
                                  duration: const Duration(seconds: 1),
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                        childCount: filteredProducts.length,
                      ),
                    ),
                  ),
                  
                  // 5. Gorgeous Admin Footer Panel
                  SliverToBoxAdapter(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF1545A5), Color(0xFF0D47A1)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF1545A5).withOpacity(0.2),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          )
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.admin_panel_settings_rounded,
                                  color: Colors.amberAccent,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Text(
                                'Store Management',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Are you the store administrator? Access the Admin Panel to manage real-time active customer orders, update delivery statuses, view coordinates on Google Maps, and add new products with instant homepage synchronization.',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton.icon(
                              onPressed: () => widget.onNavigate('admin'),
                              icon: const Icon(Icons.dashboard_rounded, size: 18),
                              label: const Text(
                                'Launch Admin Console',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.amberAccent.shade400,
                                foregroundColor: const Color(0xFF0D47A1),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                elevation: 4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  // Footer Spacer
                  const SliverToBoxAdapter(
                    child: SizedBox(height: 80),
                  ),
                ],
              ),

              // Responsive Persistent Sidebar Cart (Desktop only)
              if (isDesktop && _isCartOpen)
                Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 30,
                          offset: const Offset(-5, 0),
                        )
                      ],
                    ),
                    child: CartDrawer(
                      cart: cart,
                      onClose: () => setState(() => _isCartOpen = false),
                      onCheckout: () => widget.onNavigate('checkout'),
                    ),
                  ),
                ),

              // Mobile Drawer overlay screen
              if (!isDesktop && _isCartOpen)
                Positioned.fill(
                  child: Stack(
                    children: [
                      // Backdrop tint shadow
                      GestureDetector(
                        onTap: () => setState(() => _isCartOpen = false),
                        child: Container(color: Colors.black45),
                      ),
                      Positioned(
                        right: 0,
                        top: 0,
                        bottom: 0,
                        child: SlideTransition(
                          position: AlwaysStoppedAnimation(
                            _isCartOpen ? Offset.zero : const Offset(1, 0),
                          ),
                          child: CartDrawer(
                            cart: cart,
                            onClose: () => setState(() => _isCartOpen = false),
                            onCheckout: () => widget.onNavigate('checkout'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              
              // Blocker Overlay if offline
              if (!cart.networkService.isOnline)
                _buildOfflineBlocker(context),
            ],
          );
        },
      ),
    );
  }

  // Premium styled New Arrival card widget
  Widget _buildNewArrivalBanner({
    required String name,
    required String price,
    required String desc,
    required Color color,
    required IconData icon,
    required VoidCallback onAdd,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          // Banner icon / graphic details
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.white.withOpacity(0.2),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 16),
          
          // Info text details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.redAccent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'NEW ARRIVAL',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 9),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  desc,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(width: 16),
          
          // Price and order action details
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                price,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Courier',
                ),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: onAdd,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: color,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: const Text('Add', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOfflineBlocker(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Positioned.fill(
      child: Container(
        color: isDark ? Colors.black.withOpacity(0.85) : const Color(0xFF0F172A).withOpacity(0.9),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 500),
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 30,
                  offset: const Offset(0, 15),
                )
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.wifi_off_rounded,
                    color: Colors.redAccent,
                    size: 64,
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  'Connection Lost',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'The customer ordering system is currently offline due to a network interruption. Your cart and browse features are temporarily disabled.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: isDark ? Colors.white70 : Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.redAccent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Retrying connection...',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white54 : Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                const Divider(height: 1),
                const SizedBox(height: 24),
                Text(
                  'Are you a store manager?',
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? Colors.white60 : Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => widget.onNavigate('admin'),
                  icon: const Icon(Icons.admin_panel_settings_rounded, size: 18),
                  label: const Text(
                    'Access Offline POS & Admin Portal',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF1545A5),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HomeHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Cart cart;
  final bool isCartOpen;
  final VoidCallback onCartToggle;
  final double topPadding;
  final Function(String) onNavigate;
  final String? loggedInUser;
  final String userRole;
  final VoidCallback? onLogout;

  HomeHeaderDelegate({
    required this.cart,
    required this.isCartOpen,
    required this.onCartToggle,
    required this.topPadding,
    required this.onNavigate,
    this.loggedInUser,
    required this.userRole,
    this.onLogout,
  });

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final double maxScroll = maxExtent - minExtent;
    final double percent = (shrinkOffset / maxScroll).clamp(0.0, 1.0);
    final double fadeOpacity = (1.0 - percent * 1.5).clamp(0.0, 1.0);

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1545A5), Color(0xFF0D47A1)],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32 * (1.0 - percent)),
          bottomRight: Radius.circular(32 * (1.0 - percent)),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08 * percent),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: topPadding + 16,
        bottom: 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header top bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Playful Brand Title & Arabic logo representation
              Row(
                children: [
                  // White circular mini logo
                  Container(
                    width: 48,
                    height: 48,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Image.asset(
                      'assets/images/logo.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Lee Laban',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 22,
                          letterSpacing: 0.5,
                        ),
                      ),
                      Text(
                        'لي لبن',
                        style: TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              
              // Action Triggers Row (Login/Admin Console & Shopping Cart)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (loggedInUser == null)
                    Tooltip(
                      message: 'Login to Shop',
                      child: ElevatedButton.icon(
                        onPressed: () => onNavigate('login'),
                        icon: const Icon(Icons.login, size: 16),
                        label: const Text(
                          'Go to Login',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            letterSpacing: 0.5,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.amberAccent.shade400,
                          foregroundColor: const Color(0xFF0D47A1),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          elevation: 3,
                        ),
                      ),
                    )
                  else
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Hi, $loggedInUser',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (userRole != 'users') ...[
                          ElevatedButton.icon(
                            onPressed: () => onNavigate('admin'),
                            icon: const Icon(Icons.dashboard, size: 14),
                            label: const Text(
                              'Admin',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.amberAccent.shade400,
                              foregroundColor: const Color(0xFF0D47A1),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 2,
                            ),
                          ),
                          const SizedBox(width: 8),
                        ] else ...[
                          ElevatedButton.icon(
                            onPressed: () => onNavigate('my_orders'),
                            icon: const Icon(Icons.receipt_long, size: 14),
                            label: const Text(
                              'My Orders',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white24,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 0,
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        IconButton(
                          icon: const Icon(Icons.logout, color: Colors.white70, size: 18),
                          onPressed: onLogout,
                          tooltip: 'Logout',
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                  const SizedBox(width: 8),

                  // Cart Trigger
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      ElevatedButton(
                        onPressed: onCartToggle,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF1545A5),
                          shape: const CircleBorder(),
                          padding: const EdgeInsets.all(14),
                          elevation: 4,
                        ),
                        child: const Icon(Icons.shopping_bag_rounded, size: 22),
                      ),
                      if (cart.totalItemsCount > 0)
                        Positioned(
                          right: -4,
                          top: -4,
                          child: CircleAvatar(
                            radius: 11,
                            backgroundColor: Colors.redAccent,
                            child: Text(
                              '${cart.totalItemsCount}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          
          // Fading Hero banner / welcome
          if (fadeOpacity > 0.0)
            Expanded(
              child: Opacity(
                opacity: fadeOpacity,
                child: SingleChildScrollView(
                  physics: const NeverScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 24),
                      const Text(
                        'Fresh & Cold Desserts',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Baked with love, served chillingly fresh to your doorstep.',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  double get maxExtent => 200.0 + topPadding;

  @override
  double get minExtent => 100.0 + topPadding;

  @override
  bool shouldRebuild(covariant HomeHeaderDelegate oldDelegate) {
    return oldDelegate.cart.totalItemsCount != cart.totalItemsCount ||
        oldDelegate.isCartOpen != isCartOpen ||
        oldDelegate.topPadding != topPadding ||
        oldDelegate.loggedInUser != loggedInUser ||
        oldDelegate.userRole != userRole;
  }
}
