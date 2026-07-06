import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/cart.dart';
import '../models/product.dart';
import '../widgets/product_card.dart';
import '../services/sync_service.dart';

class AdminPage extends StatefulWidget {
  final Cart cart;
  final Function(String) onNavigate;

  const AdminPage({
    Key? key,
    required this.cart,
    required this.onNavigate,
  }) : super(key: key);

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  // Product Creation Fields state
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();
  final _initialStockController = TextEditingController(text: '0');
  String _selectedCategory = 'New Arrival';
  SauceType _selectedSauceType = SauceType.none;
  String _imageUrlInput = '';

  // Stock Management Fields state
  final _stockSearchController = TextEditingController();
  String _selectedStockCategory = 'All';

  // POS Billing Fields state
  final _billingSearchController = TextEditingController();
  String _selectedBillingCategory = 'All';
  final Map<String, int> _billingItems = {}; // productId -> quantity
  final _customerNameController = TextEditingController(text: 'Walk-in Customer');
  final _customerPhoneController = TextEditingController(text: 'N/A');
  final _discountController = TextEditingController(text: '0');
  String _selectedPaymentMethod = 'Cash'; // 'Cash' or 'Card'
  String _mobileBillingView = 'catalog'; // 'catalog' or 'invoice'

  // Sales Report Fields state
  String _salesDateFilter = 'All'; // 'All', 'Today', 'Yesterday', 'Last7'
  String _salesCategoryFilter = 'All';
  final _salesSearchController = TextEditingController();
  bool _showVoidedSales = false;

  // Preset Visual Dessert Photos Gallery for one-tap mock addition
  final List<Map<String, String>> _presetImages = [
    {
      'name': 'Fudge Cake',
      'url': 'https://images.unsplash.com/photo-1606313564200-e75d5e30476c?w=500&auto=format&fit=crop&q=60'
    },
    {
      'name': 'Waffle Cream',
      'url': 'https://images.unsplash.com/photo-1563729784474-d77dbb933a9e?w=500&auto=format&fit=crop&q=60'
    },
    {
      'name': 'Strawberry Cup',
      'url': 'https://images.unsplash.com/photo-1587314168485-3236d6710814?w=500&auto=format&fit=crop&q=60'
    },
    {
      'name': 'Milky Pudding',
      'url': 'https://images.unsplash.com/photo-1551024506-0bccd828d307?w=500&auto=format&fit=crop&q=60'
    },
    {
      'name': 'Matcha Cream',
      'url': 'https://images.unsplash.com/photo-1547268606-c87d402167d4?w=500&auto=format&fit=crop&q=60'
    },
    {
      'name': 'Macaron Stack',
      'url': 'https://images.unsplash.com/photo-1569864358642-9d1684040f43?w=500&auto=format&fit=crop&q=60'
    },
  ];

  List<String> _deliveryBoyUsernames = [];
  bool _showPastOrders = false;

  @override
  void initState() {
    super.initState();
    _fetchDeliveryBoys();
    _tabController = TabController(length: 6, vsync: this);
    _tabController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _initialStockController.dispose();
    _stockSearchController.dispose();
    _billingSearchController.dispose();
    _customerNameController.dispose();
    _customerPhoneController.dispose();
    _discountController.dispose();
    _salesSearchController.dispose();
    super.dispose();
  }

  Future<void> _fetchDeliveryBoys() async {
    try {
      final token = widget.cart.authToken;
      if (token == null) return;

      final url = Uri.parse('http://localhost:8089/users/delivery_boys');
      final response = await http.get(url, headers: {'Authorization': 'Bearer $token'});
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final list = data['deliveryBoys'] as List;
        if (mounted) {
          setState(() {
            _deliveryBoyUsernames = list.map((e) => e['username'] as String).toList();
          });
        }
      }
    } catch (e) {
      debugPrint('Error fetching delivery boys: $e');
    }
  }

  // Launches customer's physical coordinates in the Google Maps App on Android (or web fallback)
  Future<void> _openInGoogleMaps(double lat, double lng, String name) async {
    // Tapping Open in Google Maps constructs the coordinates URL
    final double realLat = 30.0609 + (lng - 0.8) * 15.0 / 111.0;
    final double realLng = 31.3476 + (lat - 0.2) * 15.0 / 96.0;

    // geo scheme intent for Android Google Maps App
    final androidUri = Uri.parse("geo:$realLat,$realLng?q=$realLat,$realLng($name)");
    // standard universal web search query URL which redirects to Maps App if installed
    final webUri = Uri.parse("https://www.google.com/maps/search/?api=1&query=$realLat,$realLng");

    try {
      if (await canLaunchUrl(androidUri)) {
        await launchUrl(androidUri);
      } else {
        await launchUrl(webUri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      await launchUrl(webUri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width >= 900;

    // The Admin panel content itself (mobile design)
    final Widget adminContent = Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: const Color(0xFF1545A5),
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: Colors.white24,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.security, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Laban Admin Console',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                Text(
                  'Android Controller App',
                  style: TextStyle(fontSize: 11, color: Colors.white70),
                ),
              ],
            ),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
          onPressed: () => widget.onNavigate('home'),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10),
          tabs: const [
            Tab(icon: Icon(Icons.list_alt, size: 16), text: "Orders"),
            Tab(icon: Icon(Icons.inventory, size: 16), text: "Stock"),
            Tab(icon: Icon(Icons.receipt_long, size: 16), text: "POS Billing"),
            Tab(icon: Icon(Icons.bar_chart, size: 16), text: "Sales"),
            Tab(icon: Icon(Icons.add_box, size: 16), text: "Add Product"),
            Tab(icon: Icon(Icons.settings, size: 16), text: "Settings"),
          ],
        ),
      ),
      body: AnimatedBuilder(
        animation: widget.cart,
        builder: (context, child) {
          return TabBarView(
            controller: _tabController,
            children: [
              _buildOrdersTab(),
              _buildStockTab(),
              _buildBillingTab(),
              _buildSalesReportTab(),
              _buildAddProductTab(),
              _buildSettingsTab(),
            ],
          );
        },
      ),
    );

    if (isDesktop) {
      return _buildDesktopLayout();
    }

    return adminContent;
  }

  Widget _buildDesktopLayout() {
    final activeIndex = _tabController.index;
    String activeTitle = 'Active Orders Queue';
    if (activeIndex == 1) {
      activeTitle = 'Stock Management Console';
    } else if (activeIndex == 2) {
      activeTitle = 'POS Billing Console';
    } else if (activeIndex == 3) {
      activeTitle = 'Sales Logs & Analytics';
    } else if (activeIndex == 4) {
      activeTitle = 'Create Menu Product';
    } else if (activeIndex == 5) {
      activeTitle = 'Console Configurations & Settings';
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Row(
        children: [
          // Sidebar Panel
          Container(
            width: 260,
            color: const Color(0xFF0F172A),
            child: Column(
              children: [
                // Header / Brand Branding
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.security, color: Colors.amberAccent, size: 22),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Lee Laban',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 0.5,
                              ),
                            ),
                            Text(
                              'Admin Panel Console',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.white60,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Color(0xFF1E293B)),
                const SizedBox(height: 20),

                // Navigation Items
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Column(
                      children: [
                        _buildSidebarItem(
                          index: 0,
                          icon: Icons.list_alt,
                          title: 'Active Orders',
                          count: widget.cart.placedOrders.length,
                        ),
                        const SizedBox(height: 8),
                        _buildSidebarItem(
                          index: 1,
                          icon: Icons.inventory,
                          title: 'Stock Management',
                        ),
                        const SizedBox(height: 8),
                        _buildSidebarItem(
                          index: 2,
                          icon: Icons.receipt_long,
                          title: 'POS Billing',
                        ),
                        const SizedBox(height: 8),
                        _buildSidebarItem(
                          index: 3,
                          icon: Icons.bar_chart,
                          title: 'Sales & Reports',
                        ),
                        const SizedBox(height: 8),
                        _buildSidebarItem(
                          index: 4,
                          icon: Icons.add_box,
                          title: 'Add Product',
                        ),
                        const SizedBox(height: 8),
                        _buildSidebarItem(
                          index: 5,
                          icon: Icons.settings,
                          title: 'Settings',
                        ),
                      ],
                    ),
                  ),
                ),

                // System Online Indicator & Back to Store button
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      // Back to Store
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => widget.onNavigate('home'),
                          icon: const Icon(Icons.storefront, size: 16),
                          label: const Text('Customer Shop', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white70,
                            side: const BorderSide(color: Color(0xFF334155)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // System status row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.circle, 
                            size: 8, 
                            color: widget.cart.networkService.isOnline ? Colors.greenAccent : Colors.redAccent
                          ),
                          const SizedBox(width: 8),
                          Text(
                            widget.cart.networkService.isOnline ? 'System Online' : 'System Offline (Local POS)',
                            style: const TextStyle(fontSize: 11, color: Colors.white54, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Main content workspace
          Expanded(
            child: AnimatedBuilder(
              animation: widget.cart,
              builder: (context, child) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header Bar
                    Container(
                      height: 70,
                      color: Theme.of(context).cardColor,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Row(
                        children: [
                          Text(
                            activeTitle,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: Theme.of(context).brightness == Brightness.dark ? Colors.white : const Color(0xFF0F172A),
                            ),
                          ),
                          const Spacer(),
                          // Quick Stats Pill
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.inventory_2, size: 14, color: Theme.of(context).brightness == Brightness.dark ? Colors.white70 : const Color(0xFF475569)),
                                const SizedBox(width: 6),
                                Text(
                                  '${widget.cart.productsList.length} Products Available',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context).brightness == Brightness.dark ? Colors.white70 : const Color(0xFF475569),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Divider(height: 1, color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),

                    // Active Tab Workspace Area
                    Expanded(
                      child: Container(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        child: IndexedStack(
                          index: activeIndex,
                          children: [
                            _buildOrdersTab(),
                            _buildStockTab(),
                            _buildBillingTab(),
                            _buildSalesReportTab(),
                            _buildAddProductTab(),
                            _buildSettingsTab(),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarItem({
    required int index,
    required IconData icon,
    required String title,
    int? count,
  }) {
    final isSelected = _tabController.index == index;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          _tabController.animateTo(index);
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF1545A5) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: isSelected ? Colors.white : Colors.white60,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.white70,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
              if (count != null && count > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.white24 : const Color(0xFF1545A5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$count',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // --- TAB 1: Orders Queue List view ---
  Widget _buildOrdersTab() {
    final allOrders = widget.cart.placedOrders;
    final orders = allOrders.where((o) => _showPastOrders ? o.status == 'delivered' : o.status != 'delivered').toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ChoiceChip(
                label: const Text('Active Orders'),
                selected: !_showPastOrders,
                onSelected: (val) {
                  if (val) setState(() => _showPastOrders = false);
                },
              ),
              const SizedBox(width: 16),
              ChoiceChip(
                label: const Text('Past Orders'),
                selected: _showPastOrders,
                onSelected: (val) {
                  if (val) setState(() => _showPastOrders = true);
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: _buildOrdersList(orders),
        ),
      ],
    );
  }

  Widget _buildOrdersList(List<OrderModel> orders) {
    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'No orders received yet!',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 8),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'Submit an order from the customer checkout page to see it appear here in real time.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),
          ],
        ),
      );
    }

    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 900;

    if (isDesktop) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Wrap(
          spacing: 20,
          runSpacing: 20,
          children: orders.map((order) {
            return SizedBox(
              width: width > 1300 ? (width - 260 - 80) / 3 : (width - 260 - 68) / 2,
              child: _buildOrderCard(order),
            );
          }).toList(),
        ),
      );
    }

      return ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        itemCount: orders.length,
        itemBuilder: (context, index) {
          final order = orders[index];
          return _buildOrderCard(order);
        },
      );
    }
  }

  // Renders a premium Card representing one customer order
  Widget _buildOrderCard(OrderModel order) {
    Color statusColor;
    String statusLabel;
    
    switch (order.status) {
      case 'placed':
        statusColor = Colors.redAccent;
        statusLabel = 'Placed';
        break;
      case 'preparing':
        statusColor = Colors.orange;
        statusLabel = 'Preparing';
        break;
      case 'out_for_delivery':
        statusColor = Colors.blue;
        statusLabel = 'On the Road';
        break;
      case 'delivered':
        statusColor = Colors.green;
        statusLabel = 'Delivered';
        break;
      case 'Assigned':
        statusColor = Colors.purple;
        statusLabel = 'Assigned';
        break;
      default:
        statusColor = Colors.grey;
        statusLabel = 'Unknown';
    }

    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order ID & status indicator top row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(
                      order.id,
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: Color(0xFF1545A5)),
                    ),
                    if (order.isExpressDelivery) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Colors.orange, Colors.red],
                          ),
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.orange.withOpacity(0.3),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.bolt, color: Colors.white, size: 10),
                            SizedBox(width: 2),
                            Text(
                              'EXPRESS',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: statusColor, width: 1.5),
                  ),
                  child: Text(
                    statusLabel.toUpperCase(),
                    style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            ),
            const Divider(height: 24, color: Color(0xFFE2E8F0)),

            // Customer Contact details
            Row(
              children: [
                const Icon(Icons.person, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    order.userName,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF1E293B)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.phone, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  order.userPhone,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${order.streetAddress}, ${order.apartmentNumber}, ${order.district}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ),
              ],
            ),
            if (order.landmark.isNotEmpty) ...[
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.only(left: 24),
                child: Text(
                  'Landmark: ${order.landmark}',
                  style: TextStyle(fontSize: 11, color: Colors.orange.shade800, fontStyle: FontStyle.italic),
                ),
              ),
            ],

            const SizedBox(height: 12),

            // Ordered Menu Items summary
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('ORDER ITEMS:', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
                  const SizedBox(height: 6),
                  ...order.items.map((item) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '${item.quantity}x ${item.product.name}',
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                            ),
                            Text(
                              '${(item.product.price * item.quantity).toInt()}/-',
                              style: const TextStyle(fontSize: 12, fontFamily: 'Courier'),
                            ),
                          ],
                        ),
                      )),
                  const Divider(color: Color(0xFFE2E8F0)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Paid:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      Text(
                        '${order.total.toInt()}/-',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1545A5), fontFamily: 'Courier'),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Map and Status Update Operations Row
            Row(
              children: [
                // Open in Google Maps launcher
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _openInGoogleMaps(order.deliveryLatitude, order.deliveryLongitude, order.userName),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      backgroundColor: const Color(0xFFE2E8F0),
                      foregroundColor: const Color(0xFF1E293B),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.map, size: 16),
                        SizedBox(width: 6),
                        Text('Open Maps', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Change status triggers dropdown or cycle button
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1545A5),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: order.status,
                        dropdownColor: const Color(0xFF1545A5),
                        icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                        onChanged: (val) {
                          if (val != null) {
                            if (val == 'Assigned') {
                              // Handled by the assign dropdown
                            } else {
                              widget.cart.updateOrderStatus(order.id, val);
                            }
                          }
                        },
                        items: const [
                          DropdownMenuItem(value: 'placed', child: Text('Placed')),
                          DropdownMenuItem(value: 'preparing', child: Text('Preparing')),
                          DropdownMenuItem(value: 'out_for_delivery', child: Text('Out for Del')),
                          DropdownMenuItem(value: 'Assigned', child: Text('Assigned')),
                          DropdownMenuItem(value: 'delivered', child: Text('Delivered')),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            
            // Assign to delivery boy dropdown
            if (order.status != 'delivered') ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Assign to:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          isExpanded: true,
                          hint: const Text('Select Delivery Boy', style: TextStyle(fontSize: 12)),
                          value: order.deliveryBoyUsername,
                          items: _deliveryBoyUsernames.map((db) {
                            return DropdownMenuItem(value: db, child: Text(db, style: const TextStyle(fontSize: 12)));
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              widget.cart.assignOrder(order.id, val);
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  // --- TAB 3: Add Product suite ---
  Widget _buildAddProductTab() {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 900;

    final formCard = Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Create Menu Product',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
              ),
              const SizedBox(height: 16),

              // Product Name field
              TextFormField(
                controller: _nameController,
                style: const TextStyle(fontSize: 13),
                decoration: _buildInputDecoration('Product Name', Icons.fastfood),
                validator: (value) => value == null || value.trim().isEmpty ? 'Please enter name' : null,
                onChanged: (val) => setState(() {}),
              ),
              const SizedBox(height: 12),

              // Price field
              TextFormField(
                controller: _priceController,
                style: const TextStyle(fontSize: 13),
                keyboardType: TextInputType.number,
                decoration: _buildInputDecoration('Price (₹)', Icons.attach_money),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return 'Please enter price';
                  if (double.tryParse(value) == null) return 'Enter a valid number';
                  return null;
                },
                onChanged: (val) => setState(() {}),
              ),
              const SizedBox(height: 12),

              // Description
              TextFormField(
                controller: _descController,
                style: const TextStyle(fontSize: 13),
                maxLines: 2,
                decoration: _buildInputDecoration('Description', Icons.description),
                validator: (value) => value == null || value.trim().isEmpty ? 'Please enter description' : null,
                onChanged: (val) => setState(() {}),
              ),
              const SizedBox(height: 12),

              // Category dropdown select
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  style: const TextStyle(color: Color(0xFF1E293B), fontSize: 13),
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    labelStyle: TextStyle(fontSize: 12, color: Colors.grey),
                    border: InputBorder.none,
                  ),
                  items: Product.categories
                      .where((cat) => cat != 'All')
                      .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _selectedCategory = val;
                      });
                    }
                  },
                ),
              ),
              const SizedBox(height: 12),

              // Sauce Type select (for Vector fallback art design)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButtonFormField<SauceType>(
                  value: _selectedSauceType,
                  style: const TextStyle(color: Color(0xFF1E293B), fontSize: 13),
                  decoration: const InputDecoration(
                    labelText: 'Sauce/Style (Vector Base)',
                    labelStyle: TextStyle(fontSize: 12, color: Colors.grey),
                    border: InputBorder.none,
                  ),
                  items: SauceType.values
                      .map((sauce) => DropdownMenuItem(
                            value: sauce,
                            child: Text(sauce.name.toUpperCase()),
                          ))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _selectedSauceType = val;
                      });
                    }
                  },
                ),
              ),
              const SizedBox(height: 12),

              // Initial Stock Quantity field
              TextFormField(
                controller: _initialStockController,
                style: const TextStyle(fontSize: 13),
                keyboardType: TextInputType.number,
                decoration: _buildInputDecoration('Initial Stock Quantity (Optional)', Icons.inventory),
                validator: (value) {
                  if (value != null && value.trim().isNotEmpty) {
                    if (int.tryParse(value.trim()) == null || int.parse(value.trim()) < 0) {
                      return 'Enter a valid non-negative integer';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Custom URL input
              TextFormField(
                style: const TextStyle(fontSize: 12),
                decoration: _buildInputDecoration('Or paste custom Image URL', Icons.link),
                onChanged: (val) {
                  setState(() {
                    _imageUrlInput = val.trim();
                  });
                },
              ),

              const SizedBox(height: 14),

              // One-tap visual preset selector
              const Text(
                'Choose Preset Dessert Photo:',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 60,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _presetImages.length,
                  itemBuilder: (context, index) {
                    final preset = _presetImages[index];
                    final isSelected = _imageUrlInput == preset['url'];
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _imageUrlInput = preset['url']!;
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected ? const Color(0xFF1545A5) : Colors.transparent,
                            width: 2.5,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            preset['url']!,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 20),

              // Submission trigger
              ElevatedButton(
                onPressed: _submitProduct,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1545A5),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Add Product to Dessert Menu', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              ),
            ],
          ),
        ),
      ),
    );

    final previewSection = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.remove_red_eye_outlined, color: Colors.grey, size: 18),
              SizedBox(width: 6),
              Text(
                'LIVE SHOP PREVIEW',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.2),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        
        // Live preview card container scaled beautifully
        Container(
          height: 280,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: ProductCard(
            product: Product(
              id: 'preview',
              name: _nameController.text.trim().isEmpty ? 'Premium Dessert' : _nameController.text.trim(),
              category: _selectedCategory,
              price: double.tryParse(_priceController.text) ?? 350.0,
              description: _descController.text.trim().isEmpty
                  ? 'Your premium cold layered dessert recipe goes here...'
                  : _descController.text.trim(),
              sauceType: _selectedSauceType,
              imageUrl: _imageUrlInput,
            ),
            onAddToCart: () {}, // No-op for preview
          ),
        ),
      ],
    );

    if (isDesktop) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 6, child: formCard),
            const SizedBox(width: 24),
            Expanded(flex: 5, child: previewSection),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          formCard,
          const SizedBox(height: 24),
          previewSection,
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  InputDecoration _buildInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(fontSize: 12, color: Colors.grey),
      prefixIcon: Icon(icon, size: 16, color: Colors.grey),
      filled: true,
      fillColor: const Color(0xFFF1F5F9),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  // Submits the product to menu list state
  void _submitProduct() {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final desc = _descController.text.trim();
    final price = double.parse(_priceController.text.trim());
    final initialStock = int.tryParse(_initialStockController.text.trim()) ?? 0;

    final newProduct = Product(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      category: _selectedCategory,
      price: price,
      description: desc,
      sauceType: _selectedSauceType,
      imageUrl: _imageUrlInput.isNotEmpty ? _imageUrlInput : null,
    );

    widget.cart.addProduct(newProduct);
    if (initialStock > 0) {
      widget.cart.addStock(newProduct.category, initialStock);
    }

    // Show success dialog
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 8),
            Text('Success!', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text('$name has been added and is now LIVE on the shop homepage menu!'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              // Reset controller fields
              _nameController.clear();
              _descController.clear();
              _priceController.clear();
              _initialStockController.text = '0';
              setState(() {
                _imageUrlInput = '';
                _selectedSauceType = SauceType.none;
              });
              // Switch to orders tab to look professional
              _tabController.animateTo(0);
            },
            child: const Text('Great!', style: TextStyle(color: Color(0xFF1545A5), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // --- TAB 2: Stock Management Tab ---
  Widget _buildStockTab() {
    final query = _stockSearchController.text.toLowerCase().trim();
    final filteredCategories = Product.categories
        .where((cat) => cat != 'All')
        .where((cat) {
          final matchesQuery = cat.toLowerCase().contains(query);
          final matchesCategory = _selectedStockCategory == 'All' || cat == _selectedStockCategory;
          return matchesQuery && matchesCategory;
        })
        .toList();

    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 900;

    return Column(
      children: [
        // Search Input
        Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          color: Colors.white,
          child: TextField(
            controller: _stockSearchController,
            style: const TextStyle(fontSize: 13),
            onChanged: (val) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search category...',
              hintStyle: const TextStyle(fontSize: 12, color: Colors.grey),
              prefixIcon: const Icon(Icons.search, size: 16, color: Colors.grey),
              suffixIcon: _stockSearchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 16, color: Colors.grey),
                      onPressed: () {
                        _stockSearchController.clear();
                        setState(() {});
                      },
                    )
                  : null,
              filled: true,
              fillColor: const Color(0xFFF1F5F9),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),

        // Horizontal Category Chips
        Container(
          height: 48,
          color: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: Product.categories.length,
            itemBuilder: (context, index) {
              final cat = Product.categories[index];
              final isSelected = _selectedStockCategory == cat;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Text(
                    cat,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.white : const Color(0xFF1E293B),
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: const Color(0xFF1545A5),
                  backgroundColor: const Color(0xFFF1F5F9),
                  onSelected: (val) {
                    setState(() {
                      _selectedStockCategory = cat;
                    });
                  },
                  showCheckmark: false,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              );
            },
          ),
        ),

        const Divider(height: 1, color: Color(0xFFE2E8F0)),

        // Categories List
        Expanded(
          child: filteredCategories.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inventory_2_outlined, size: 48, color: Colors.grey.shade400),
                      const SizedBox(height: 12),
                      Text(
                        'No categories found',
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                )
              : isDesktop
                  ? SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Wrap(
                        spacing: 20,
                        runSpacing: 20,
                        children: filteredCategories.map((category) {
                          final balance = widget.cart.getCategoryBalance(category);
                          final todaySales = widget.cart.getCategorySellCountToday(category);
                          final totalAdded = widget.cart.getTotalStockAdded(category);
                          return SizedBox(
                            width: width > 1300 ? (width - 260 - 80) / 3 : (width - 260 - 68) / 2,
                            child: _buildStockCard(category, balance, todaySales, totalAdded),
                          );
                        }).toList(),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: filteredCategories.length,
                      itemBuilder: (context, index) {
                        final category = filteredCategories[index];
                        final balance = widget.cart.getCategoryBalance(category);
                        final todaySales = widget.cart.getCategorySellCountToday(category);
                        final totalAdded = widget.cart.getTotalStockAdded(category);

                        return _buildStockCard(category, balance, todaySales, totalAdded);
                      },
                    ),
        ),
      ],
    );
  }

  Widget _buildStockCard(String category, int balance, int todaySales, int totalAdded) {
    Color balanceColor;
    if (balance > 10) {
      balanceColor = const Color(0xFF2E7D32); // Green
    } else if (balance >= 0) {
      balanceColor = const Color(0xFFEF6C00); // Orange
    } else {
      balanceColor = const Color(0xFFC62828); // Red
    }

    final firstProduct = widget.cart.productsList.firstWhere(
      (p) => p.category == category && p.imageUrl != null,
      orElse: () => widget.cart.productsList.firstWhere(
        (p) => p.category == category,
        orElse: () => Product.allProducts.first,
      ),
    );

    return Card(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Category details
            Row(
              children: [
                // Icon or tiny image
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: firstProduct.imageUrl != null && firstProduct.imageUrl!.isNotEmpty
                        ? Image.network(
                            firstProduct.imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (c, e, s) => const Icon(Icons.fastfood, color: Colors.grey, size: 20),
                          )
                        : const Icon(Icons.fastfood, color: Colors.grey, size: 20),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1E293B)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'BASE CATEGORY STOCK',
                        style: TextStyle(fontSize: 8, color: Colors.grey, fontWeight: FontWeight.w800, letterSpacing: 0.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 20, color: Color(0xFFE2E8F0)),

            // Stats row (three columns)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStockStatCol(
                  label: 'Balance',
                  value: '$balance',
                  valueColor: balanceColor,
                  isBoldValue: true,
                ),
                _buildStockStatCol(
                  label: 'Sold Today',
                  value: '$todaySales',
                  valueColor: const Color(0xFF1E293B),
                ),
                _buildStockStatCol(
                  label: 'Total Added',
                  value: '$totalAdded',
                  valueColor: const Color(0xFF1E293B),
                ),
              ],
            ),
            const Divider(height: 20, color: Color(0xFFE2E8F0)),

            // Actions row (Add stock & History buttons)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showStockHistoryDialog(category),
                    icon: const Icon(Icons.history, size: 14),
                    label: const Text('History', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      foregroundColor: const Color(0xFF475569),
                      side: const BorderSide(color: Color(0xFFCBD5E1)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _showAddStockDialog(category),
                    icon: const Icon(Icons.add, size: 14),
                    label: const Text('Add Stock', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      backgroundColor: const Color(0xFF1545A5),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStockStatCol({
    required String label,
    required String value,
    required Color valueColor,
    bool isBoldValue = false,
  }) {
    return Column(
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 0.8),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: isBoldValue ? FontWeight.w900 : FontWeight.bold,
            color: valueColor,
            fontFamily: 'Courier',
          ),
        ),
      ],
    );
  }

  void _showAddStockDialog(String category) {
    final TextEditingController qtyController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Row(
                children: [
                  const Icon(Icons.add_box_rounded, color: Color(0xFF1545A5)),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Add Category Stock',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '$category Base Dessert',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: qtyController,
                      keyboardType: TextInputType.number,
                      autofocus: true,
                      style: const TextStyle(fontSize: 14),
                      decoration: InputDecoration(
                        labelText: 'Quantity to Add',
                        labelStyle: const TextStyle(fontSize: 12),
                        filled: true,
                        fillColor: const Color(0xFFF1F5F9),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) return 'Enter quantity';
                        final parsed = int.tryParse(val.trim());
                        if (parsed == null || parsed <= 0) return 'Enter a positive integer';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Quick Add Option:',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [10, 25, 50, 100].map((amount) {
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2.0),
                            child: OutlinedButton(
                              onPressed: () {
                                qtyController.text = '$amount';
                                if (formKey.currentState!.validate()) {
                                  widget.cart.addStock(category, amount);
                                  Navigator.of(ctx).pop();
                                  ScaffoldMessenger.of(this.context).showSnackBar(
                                    SnackBar(
                                      content: Text('Added +$amount stock to $category category!'),
                                      backgroundColor: Colors.green.shade700,
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    ),
                                  );
                                }
                              },
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                side: const BorderSide(color: Color(0xFF1545A5)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              child: Text(
                                '+$amount',
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF1545A5)),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Cancel', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      final amount = int.parse(qtyController.text.trim());
                      widget.cart.addStock(category, amount);
                      Navigator.of(ctx).pop();
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        SnackBar(
                          content: Text('Added +$amount stock to $category category!'),
                          backgroundColor: Colors.green.shade700,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1545A5),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Add', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showStockHistoryDialog(String category) {
    final transactions = widget.cart.stockTransactions
        .where((tx) => tx.category == category)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              const Icon(Icons.history, color: Color(0xFF1545A5)),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Category Stock History',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            height: 300,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$category Category',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: transactions.isEmpty
                      ? const Center(
                          child: Text(
                            'No stock additions logged yet.',
                            style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic, fontSize: 12),
                          ),
                        )
                      : ListView.separated(
                          itemCount: transactions.length,
                          separatorBuilder: (c, i) => const Divider(height: 1, color: Color(0xFFF1F5F9)),
                          itemBuilder: (c, i) {
                            final tx = transactions[i];
                            final timeStr = _formatTimestamp(tx.timestamp);
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: Colors.green.shade50,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(Icons.add, size: 12, color: Colors.green),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '+${tx.quantity} Units',
                                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 13),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    timeStr,
                                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600, fontFamily: 'Courier'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Close', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1545A5))),
            ),
          ],
        );
      },
    );
  }

  // --- TAB 2.5: POS Billing System UI and Logics ---
  Widget _buildBillingTab() {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 900;

    if (isDesktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Left side: Catalog
          Expanded(
            flex: 7,
            child: _buildBillingCatalogSection(),
          ),
          const VerticalDivider(width: 1, color: Color(0xFFE2E8F0)),
          // Right side: Active Invoice
          Expanded(
            flex: 5,
            child: Container(
              color: Colors.white,
              child: _buildBillingInvoiceSection(),
            ),
          ),
        ],
      );
    } else {
      // Mobile layout: switch views
      return Column(
        children: [
          // View selector tabs
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Center(
                      child: Text(
                        'Product Catalog',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                    selected: _mobileBillingView == 'catalog',
                    onSelected: (val) {
                      if (val) {
                        setState(() {
                          _mobileBillingView = 'catalog';
                        });
                      }
                    },
                    selectedColor: const Color(0xFF1545A5),
                    labelStyle: TextStyle(
                      color: _mobileBillingView == 'catalog' ? Colors.white : const Color(0xFF475569),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ChoiceChip(
                    label: Center(
                      child: Text(
                        'Invoice (${_billingItems.values.fold<int>(0, (sum, q) => sum + q)})',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                    selected: _mobileBillingView == 'invoice',
                    onSelected: (val) {
                      if (val) {
                        setState(() {
                          _mobileBillingView = 'invoice';
                        });
                      }
                    },
                    selectedColor: const Color(0xFF1545A5),
                    labelStyle: TextStyle(
                      color: _mobileBillingView == 'invoice' ? Colors.white : const Color(0xFF475569),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          Expanded(
            child: _mobileBillingView == 'catalog'
                ? _buildBillingCatalogSection()
                : Container(
                    color: Colors.white,
                    child: _buildBillingInvoiceSection(),
                  ),
          ),
        ],
      );
    }
  }

  Widget _buildBillingCatalogSection() {
    final query = _billingSearchController.text.toLowerCase().trim();
    final filtered = widget.cart.productsList.where((p) {
      final matchesQuery = p.name.toLowerCase().contains(query) ||
          p.category.toLowerCase().contains(query);
      final matchesCategory = _selectedBillingCategory == 'All' || p.category == _selectedBillingCategory;
      return matchesQuery && matchesCategory;
    }).toList();

    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 900;

    return Column(
      children: [
        // Search Input
        Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          color: Colors.white,
          child: TextField(
            controller: _billingSearchController,
            style: const TextStyle(fontSize: 13),
            onChanged: (val) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search dessert catalog...',
              hintStyle: const TextStyle(fontSize: 12, color: Colors.grey),
              prefixIcon: const Icon(Icons.search, size: 16, color: Colors.grey),
              suffixIcon: _billingSearchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 16, color: Colors.grey),
                      onPressed: () {
                        _billingSearchController.clear();
                        setState(() {});
                      },
                    )
                  : null,
              filled: true,
              fillColor: const Color(0xFFF1F5F9),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),

        // Category Chips
        Container(
          height: 48,
          color: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: Product.categories.length,
            itemBuilder: (context, index) {
              final cat = Product.categories[index];
              final isSelected = _selectedBillingCategory == cat;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Text(
                    cat,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.white : const Color(0xFF1E293B),
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: const Color(0xFF1545A5),
                  backgroundColor: const Color(0xFFF1F5F9),
                  onSelected: (val) {
                    setState(() {
                      _selectedBillingCategory = cat;
                    });
                  },
                  showCheckmark: false,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              );
            },
          ),
        ),

        const Divider(height: 1, color: Color(0xFFE2E8F0)),

        // Catalog Grid or List
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search_off_outlined, size: 48, color: Colors.grey.shade400),
                      const SizedBox(height: 12),
                      Text(
                        'No matching desserts found.',
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                )
              : isDesktop
                  ? GridView.builder(
                      padding: const EdgeInsets.all(20),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: width > 1300 ? 3 : 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 1.45,
                      ),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        return _buildCatalogGridCard(filtered[index]);
                      },
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        return _buildCatalogListCard(filtered[index]);
                      },
                    ),
        ),
      ],
    );
  }

  Widget _buildCatalogGridCard(Product product) {
    final balance = widget.cart.getProductBalance(product.id);
    final qty = _billingItems[product.id] ?? 0;
    final isOutOfStock = balance <= 0;

    return Card(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Image + Details Row
            Expanded(
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                          ? Image.network(
                              product.imageUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (c, e, s) => const Icon(Icons.fastfood, color: Colors.grey, size: 24),
                            )
                          : const Icon(Icons.fastfood, color: Colors.grey, size: 24),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          product.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF1E293B)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${product.price.toInt()} ₹',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1545A5), fontSize: 13, fontFamily: 'Courier'),
                        ),
                        const SizedBox(height: 4),
                        // Stock Indicator Badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: isOutOfStock ? Colors.red.shade50 : Colors.green.shade50,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Stock: $balance${isOutOfStock ? " (OOS)" : ""}',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: isOutOfStock ? Colors.red.shade700 : Colors.green.shade700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Actions row (Quantity adjustments / Add to Bill)
            qty == 0
                ? ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _billingItems[product.id] = 1;
                      });
                    },
                    icon: const Icon(Icons.add, size: 14),
                    label: const Text('Add to Bill', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1545A5),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      OutlinedButton(
                        onPressed: () {
                          setState(() {
                            if (qty > 1) {
                              _billingItems[product.id] = qty - 1;
                            } else {
                              _billingItems.remove(product.id);
                            }
                          });
                        },
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(36, 36),
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          side: const BorderSide(color: Color(0xFF1545A5)),
                        ),
                        child: const Icon(Icons.remove, size: 16, color: Color(0xFF1545A5)),
                      ),
                      Text(
                        '$qty',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1E293B)),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _billingItems[product.id] = qty + 1;
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(36, 36),
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          backgroundColor: const Color(0xFF1545A5),
                          foregroundColor: Colors.white,
                        ),
                        child: const Icon(Icons.add, size: 16, color: Colors.white),
                      ),
                    ],
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildCatalogListCard(Product product) {
    final balance = widget.cart.getProductBalance(product.id);
    final qty = _billingItems[product.id] ?? 0;
    final isOutOfStock = balance <= 0;

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                    ? Image.network(
                        product.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (c, e, s) => const Icon(Icons.fastfood, color: Colors.grey, size: 20),
                      )
                    : const Icon(Icons.fastfood, color: Colors.grey, size: 20),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF1E293B)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text(
                        '${product.price.toInt()} ₹',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1545A5), fontSize: 12, fontFamily: 'Courier'),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '• Stock: $balance',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isOutOfStock ? Colors.red.shade700 : Colors.green.shade700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            qty == 0
                ? ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _billingItems[product.id] = 1;
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1545A5),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text('Add', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline, size: 20, color: Color(0xFF1545A5)),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () {
                          setState(() {
                            if (qty > 1) {
                              _billingItems[product.id] = qty - 1;
                            } else {
                              _billingItems.remove(product.id);
                            }
                          });
                        },
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text('$qty', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline, size: 20, color: Color(0xFF1545A5)),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () {
                          setState(() {
                            _billingItems[product.id] = qty + 1;
                          });
                        },
                      ),
                    ],
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildBillingInvoiceSection() {
    double billingSubtotal = 0;
    _billingItems.forEach((productId, qty) {
      final prod = widget.cart.productsList.firstWhere((p) => p.id == productId, orElse: () => Product.allProducts.first);
      billingSubtotal += prod.price * qty;
    });

    final discountPercent = double.tryParse(_discountController.text.trim()) ?? 0.0;
    final discountAmt = billingSubtotal * (discountPercent / 100);
    final billingTotal = billingSubtotal - discountAmt;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Active Bill Receipt',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
              if (_billingItems.isNotEmpty)
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      _billingItems.clear();
                    });
                  },
                  icon: const Icon(Icons.delete_outline, size: 14, color: Colors.redAccent),
                  label: const Text('Clear All', style: TextStyle(color: Colors.redAccent, fontSize: 11, fontWeight: FontWeight.bold)),
                ),
            ],
          ),
          const Divider(height: 12),

          // Scrollable Selected Items List
          Expanded(
            child: _billingItems.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.receipt_long_outlined, size: 40, color: Colors.grey.shade400),
                        const SizedBox(height: 8),
                        const Text(
                          'No items added to invoice.',
                          style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  )
                : ListView(
                    shrinkWrap: true,
                    children: _billingItems.entries.map((entry) {
                      final productId = entry.key;
                      final quantity = entry.value;
                      final product = widget.cart.productsList.firstWhere((p) => p.id == productId);
                      final lineTotal = product.price * quantity;

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.name,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF1E293B)),
                                  ),
                                  Text(
                                    '${product.price.toInt()} ₹ each',
                                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove, size: 14, color: Colors.grey),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  onPressed: () {
                                    setState(() {
                                      if (quantity > 1) {
                                        _billingItems[productId] = quantity - 1;
                                      } else {
                                        _billingItems.remove(productId);
                                      }
                                    });
                                  },
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 6),
                                  child: Text('$quantity', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add, size: 14, color: Colors.grey),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  onPressed: () {
                                    setState(() {
                                      _billingItems[productId] = quantity + 1;
                                    });
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              width: 55,
                              child: Text(
                                '${lineTotal.toInt()} ₹',
                                textAlign: TextAlign.end,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, fontFamily: 'Courier'),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, size: 14, color: Colors.redAccent),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              onPressed: () {
                                setState(() {
                                  _billingItems.remove(productId);
                                });
                              },
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ),

          const Divider(height: 12),

          // Scrollable Form details at bottom
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Customer details block
                const Text(
                  'CUSTOMER INFORMATION',
                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 0.8),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _customerNameController,
                        style: const TextStyle(fontSize: 11),
                        decoration: _buildInputDecoration('Name', Icons.person),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        controller: _customerPhoneController,
                        style: const TextStyle(fontSize: 11),
                        decoration: _buildInputDecoration('Phone', Icons.phone),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Discount Input details
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'APPLY DISCOUNT (%)',
                      style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 0.8),
                    ),
                    // Quick chips row
                    Row(
                      children: [0, 5, 10, 15, 20].map((pct) {
                        return Padding(
                          padding: const EdgeInsets.only(left: 4.0),
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                _discountController.text = '$pct';
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                              decoration: BoxDecoration(
                                color: discountPercent == pct ? const Color(0xFF1545A5) : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                '$pct%',
                                style: TextStyle(
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold,
                                  color: discountPercent == pct ? Colors.white : const Color(0xFF475569),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _discountController,
                  style: const TextStyle(fontSize: 11),
                  keyboardType: TextInputType.number,
                  decoration: _buildInputDecoration('Manual Discount %', Icons.percent),
                  onChanged: (val) {
                    setState(() {});
                  },
                ),
                const SizedBox(height: 8),

                // Payment Method visual buttons
                const Text(
                  'PAYMENT METHOD',
                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 0.8),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => setState(() => _selectedPaymentMethod = 'Cash'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: _selectedPaymentMethod == 'Cash' ? const Color(0xFF1545A5) : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.payments,
                                size: 16,
                                color: _selectedPaymentMethod == 'Cash' ? Colors.white : const Color(0xFF475569),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Cash',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: _selectedPaymentMethod == 'Cash' ? Colors.white : const Color(0xFF475569),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: InkWell(
                        onTap: () => setState(() => _selectedPaymentMethod = 'Card'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: _selectedPaymentMethod == 'Card' ? const Color(0xFF1545A5) : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.credit_card,
                                size: 16,
                                color: _selectedPaymentMethod == 'Card' ? Colors.white : const Color(0xFF475569),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Card',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: _selectedPaymentMethod == 'Card' ? Colors.white : const Color(0xFF475569),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Calculation Summary Blocks
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Subtotal:', style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
                          Text('${billingSubtotal.toInt()} ₹', style: const TextStyle(fontSize: 10, fontFamily: 'Courier', fontWeight: FontWeight.bold)),
                        ],
                      ),
                      if (discountAmt > 0) ...[
                        const SizedBox(height: 3),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Discount (${discountPercent.toInt()}%):', style: const TextStyle(fontSize: 10, color: Colors.redAccent, fontWeight: FontWeight.bold)),
                            Text('-${discountAmt.toInt()} ₹', style: const TextStyle(fontSize: 10, fontFamily: 'Courier', color: Colors.redAccent, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ],
                      const Divider(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('TOTAL:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
                          Text(
                            '${billingTotal.toInt()} ₹',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF1545A5),
                              fontFamily: 'Courier',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Checkout Submission Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _billingItems.isEmpty ? null : _processPOSCheckout,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      disabledBackgroundColor: Colors.grey.shade300,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.receipt_long, size: 14),
                        const SizedBox(width: 6),
                        Text(
                          'Checkout (${billingTotal.toInt()} ₹)',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _processPOSCheckout() {
    final customerName = _customerNameController.text.trim().isEmpty ? 'Walk-in Customer' : _customerNameController.text.trim();
    final customerPhone = _customerPhoneController.text.trim().isEmpty ? 'N/A' : _customerPhoneController.text.trim();
    final discountPercent = double.tryParse(_discountController.text.trim()) ?? 0.0;
    final paymentMethod = _selectedPaymentMethod;

    if (discountPercent < 0 || discountPercent > 100) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Discount must be between 0% and 100%'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final List<CartItem> items = [];
    double subtotal = 0;
    _billingItems.forEach((productId, qty) {
      final product = widget.cart.productsList.firstWhere((p) => p.id == productId);
      items.add(CartItem(product: product, quantity: qty));
      subtotal += product.price * qty;
    });

    final discountAmount = subtotal * (discountPercent / 100);
    final total = subtotal - discountAmount;

    widget.cart.addPOSOrder(
      customerName: customerName,
      customerPhone: customerPhone,
      items: items,
      total: total,
      paymentMethod: paymentMethod,
    );

    final newOrder = widget.cart.placedOrders.first;

    _showReceiptDialog(newOrder, subtotal, discountAmount);

    setState(() {
      _billingItems.clear();
      _customerNameController.text = 'Walk-in Customer';
      _customerPhoneController.text = 'N/A';
      _discountController.text = '0';
      _selectedPaymentMethod = 'Cash';
      _mobileBillingView = 'catalog';
    });
  }

  void _showReceiptDialog(OrderModel order, double subtotal, double discountAmount) {
    final sb = StringBuffer();
    sb.writeln("==========================================");
    sb.writeln("                LEE LABAN                 ");
    sb.writeln("         Desserts & Sweet Treats          ");
    sb.writeln("           Connaught Place, New Delhi, IN           ");
    sb.writeln("==========================================");
    sb.writeln("Date: ${_formatTimestamp(order.timestamp)}");
    sb.writeln("Invoice: ${order.id}");
    sb.writeln("Payment: ${order.paymentMethod.toUpperCase()}");
    sb.writeln("Cashier: Admin (POS Console)");
    sb.writeln("------------------------------------------");
    sb.writeln("Customer: ${order.userName}");
    sb.writeln("Phone:    ${order.userPhone}");
    sb.writeln("------------------------------------------");
    sb.writeln("ITEMS:");
    for (var item in order.items) {
      final nameLine = "${item.quantity}x ${item.product.name}";
      final priceStr = "${(item.product.price * item.quantity).toInt()} ₹";
      
      final spaces = 42 - nameLine.length - priceStr.length;
      if (spaces > 0) {
        sb.writeln("$nameLine${' ' * spaces}$priceStr");
      } else {
        sb.writeln(nameLine);
        sb.writeln("${' ' * (42 - priceStr.length)}$priceStr");
      }
      sb.writeln("   @ ${item.product.price.toInt()} ₹ each");
    }
    sb.writeln("------------------------------------------");
    
    final subtotalLine = "Subtotal:";
    final subtotalVal = "${subtotal.toInt()} ₹";
    final subSpaces = 42 - subtotalLine.length - subtotalVal.length;
    sb.writeln("$subtotalLine${' ' * subSpaces}$subtotalVal");
    
    if (discountAmount > 0) {
      final discountPercent = ((discountAmount / subtotal) * 100).round();
      final discountLine = "Discount ($discountPercent%):";
      final discountVal = "-${discountAmount.toInt()} ₹";
      final discSpaces = 42 - discountLine.length - discountVal.length;
      sb.writeln("$discountLine${' ' * discSpaces}$discountVal");
    }
    
    sb.writeln("------------------------------------------");
    final totalLine = "TOTAL:";
    final totalVal = "${order.total.toInt()} ₹";
    final totSpaces = 42 - totalLine.length - totalVal.length;
    sb.writeln("$totalLine${' ' * totSpaces}$totalVal");
    sb.writeln("==========================================");
    sb.writeln("        THANK YOU FOR YOUR PATRONAGE      ");
    sb.writeln("        Visit again! leelaban.com         ");
    sb.writeln("==========================================");

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          contentPadding: const EdgeInsets.all(16),
          title: const Row(
            children: [
              Icon(Icons.print, color: Colors.green),
              SizedBox(width: 8),
              Text('Invoice Printed', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          content: SingleChildScrollView(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFDFBF7),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Text(
                sb.toString(),
                style: const TextStyle(
                  fontFamily: 'Courier',
                  fontSize: 11,
                  height: 1.3,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ),
          ),
          actions: [
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(this.context).showSnackBar(
                  const SnackBar(
                    content: Text('Simulated sending to thermal printer...'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              icon: const Icon(Icons.print_outlined, size: 16),
              label: const Text('Print Receipt', style: TextStyle(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1545A5),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Close', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  String _formatTimestamp(DateTime dt) {
    final hour = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    final minute = dt.minute < 10 ? '0${dt.minute}' : '${dt.minute}';
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${dt.day} ${months[dt.month - 1]}, $hour:$minute $ampm';
  }

  Widget _buildSettingsTab() {
    final cart = widget.cart;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section 1: Appearance Settings (Theme Switcher)
          _buildSettingsSectionHeader(
            icon: Icons.palette_outlined,
            title: 'Appearance & Theme',
            subtitle: 'Choose how the Lee Laban Console looks on your device',
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildThemeCard(
                  title: 'Light Mode',
                  subtitle: 'Clean & classic look',
                  mode: ThemeMode.light,
                  icon: Icons.light_mode_rounded,
                  activeColor: const Color(0xFF1545A5),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildThemeCard(
                  title: 'Dark Mode',
                  subtitle: 'Sleek & eye-friendly',
                  mode: ThemeMode.dark,
                  icon: Icons.dark_mode_rounded,
                  activeColor: const Color(0xFF90CAF9),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildThemeCard(
                  title: 'System Default',
                  subtitle: 'Syncs with your device',
                  mode: ThemeMode.system,
                  icon: Icons.brightness_auto_rounded,
                  activeColor: Colors.amberAccent.shade400,
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Section 2: Store Status & Operations
          _buildSettingsSectionHeader(
            icon: Icons.store_mall_directory_outlined,
            title: 'Shop Operations',
            subtitle: 'Configure real-time shop availability and requirements',
          ),
          const SizedBox(height: 16),
          Card(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            elevation: 1,
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text(
                      'Store Operational Status',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    subtitle: Text(
                      cart.isStoreOpen 
                          ? 'Open - Customers can place orders normally.' 
                          : 'Closed - Ordering is disabled, home screen displays closed notice.',
                      style: TextStyle(color: isDark ? Colors.white60 : Colors.black54, fontSize: 13),
                    ),
                    value: cart.isStoreOpen,
                    activeColor: Colors.greenAccent.shade700,
                    activeTrackColor: Colors.greenAccent.shade100.withOpacity(0.3),
                    onChanged: (val) {
                      cart.updateSettings(storeOpen: val);
                    },
                  ),
                  const Divider(height: 24, color: Colors.black12),
                  // Minimum Order Value
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Minimum Order Value (₹)',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Customers must exceed this amount to place orders.',
                              style: TextStyle(color: isDark ? Colors.white60 : Colors.black54, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      SizedBox(
                        width: 150,
                        child: TextField(
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            prefixText: '₹ ',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                          controller: TextEditingController(
                            text: cart.minimumOrderValue == 0.0 ? '0' : cart.minimumOrderValue.toStringAsFixed(0),
                          )..selection = TextSelection.fromPosition(
                              TextPosition(offset: (cart.minimumOrderValue == 0.0 ? '0' : cart.minimumOrderValue.toStringAsFixed(0)).length)
                            ),
                          onSubmitted: (val) {
                            final parsed = double.tryParse(val) ?? 0.0;
                            cart.updateSettings(minOrder: parsed);
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),

          // Section 3: Pricing & Delivery Surcharges
          _buildSettingsSectionHeader(
            icon: Icons.local_shipping_outlined,
            title: 'Pricing & Delivery Surcharges',
            subtitle: 'Manage custom pricing overrides and delivery fee parameters',
          ),
          const SizedBox(height: 16),
          Card(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            elevation: 1,
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text(
                      'Enable Free Delivery Threshold',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    subtitle: Text(
                      cart.freeDeliveryEnabled
                          ? 'Active - Delivery is free when order exceeds threshold.'
                          : 'Disabled - Standard distance-based fees apply.',
                      style: TextStyle(color: isDark ? Colors.white60 : Colors.black54, fontSize: 13),
                    ),
                    value: cart.freeDeliveryEnabled,
                    activeColor: const Color(0xFF1545A5),
                    onChanged: (val) {
                      cart.updateSettings(freeDelivery: val);
                    },
                  ),
                  if (cart.freeDeliveryEnabled) ...[
                    const Divider(height: 24, color: Colors.black12),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Free Delivery Threshold (₹)',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'The subtotal amount required for free shipping.',
                                style: TextStyle(color: isDark ? Colors.white60 : Colors.black54, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        SizedBox(
                          width: 150,
                          child: TextField(
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              prefixText: '₹ ',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                            controller: TextEditingController(
                              text: cart.freeDeliveryThreshold.toStringAsFixed(0),
                            )..selection = TextSelection.fromPosition(
                                TextPosition(offset: cart.freeDeliveryThreshold.toStringAsFixed(0).length)
                              ),
                            onSubmitted: (val) {
                              final parsed = double.tryParse(val) ?? 0.0;
                              cart.updateSettings(freeThreshold: parsed);
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                  const Divider(height: 24, color: Colors.black12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Delivery Fee Surcharge (₹)',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Additional extra charge added to all standard deliveries.',
                              style: TextStyle(color: isDark ? Colors.white60 : Colors.black54, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      SizedBox(
                        width: 150,
                        child: TextField(
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            prefixText: '₹ ',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                          controller: TextEditingController(
                            text: cart.deliveryFeeSurcharge == 0.0 ? '0' : cart.deliveryFeeSurcharge.toStringAsFixed(0),
                          )..selection = TextSelection.fromPosition(
                              TextPosition(offset: (cart.deliveryFeeSurcharge == 0.0 ? '0' : cart.deliveryFeeSurcharge.toStringAsFixed(0)).length)
                            ),
                          onSubmitted: (val) {
                            final parsed = double.tryParse(val) ?? 0.0;
                            cart.updateSettings(deliverySurcharge: parsed);
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),

          // Section 4: Network Simulation & Cloud MongoDB Sync Queue
          _buildSettingsSectionHeader(
            icon: Icons.sync_alt_rounded,
            title: 'Network Simulation & Cloud MongoDB Sync Queue',
            subtitle: 'Toggle simulated offline connectivity and monitor local transactions syncing to Cloud MongoDB',
          ),
          const SizedBox(height: 16),
          Card(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            elevation: 1,
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SwitchListTile(
                    title: const Text(
                      'Simulated Wifi Connection',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    subtitle: Text(
                      cart.networkService.isOnline
                          ? 'Online - POS checkout, stock additions, voids, and deletes upload instantly to Cloud MongoDB.'
                          : 'Offline - Writes queue locally in memory. Customer storefront ordering is blocked.',
                      style: TextStyle(color: isDark ? Colors.white60 : Colors.black54, fontSize: 13),
                    ),
                    value: cart.networkService.isOnline,
                    activeColor: Colors.greenAccent.shade700,
                    activeTrackColor: Colors.greenAccent.shade100.withOpacity(0.3),
                    onChanged: (val) {
                      cart.networkService.setOnline(val);
                    },
                  ),
                  const Divider(height: 24, color: Colors.black12),

                  // Live Sync Status
                  Row(
                    children: [
                      Icon(
                        cart.networkService.isOnline ? Icons.cloud_done : Icons.cloud_off,
                        color: cart.networkService.isOnline ? Colors.green : Colors.red,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        cart.networkService.isOnline
                            ? 'Cloud Status: Online & Synced'
                            : 'Cloud Status: Offline (Local-First Enabled)',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      const Spacer(),
                      if (cart.syncService.isSyncing) ...[
                        const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1545A5)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Syncing...',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blue),
                        ),
                      ] else if (cart.syncService.queue.isNotEmpty) ...[
                        Text(
                          '${cart.syncService.queue.length} Pending Actions',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.orange),
                        ),
                      ] else ...[
                        const Text(
                          'All Actions Synced',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.green),
                        ),
                      ]
                    ],
                  ),

                  const SizedBox(height: 20),
                  const Text(
                    'Transaction Write Queue Log',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 8),

                  Container(
                    height: 220,
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.black12),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: cart.syncService.queue.isEmpty
                        ? const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.cloud_done_outlined, size: 40, color: Colors.grey),
                                SizedBox(height: 8),
                                Text(
                                  'Queue is empty. Everything synced!',
                                  style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(12),
                            itemCount: cart.syncService.queue.length,
                            separatorBuilder: (context, index) => const Divider(height: 12),
                            itemBuilder: (context, index) {
                              final item = cart.syncService.queue[index];

                              IconData actionIcon;
                              Color iconColor;
                              switch (item.action) {
                                case 'place_order':
                                  actionIcon = Icons.add_shopping_cart;
                                  iconColor = Colors.green;
                                  break;
                                case 'add_stock':
                                  actionIcon = Icons.inventory;
                                  iconColor = Colors.blue;
                                  break;
                                case 'void_order':
                                  actionIcon = Icons.block;
                                  iconColor = Colors.redAccent;
                                  break;
                                case 'restore_order':
                                  actionIcon = Icons.restore;
                                  iconColor = Colors.orange;
                                  break;
                                case 'delete_item':
                                  actionIcon = Icons.delete_outline;
                                  iconColor = Colors.redAccent;
                                  break;
                                case 'update_quantity':
                                  actionIcon = Icons.edit_note;
                                  iconColor = Colors.teal;
                                  break;
                                default:
                                  actionIcon = Icons.sync;
                                  iconColor = Colors.grey;
                              }

                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CircleAvatar(
                                    radius: 16,
                                    backgroundColor: iconColor.withOpacity(0.12),
                                    child: Icon(actionIcon, size: 16, color: iconColor),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'Action: ${item.action.toUpperCase().replaceAll("_", " ")}',
                                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                            ),
                                            Text(
                                              item.status,
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w900,
                                                color: item.status == 'Syncing'
                                                    ? Colors.blue
                                                    : (item.status == 'Synced' ? Colors.green : Colors.orange),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'ID: ${item.id}',
                                          style: const TextStyle(fontSize: 10, color: Colors.grey, fontFamily: 'Courier'),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Data Payload: ${item.data}',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: isDark ? Colors.white70 : Colors.black87,
                                            fontFamily: 'Courier',
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSectionHeader({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF1545A5).withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: const Color(0xFF1545A5), size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 16, 
                  fontWeight: FontWeight.bold, 
                  color: isDark ? Colors.white : const Color(0xFF1E293B),
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12, 
                  color: isDark ? Colors.white60 : Colors.black54,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildThemeCard({
    required String title,
    required String subtitle,
    required ThemeMode mode,
    required IconData icon,
    required Color activeColor,
  }) {
    final isSelected = widget.cart.themeMode == mode;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      color: isSelected 
          ? activeColor.withOpacity(0.15) 
          : (isDark ? const Color(0xFF1E293B) : Colors.white),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isSelected ? activeColor : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
          width: isSelected ? 2 : 1,
        ),
      ),
      elevation: isSelected ? 2 : 1,
      child: InkWell(
        onTap: () {
          widget.cart.updateSettings(mode: mode);
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Icon(
                icon, 
                color: isSelected ? activeColor : (isDark ? Colors.white60 : Colors.black54), 
                size: 32,
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold, 
                  fontSize: 14,
                  color: isDark ? Colors.white : const Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11, 
                  color: isDark ? Colors.white60 : Colors.black54,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSalesReportTab() {
    final cart = widget.cart;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 900;

    final sourceOrders = _showVoidedSales ? cart.deletedOrders : cart.placedOrders;

    final filteredOrders = sourceOrders.where((order) {
      if (_salesDateFilter != 'All') {
        final now = DateTime.now();
        final orderDate = order.timestamp;
        if (_salesDateFilter == 'Today') {
          if (orderDate.year != now.year || orderDate.month != now.month || orderDate.day != now.day) {
            return false;
          }
        } else if (_salesDateFilter == 'Yesterday') {
          final yesterday = now.subtract(const Duration(days: 1));
          if (orderDate.year != yesterday.year || orderDate.month != yesterday.month || orderDate.day != yesterday.day) {
            return false;
          }
        } else if (_salesDateFilter == 'Last7') {
          final last7 = now.subtract(const Duration(days: 7));
          if (orderDate.isBefore(last7)) return false;
        }
      }

      if (_salesCategoryFilter != 'All' || _salesSearchController.text.isNotEmpty) {
        bool orderHasMatch = false;
        for (var item in order.items) {
          final matchesCategory = _salesCategoryFilter == 'All' || item.product.category == _salesCategoryFilter;
          final matchesQuery = _salesSearchController.text.isEmpty || 
              item.product.name.toLowerCase().contains(_salesSearchController.text.toLowerCase());
          if (matchesCategory && matchesQuery) {
            orderHasMatch = true;
            break;
          }
        }
        if (!orderHasMatch) return false;
      }

      return true;
    }).toList();

    double grossRevenue = 0.0;
    int totalItemsSold = 0;
    for (var order in filteredOrders) {
      grossRevenue += order.total;
      for (var item in order.items) {
        totalItemsSold += item.quantity;
      }
    }

    double totalVoidedValue = 0.0;
    for (var order in cart.deletedOrders) {
      totalVoidedValue += order.total;
    }

    final Map<String, int> catUnits = {};
    final Map<String, double> catRevenue = {};
    for (var order in filteredOrders) {
      for (var item in order.items) {
        final cat = item.product.category;
        catUnits[cat] = (catUnits[cat] ?? 0) + item.quantity;
        catRevenue[cat] = (catRevenue[cat] ?? 0.0) + (item.product.price * item.quantity);
      }
    }

    final Map<String, Map<String, dynamic>> itemStats = {};
    for (var order in filteredOrders) {
      for (var item in order.items) {
        final prodId = item.product.id;
        if (!itemStats.containsKey(prodId)) {
          itemStats[prodId] = {
            'name': item.product.name,
            'category': item.product.category,
            'units': 0,
            'revenue': 0.0,
          };
        }
        itemStats[prodId]!['units'] = (itemStats[prodId]!['units'] as int) + item.quantity;
        itemStats[prodId]!['revenue'] = (itemStats[prodId]!['revenue'] as double) + (item.product.price * item.quantity);
      }
    }
    final topItems = itemStats.values.toList()..sort((a, b) => (b['units'] as int).compareTo(a['units'] as int));

    final Widget metricsRow = LayoutBuilder(
      builder: (context, constraints) {
        final double cols = constraints.maxWidth < 600 ? 2 : 4;
        return GridView.count(
          crossAxisCount: cols.toInt(),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: cols == 2 ? 1.8 : 2.2,
          children: [
            _buildSalesMetricCard(
              'Gross Sales',
              '₹ ${grossRevenue.toStringAsFixed(0)}',
              Icons.monetization_on,
              Colors.green,
            ),
            _buildSalesMetricCard(
              'Tickets Count',
              '${filteredOrders.length}',
              Icons.receipt_long,
              const Color(0xFF1545A5),
            ),
            _buildSalesMetricCard(
              'Desserts Sold',
              '$totalItemsSold Units',
              Icons.cookie,
              Colors.orange,
            ),
            _buildSalesMetricCard(
              'Voided Value',
              '₹ ${totalVoidedValue.toStringAsFixed(0)}',
              Icons.delete_sweep,
              Colors.redAccent,
            ),
          ],
        );
      }
    );

    final Widget filtersRow = Card(
      color: isDark ? const Color(0xFF1E293B) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _salesSearchController,
                    decoration: InputDecoration(
                      hintText: 'Search dessert name...',
                      prefixIcon: const Icon(Icons.search, size: 20),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    onChanged: (val) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 12),
                ChoiceChip(
                  label: Text(_showVoidedSales ? 'Voided logs active' : 'Active Sales'),
                  selected: _showVoidedSales,
                  onSelected: (val) {
                    setState(() {
                      _showVoidedSales = val;
                    });
                  },
                  selectedColor: Colors.redAccent.withOpacity(0.2),
                  labelStyle: TextStyle(
                    color: _showVoidedSales 
                        ? Colors.redAccent 
                        : (isDark ? Colors.white60 : Colors.black54),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: 'Sales Date Filter',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    value: _salesDateFilter,
                    dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                    items: const [
                      DropdownMenuItem(value: 'All', child: Text('All Time')),
                      DropdownMenuItem(value: 'Today', child: Text('Today')),
                      DropdownMenuItem(value: 'Yesterday', child: Text('Yesterday')),
                      DropdownMenuItem(value: 'Last7', child: Text('Last 7 Days')),
                    ],
                    onChanged: (val) {
                      setState(() {
                        _salesDateFilter = val!;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: 'Category Filter',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    value: _salesCategoryFilter,
                    dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                    items: [
                      const DropdownMenuItem(value: 'All', child: Text('All Categories')),
                      ...Product.categories.where((cat) => cat != 'All').map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
                    ],
                    onChanged: (val) {
                      setState(() {
                        _salesCategoryFilter = val!;
                      });
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    final Widget leftTicketsList = Card(
      color: isDark ? const Color(0xFF1E293B) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _showVoidedSales ? 'Voided Tickets Log' : 'Active Sales Log',
                  style: TextStyle(
                    fontSize: 16, 
                    fontWeight: FontWeight.bold, 
                    color: _showVoidedSales ? Colors.redAccent : (isDark ? Colors.white : const Color(0xFF0F172A)),
                  ),
                ),
                Text(
                  '${filteredOrders.length} matching',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            const Divider(height: 24),
            filteredOrders.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 40.0),
                      child: Text('No orders found matching selected filters.'),
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filteredOrders.length,
                    itemBuilder: (context, index) {
                      final order = filteredOrders[index];
                      return ExpansionTile(
                        title: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  order.id,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                                Text(
                                  _formatTimestamp(order.timestamp),
                                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                                ),
                              ],
                            ),
                            Text(
                              '₹ ${order.total.toStringAsFixed(0)}/-',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: _showVoidedSales ? Colors.grey : const Color(0xFF1545A5),
                              ),
                            ),
                          ],
                        ),
                        subtitle: Text(
                          '${order.userName} • ${order.paymentMethod.toUpperCase()} • ${order.landmark == "POS Order" ? "POS Walk-in" : "Delivery"}',
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        expandedAlignment: Alignment.topLeft,
                        childrenPadding: const EdgeInsets.all(12),
                        children: [
                          ...order.items.map((item) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6.0),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 12,
                                    backgroundColor: isDark ? const Color(0xFF334155) : Colors.grey.shade100,
                                    child: Text(
                                      '${item.quantity}',
                                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: isDark ? Colors.white70 : Colors.black87),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.product.name,
                                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                                        ),
                                        Text(
                                          '₹ ${item.product.price} each',
                                          style: const TextStyle(fontSize: 11, color: Colors.grey),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (!_showVoidedSales) ...[
                                    IconButton(
                                      icon: const Icon(Icons.remove_circle_outline, size: 20, color: Colors.grey),
                                      onPressed: () => cart.updateOrderItemQuantity(order.id, item.product.id, item.quantity - 1),
                                    ),
                                    Text(
                                      '${item.quantity}',
                                      style: const TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.add_circle_outline, size: 20, color: Colors.grey),
                                      onPressed: () => cart.updateOrderItemQuantity(order.id, item.product.id, item.quantity + 1),
                                    ),
                                    const SizedBox(width: 8),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline, size: 20, color: Colors.redAccent),
                                      onPressed: () => cart.deleteOrderItem(order.id, item.product.id),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          }).toList(),
                          const Divider(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Grand Total: ₹ ${order.total.toStringAsFixed(2)}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                              _showVoidedSales
                                  ? ElevatedButton.icon(
                                      onPressed: () => cart.restoreOrder(order.id),
                                      icon: const Icon(Icons.restore, size: 14),
                                      label: const Text('Restore Ticket', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green.shade700,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                      ),
                                    )
                                  : OutlinedButton.icon(
                                      onPressed: () => cart.voidOrder(order.id),
                                      icon: const Icon(Icons.block, size: 14),
                                      label: const Text('Void Ticket', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: Colors.redAccent,
                                        side: const BorderSide(color: Colors.redAccent),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                      ),
                                    ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
          ],
        ),
      ),
    );

    final Widget rightBreakdowns = Column(
      children: [
        Card(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Category-wise Breakdown',
                  style: TextStyle(
                    fontSize: 16, 
                    fontWeight: FontWeight.bold, 
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
                const Divider(height: 24),
                catUnits.isEmpty
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 30.0),
                          child: Text('No categories recorded in logs.'),
                        ),
                      )
                    : Column(
                        children: catUnits.keys.map((cat) {
                          final units = catUnits[cat] ?? 0;
                          final revenue = catRevenue[cat] ?? 0.0;
                          final percent = grossRevenue == 0 ? 0.0 : revenue / grossRevenue;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      cat,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                    Text(
                                      '$units units • ₹ ${revenue.toStringAsFixed(0)}',
                                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: percent,
                                    minHeight: 8,
                                    backgroundColor: isDark ? const Color(0xFF334155) : Colors.grey.shade100,
                                    color: const Color(0xFF1545A5),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Card(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Item-wise Performance Rankings',
                  style: TextStyle(
                    fontSize: 16, 
                    fontWeight: FontWeight.bold, 
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
                const Divider(height: 24),
                topItems.isEmpty
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 30.0),
                          child: Text('No item logs recorded.'),
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: topItems.length > 5 ? 5 : topItems.length,
                        itemBuilder: (context, index) {
                          final item = topItems[index];
                          final units = item['units'] as int;
                          final rev = item['revenue'] as double;
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(
                              backgroundColor: Colors.amberAccent.withOpacity(0.2),
                              child: Text(
                                '#${index + 1}',
                                style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.orange, fontSize: 12),
                              ),
                            ),
                            title: Text(
                              item['name'] as String,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                            subtitle: Text(
                              item['category'] as String,
                              style: const TextStyle(fontSize: 11),
                            ),
                            trailing: Text(
                              '$units sold\n₹ ${rev.toStringAsFixed(0)}',
                              textAlign: TextAlign.end,
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, height: 1.3),
                            ),
                          );
                        },
                      ),
              ],
            ),
          ),
        ),
      ],
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          metricsRow,
          const SizedBox(height: 24),
          filtersRow,
          const SizedBox(height: 24),
          
          isDesktop
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: leftTicketsList),
                    const SizedBox(width: 24),
                    Expanded(flex: 5, child: rightBreakdowns),
                  ],
                )
              : Column(
                  children: [
                    leftTicketsList,
                    const SizedBox(height: 24),
                    rightBreakdowns,
                  ],
                ),
        ],
      ),
    );
  }

  Widget _buildSalesMetricCard(String title, String value, IconData icon, Color color) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      color: isDark ? const Color(0xFF1E293B) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
