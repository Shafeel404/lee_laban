import 'dart:math';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'product.dart';
import '../services/network_service.dart';
import '../services/sync_service.dart';

class StockTransaction {
  final String id;
  final String category;
  final int quantity;
  final DateTime timestamp;

  StockTransaction({
    required this.id,
    required this.category,
    required this.quantity,
    required this.timestamp,
  });

  factory StockTransaction.fromJson(Map<String, dynamic> json) {
    return StockTransaction(
      id: json['id'] as String,
      category: json['category'] as String,
      quantity: json['quantity'] as int,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'quantity': quantity,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}

class OrderModel {
  final String id;
  final String userName;
  final String userPhone;
  final String streetAddress;
  final String district;
  final String apartmentNumber;
  final String landmark;
  final double deliveryLatitude;
  final double deliveryLongitude;
  final List<CartItem> items;
  double total;
  final String paymentMethod;
  final bool isASAP;
  final String scheduledTimeSlot;
  final DateTime timestamp;
  String status; // 'placed', 'preparing', 'out_for_delivery', 'delivered', 'Assigned'
  final bool isExpressDelivery;
  String? deliveryBoyUsername;

  OrderModel({
    required this.id,
    required this.userName,
    required this.userPhone,
    required this.streetAddress,
    required this.district,
    required this.apartmentNumber,
    required this.landmark,
    required this.deliveryLatitude,
    required this.deliveryLongitude,
    required this.items,
    required this.total,
    required this.paymentMethod,
    required this.isASAP,
    required this.scheduledTimeSlot,
    required this.timestamp,
    this.status = 'placed',
    this.isExpressDelivery = false,
    this.deliveryBoyUsername,
  });

  // Calculate actual GPS coordinates from Nasr City storefront base (30.0609, 31.3476)
  double get realLatitude => 30.0609 + (deliveryLongitude - 0.8) * 15.0 / 111.0;
  double get realLongitude => 31.3476 + (deliveryLatitude - 0.2) * 15.0 / 96.0;

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] as String,
      userName: json['userName'] as String,
      userPhone: json['userPhone'] as String,
      streetAddress: json['streetAddress'] as String,
      district: json['district'] as String,
      apartmentNumber: json['apartmentNumber'] as String,
      landmark: json['landmark'] as String? ?? '',
      deliveryLatitude: (json['deliveryLatitude'] as num? ?? 0.2).toDouble(),
      deliveryLongitude: (json['deliveryLongitude'] as num? ?? 0.8).toDouble(),
      items: (json['items'] as List<dynamic>)
          .map((i) => CartItem.fromJson(i as Map<String, dynamic>))
          .toList(),
      total: (json['total'] as num).toDouble(),
      paymentMethod: json['paymentMethod'] as String? ?? 'cod',
      isASAP: json['isASAP'] as bool? ?? true,
      scheduledTimeSlot: json['scheduledTimeSlot'] as String? ?? 'ASAP',
      timestamp: DateTime.parse(json['timestamp'] as String),
      status: json['status'] as String? ?? 'placed',
      isExpressDelivery: json['isExpressDelivery'] as bool? ?? false,
      deliveryBoyUsername: json['deliveryBoyUsername'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userName': userName,
      'userPhone': userPhone,
      'streetAddress': streetAddress,
      'district': district,
      'apartmentNumber': apartmentNumber,
      'landmark': landmark,
      'deliveryLatitude': deliveryLatitude,
      'deliveryLongitude': deliveryLongitude,
      'items': items.map((i) => i.toJson()).toList(),
      'total': total,
      'paymentMethod': paymentMethod,
      'isASAP': isASAP,
      'scheduledTimeSlot': scheduledTimeSlot,
      'timestamp': timestamp.toIso8601String(),
      'status': status,
      'isExpressDelivery': isExpressDelivery,
      'deliveryBoyUsername': deliveryBoyUsername,
    };
  }
}

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      product: Product.fromJson(json['product'] as Map<String, dynamic>),
      quantity: json['quantity'] as int? ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product': product.toJson(),
      'quantity': quantity,
    };
  }
}

class Cart extends ChangeNotifier {
  final Map<String, CartItem> _items = {};

  final NetworkService networkService = NetworkService();
  final SyncService syncService = SyncService();
  bool _isSeeding = false;

  // App Configurations & Settings
  ThemeMode themeMode = ThemeMode.system;
  bool isStoreOpen = true;
  double minimumOrderValue = 0.0;
  double deliveryFeeSurcharge = 0.0;
  bool freeDeliveryEnabled = false;
  double freeDeliveryThreshold = 250.0;

  void updateSettings({
    ThemeMode? mode,
    bool? storeOpen,
    double? minOrder,
    double? deliverySurcharge,
    bool? freeDelivery,
    double? freeThreshold,
  }) {
    if (mode != null) themeMode = mode;
    if (storeOpen != null) isStoreOpen = storeOpen;
    if (minOrder != null) minimumOrderValue = minOrder;
    if (deliverySurcharge != null) deliveryFeeSurcharge = deliverySurcharge;
    if (freeDelivery != null) freeDeliveryEnabled = freeDelivery;
    if (freeThreshold != null) freeDeliveryThreshold = freeThreshold;
    notifyListeners();
  }

  // Delivery Booking Info
  String userName = '';
  String userPhone = '';
  String streetAddress = '';
  String district = '';
  String apartmentNumber = '';
  String landmark = '';
  
  // Custom Map LatLng simulation (x, y coords from 0.0 to 1.0 on a layout)
  // Storefront is at x = 0.2, y = 0.8 by default
  double deliveryLatitude = 0.2;
  double deliveryLongitude = 0.8;
  bool isExpressDelivery = false;

  // Delivery Scheduling
  bool isASAP = true;
  DateTime scheduledDate = DateTime.now();
  String scheduledTimeSlot = '7:00 PM - 8:00 PM';

  // Coupon / Promo code
  String appliedPromoCode = '';
  double promoDiscountPercentage = 0.0; // e.g. 0.15 for 15% off

  // Payment Method: 'cod', 'card', 'wallet'
  String paymentMethod = 'cod';
  
  // Physical Card fields (mock)
  String cardNumber = '';
  String cardHolder = '';
  String cardExpiry = '';
  String cardCvv = '';

  // Order status tracker state (for customer live track)
  String currentStatus = 'placed'; // 'placed', 'preparing', 'out_for_delivery', 'delivered'
  double deliveryScooterProgress = 0.0; // 0.0 to 1.0

  // Admin and Product Store management
  List<OrderModel> placedOrders = [];
  List<Product> productsList = [];
  List<StockTransaction> stockTransactions = [];

  // Auth State
  String? authToken;
  String? loggedInUser;
  String userRole = 'users';

  static const String _baseUrl = 'http://localhost:8089';

  Cart() {
    _isSeeding = true;
    productsList = List.from(Product.allProducts);
    _preseedMockOrders();
    _preseedInitialStock();
    _isSeeding = false;
    networkService.addListener(_handleNetworkChange);
    init();
  }

  Future<void> init() async {
    await loadCache();
    await fetchFromBackend();
  }

  Future<void> loadCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      final cachedProductsStr = prefs.getString('cached_products');
      if (cachedProductsStr != null) {
        final List<dynamic> jsonList = jsonDecode(cachedProductsStr);
        productsList = jsonList.map((j) => Product.fromJson(j as Map<String, dynamic>)).toList();
      }

      final cachedOrdersStr = prefs.getString('cached_orders');
      if (cachedOrdersStr != null) {
        final List<dynamic> jsonList = jsonDecode(cachedOrdersStr);
        placedOrders = jsonList.map((j) => OrderModel.fromJson(j as Map<String, dynamic>)).toList();
      }

      final cachedStockStr = prefs.getString('cached_stock_transactions');
      if (cachedStockStr != null) {
        final List<dynamic> jsonList = jsonDecode(cachedStockStr);
        stockTransactions = jsonList.map((j) => StockTransaction.fromJson(j as Map<String, dynamic>)).toList();
      }

      final cachedSettingsStr = prefs.getString('cached_settings');
      if (cachedSettingsStr != null) {
        final Map<String, dynamic> jsonMap = jsonDecode(cachedSettingsStr) as Map<String, dynamic>;
        _applySettingsJson(jsonMap);
      }

      final cachedCartStr = prefs.getString('cached_cart');
      if (cachedCartStr != null) {
        final Map<String, dynamic> jsonMap = jsonDecode(cachedCartStr);
        _items.clear();
        jsonMap.forEach((key, value) {
          _items[key] = CartItem.fromJson(value as Map<String, dynamic>);
        });
      }

      authToken = prefs.getString('auth_token');
      loggedInUser = prefs.getString('auth_user');
      userRole = prefs.getString('auth_user_role') ?? 'users';

      notifyListeners();
    } catch (e) {
      debugPrint('Error loading cache: $e');
    }
  }

  Future<void> saveCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      final productsJson = productsList.map((p) => p.toJson()).toList();
      await prefs.setString('cached_products', jsonEncode(productsJson));

      final ordersJson = placedOrders.map((o) => o.toJson()).toList();
      await prefs.setString('cached_orders', jsonEncode(ordersJson));

      final stockJson = stockTransactions.map((s) => s.toJson()).toList();
      await prefs.setString('cached_stock_transactions', jsonEncode(stockJson));

      final settingsJson = {
        'themeMode': themeMode.name,
        'isStoreOpen': isStoreOpen,
        'minimumOrderValue': minimumOrderValue,
        'deliveryFeeSurcharge': deliveryFeeSurcharge,
        'freeDeliveryEnabled': freeDeliveryEnabled,
        'freeDeliveryThreshold': freeDeliveryThreshold,
      };
      await prefs.setString('cached_settings', jsonEncode(settingsJson));
      
      final cartJson = _items.map((key, item) => MapEntry(key, item.toJson()));
      await prefs.setString('cached_cart', jsonEncode(cartJson));

      if (authToken != null) {
        await prefs.setString('auth_token', authToken!);
        await prefs.setString('auth_user', loggedInUser ?? '');
        await prefs.setString('auth_user_role', userRole);
      } else {
        await prefs.remove('auth_token');
        await prefs.remove('auth_user');
        await prefs.remove('auth_user_role');
      }
    } catch (e) {
      debugPrint('Error saving cache: $e');
    }
  }

  Future<void> fetchFromBackend() async {
    if (!networkService.isOnline) return;
    try {
      final client = http.Client();
      
      final productsResponse = await client.get(Uri.parse('$_baseUrl/products'));
      if (productsResponse.statusCode == 200) {
        final List<dynamic> jsonList = jsonDecode(productsResponse.body) as List<dynamic>;
        productsList = jsonList.map((j) => Product.fromJson(j as Map<String, dynamic>)).toList();
      }

      final reportsResponse = await client.get(Uri.parse('$_baseUrl/reports'));
      if (reportsResponse.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(reportsResponse.body) as Map<String, dynamic>;
        
        final List<dynamic>? ordersJson = body['orders'] as List<dynamic>?;
        if (ordersJson != null) {
          placedOrders = ordersJson.map((j) => OrderModel.fromJson(j as Map<String, dynamic>)).toList();
        }

        final List<dynamic>? stockJson = body['stockTransactions'] as List<dynamic>?;
        if (stockJson != null) {
          stockTransactions = stockJson.map((j) => StockTransaction.fromJson(j as Map<String, dynamic>)).toList();
        }

        final Map<String, dynamic>? settingsJson = body['settings'] as Map<String, dynamic>?;
        if (settingsJson != null) {
          _applySettingsJson(settingsJson);
        }
      }

      await saveCache();
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching from backend: $e');
    }
  }

  Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      );
      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        authToken = data['token'];
        loggedInUser = data['user']['username'];
        userRole = data['user']['role'];
        await saveCache();
        notifyListeners();
        return {'success': true, 'username': loggedInUser, 'role': userRole};
      } else {
        return {'success': false, 'error': data['error'] ?? 'Login failed'};
      }
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  Future<Map<String, dynamic>> signup(String username, String password, String email) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/auth/signup'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
          'email': email,
        }),
      );
      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        authToken = data['token'];
        loggedInUser = data['user']['username'];
        userRole = data['user']['role'];
        await saveCache();
        notifyListeners();
        return {'success': true, 'username': loggedInUser, 'role': userRole};
      } else {
        return {'success': false, 'error': data['error'] ?? 'Signup failed'};
      }
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  void logout() {
    authToken = null;
    loggedInUser = null;
    userRole = 'users';

    // Clear cart items
    _items.clear();
    
    // Clear delivery booking info
    userName = '';
    userPhone = '';
    streetAddress = '';
    district = '';
    apartmentNumber = '';
    landmark = '';
    
    // Clear card fields
    cardNumber = '';
    cardHolder = '';
    cardExpiry = '';
    cardCvv = '';
    
    // Clear promo codes
    appliedPromoCode = '';
    promoDiscountPercentage = 0.0;

    saveCache();
    notifyListeners();
  }

  void _applySettingsJson(Map<String, dynamic> json) {
    final modeStr = json['themeMode'] as String? ?? 'system';
    themeMode = ThemeMode.values.firstWhere(
      (e) => e.name == modeStr,
      orElse: () => ThemeMode.system,
    );
    isStoreOpen = json['isStoreOpen'] as bool? ?? true;
    minimumOrderValue = (json['minimumOrderValue'] as num? ?? 0.0).toDouble();
    deliveryFeeSurcharge = (json['deliveryFeeSurcharge'] as num? ?? 0.0).toDouble();
    freeDeliveryEnabled = json['freeDeliveryEnabled'] as bool? ?? false;
    freeDeliveryThreshold = (json['freeDeliveryThreshold'] as num? ?? 250.0).toDouble();
  }

  void _handleNetworkChange() {
    if (networkService.isOnline) {
      syncService.processQueue(this);
    }
    notifyListeners();
  }

  void _preseedInitialStock() {
    for (var cat in Product.categories) {
      if (cat != 'All') {
        addStock(cat, 50, customTime: DateTime.now().subtract(const Duration(days: 1)));
      }
    }
  }

  void _preseedMockOrders() {
    // Mock items
    final item1 = CartItem(product: productsList.firstWhere((p) => p.id == 'kosh_1'), quantity: 2);
    final item2 = CartItem(product: productsList.firstWhere((p) => p.id == 'qu_1'), quantity: 1);
    final item3 = CartItem(product: productsList.firstWhere((p) => p.id == 'spec_1'), quantity: 1);

    placedOrders.addAll([
      OrderModel(
        id: 'ORD-1003',
        userName: 'Ahmed Mansour',
        userPhone: '+20 102 345 6789',
        streetAddress: 'Street 45, Building 12',
        district: 'Heliopolis',
        apartmentNumber: 'Apt 4',
        landmark: 'Near Heliopolis Club',
        deliveryLatitude: 0.35,
        deliveryLongitude: 0.65,
        items: [item1],
        total: 770.0, // adjusted total for express
        paymentMethod: 'cod',
        isASAP: true,
        scheduledTimeSlot: 'ASAP',
        timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
        status: 'preparing',
        isExpressDelivery: true,
      ),
      OrderModel(
        id: 'ORD-1002',
        userName: 'Mariam Ali',
        userPhone: '+20 114 987 6543',
        streetAddress: 'Street 10, Building 8',
        district: 'Nasr City',
        apartmentNumber: 'Apt 9',
        landmark: 'Behind Genena Mall',
        deliveryLatitude: 0.22,
        deliveryLongitude: 0.78,
        items: [item2, item3],
        total: 580.0,
        paymentMethod: 'card',
        isASAP: false,
        scheduledTimeSlot: '6:00 PM - 7:00 PM',
        timestamp: DateTime.now().subtract(const Duration(hours: 1)),
        status: 'placed',
        isExpressDelivery: false,
      ),
    ]);
  }

  Map<String, CartItem> get items => _items;

  int get totalItemsCount {
    int count = 0;
    _items.forEach((key, value) {
      count += value.quantity;
    });
    return count;
  }

  double get subtotal {
    double total = 0;
    _items.forEach((key, value) {
      total += value.product.price * value.quantity;
    });
    return total;
  }

  double get discountAmount {
    return subtotal * promoDiscountPercentage;
  }

  double get deliveryDistance {
    // Storefront coordinates: x = 0.2, y = 0.8
    // Max radius scaled to 15.0 km
    final double dx = 15.0 * (deliveryLatitude - 0.2);
    final double dy = 15.0 * (deliveryLongitude - 0.8);
    return sqrt(dx * dx + dy * dy);
  }

  double get deliveryFee {
    if (subtotal == 0) return 0.0;
    if (freeDeliveryEnabled && subtotal >= freeDeliveryThreshold) return 0.0;
    final dist = deliveryDistance;
    double baseFee = 0.0;
    if (dist < 6.0) {
      baseFee = 0.0;
    } else if (dist < 8.0) {
      baseFee = totalItemsCount >= 2 ? 0.0 : 40.0;
    } else if (dist <= 12.0) {
      baseFee = totalItemsCount >= 3 ? 0.0 : 40.0;
    } else {
      baseFee = 40.0; // standard fee if above 12km (though checkout is blocked)
    }
    return baseFee + (isExpressDelivery ? 30.0 : 0.0) + deliveryFeeSurcharge;
  }

  double get total {
    if (subtotal == 0) return 0.0;
    return subtotal - discountAmount + deliveryFee;
  }

  void addItem(Product product) {
    if (_items.containsKey(product.id)) {
      _items[product.id]!.quantity += 1;
    } else {
      _items[product.id] = CartItem(product: product);
    }
    notifyListeners();
  }

  void removeItem(String productId) {
    _items.remove(productId);
    notifyListeners();
  }

  void decrementItemQuantity(String productId) {
    if (!_items.containsKey(productId)) return;
    if (_items[productId]!.quantity > 1) {
      _items[productId]!.quantity -= 1;
    } else {
      _items.remove(productId);
    }
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    appliedPromoCode = '';
    promoDiscountPercentage = 0.0;
    isExpressDelivery = false;
    notifyListeners();
  }

  bool applyPromo(String code) {
    String cleanCode = code.trim().toUpperCase();
    if (cleanCode == 'LABAN15') {
      appliedPromoCode = 'LABAN15';
      promoDiscountPercentage = 0.15; // 15% off
      notifyListeners();
      return true;
    } else if (cleanCode == 'FREEUMMU') {
      appliedPromoCode = 'FREEUMMU';
      promoDiscountPercentage = 0.10; // 10% off
      notifyListeners();
      return true;
    }
    return false;
  }

  void removePromo() {
    appliedPromoCode = '';
    promoDiscountPercentage = 0.0;
    notifyListeners();
  }

  void setPaymentMethod(String method) {
    paymentMethod = method;
    notifyListeners();
  }

  void setExpressDelivery(bool isExpress) {
    isExpressDelivery = isExpress;
    notifyListeners();
  }

  void updateBookingDetails({
    required String name,
    required String phone,
    required String street,
    required String dist,
    required String apt,
    required String land,
    required bool asap,
    required DateTime date,
    required String slot,
  }) {
    userName = name;
    userPhone = phone;
    streetAddress = street;
    district = dist;
    apartmentNumber = apt;
    landmark = land;
    isASAP = asap;
    scheduledDate = date;
    scheduledTimeSlot = slot;
    notifyListeners();
  }

  void updateCardDetails({
    required String number,
    required String holder,
    required String expiry,
    required String cvv,
  }) {
    cardNumber = number;
    cardHolder = holder;
    cardExpiry = expiry;
    cardCvv = cvv;
    notifyListeners();
  }

  void updateLocation(double lat, double lng) {
    deliveryLatitude = lat;
    deliveryLongitude = lng;
    if (deliveryDistance > 10.0 && isExpressDelivery) {
      isExpressDelivery = false;
    }
    notifyListeners();
  }

  // Live tracker state updates
  void updateScooterProgress(double progress) {
    deliveryScooterProgress = progress;
    if (progress >= 1.0) {
      currentStatus = 'delivered';
    } else if (progress >= 0.7) {
      currentStatus = 'out_for_delivery';
    } else if (progress >= 0.2) {
      currentStatus = 'preparing';
    } else {
      currentStatus = 'placed';
    }
    notifyListeners();
  }

  void resetOrderTracking() {
    currentStatus = 'placed';
    deliveryScooterProgress = 0.0;
    notifyListeners();
  }

  // Admin APIs
  void addProduct(Product product) {
    productsList.insert(0, product);
    syncService.addToQueue('add_product', product.toJson());
    syncService.processQueue(this);
    saveCache();
    notifyListeners();
  }

  void updateOrderStatus(String orderId, String newStatus) {
    final index = placedOrders.indexWhere((o) => o.id == orderId);
    if (index != -1) {
      placedOrders[index].status = newStatus;
      
      // Synchronize the active customer's order tracker with the Admin Panel in real time
      if (placedOrders[index].id == 'ORD-1004' || orderId == placedOrders.first.id) {
        currentStatus = newStatus;
        if (newStatus == 'placed') {
          deliveryScooterProgress = 0.0;
        } else if (newStatus == 'preparing') {
          deliveryScooterProgress = 0.3;
        } else if (newStatus == 'out_for_delivery') {
          deliveryScooterProgress = 0.7;
        } else if (newStatus == 'delivered') {
          deliveryScooterProgress = 1.0;
        }
      }
      
      syncService.addToQueue('update_order_status', {
        'id': orderId,
        'status': newStatus,
      });
      syncService.processQueue(this);
      saveCache();
      notifyListeners();
    }
  }

  void assignOrder(String orderId, String deliveryBoyUsername) {
    final index = placedOrders.indexWhere((o) => o.id == orderId);
    if (index != -1) {
      placedOrders[index].deliveryBoyUsername = deliveryBoyUsername;
      placedOrders[index].status = 'Assigned';
      
      syncService.addToQueue('assign_order', {
        'orderId': orderId,
        'deliveryBoyUsername': deliveryBoyUsername,
      });
      syncService.processQueue(this);
      saveCache();
      notifyListeners();
    }
  }

  void placeOrder() {
    final newOrder = OrderModel(
      id: 'ORD-${1000 + placedOrders.length + 1}',
      userName: userName,
      userPhone: userPhone,
      streetAddress: streetAddress,
      district: district,
      apartmentNumber: apartmentNumber,
      landmark: landmark,
      deliveryLatitude: deliveryLatitude,
      deliveryLongitude: deliveryLongitude,
      items: _items.values.toList(),
      total: total,
      paymentMethod: paymentMethod,
      isASAP: isASAP,
      scheduledTimeSlot: isASAP ? 'ASAP' : scheduledTimeSlot,
      timestamp: DateTime.now(),
      isExpressDelivery: isExpressDelivery,
    );
    placedOrders.insert(0, newOrder);
    clearCart();

    // Clear sensitive mock PCI-DSS data from memory
    cardNumber = '';
    cardHolder = '';
    cardExpiry = '';
    cardCvv = '';

    syncService.addToQueue('place_order', newOrder.toJson());
    syncService.processQueue(this);
    saveCache();
    notifyListeners();
  }

  void addPOSOrder({
    required String customerName,
    required String customerPhone,
    required List<CartItem> items,
    required double total,
    required String paymentMethod,
  }) {
    final newOrder = OrderModel(
      id: 'ORD-${1000 + placedOrders.length + 1}',
      userName: customerName,
      userPhone: customerPhone,
      streetAddress: 'Walk-in Storefront',
      district: 'Nasr City',
      apartmentNumber: 'N/A',
      landmark: 'POS Order',
      deliveryLatitude: 0.2,
      deliveryLongitude: 0.8,
      items: items,
      total: total,
      paymentMethod: paymentMethod,
      isASAP: true,
      scheduledTimeSlot: 'ASAP',
      timestamp: DateTime.now(),
      status: 'delivered',
      isExpressDelivery: false,
    );
    placedOrders.insert(0, newOrder);

    syncService.addToQueue('place_order', {
      'orderId': newOrder.id,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'items': items.map((i) => {'productId': i.product.id, 'quantity': i.quantity}).toList(),
      'total': total,
      'paymentMethod': paymentMethod,
    });
    if (networkService.isOnline) {
      syncService.processQueue(this);
    }

    notifyListeners();
  }

  // Stock Management APIs
  void addStock(String category, int quantity, {DateTime? customTime}) {
    if (quantity <= 0) return;
    stockTransactions.add(
      StockTransaction(
        id: 'TX-ADD-${DateTime.now().millisecondsSinceEpoch}-${Random().nextInt(1000)}',
        category: category,
        quantity: quantity,
        timestamp: customTime ?? DateTime.now(),
      ),
    );

    if (!_isSeeding) {
      syncService.addToQueue('add_stock', {
        'category': category,
        'quantity': quantity,
        'timestamp': (customTime ?? DateTime.now()).toIso8601String(),
      });
      if (networkService.isOnline) {
        syncService.processQueue(this);
      }
    }

    notifyListeners();
  }

  int getTotalStockAdded(String category) {
    return stockTransactions
        .where((tx) => tx.category == category)
        .fold<int>(0, (sum, tx) => sum + tx.quantity);
  }

  int getCategorySellCountToday(String category) {
    final now = DateTime.now();
    int count = 0;
    for (var order in placedOrders) {
      if (order.timestamp.year == now.year &&
          order.timestamp.month == now.month &&
          order.timestamp.day == now.day) {
        for (var item in order.items) {
          if (item.product.category == category) {
            count += item.quantity;
          }
        }
      }
    }
    return count;
  }

  int getCategorySellCountAllTime(String category) {
    int count = 0;
    for (var order in placedOrders) {
      for (var item in order.items) {
        if (item.product.category == category) {
          count += item.quantity;
        }
      }
    }
    return count;
  }

  int getCategoryBalance(String category) {
    final totalAdded = getTotalStockAdded(category);
    final totalSold = getCategorySellCountAllTime(category);
    return totalAdded - totalSold;
  }

  // Compatibility / Product-level query delegates
  int getProductBalance(String productId) {
    final product = productsList.firstWhere(
      (p) => p.id == productId,
      orElse: () => Product.allProducts.first,
    );
    return getCategoryBalance(product.category);
  }

  int getSellCountToday(String productId) {
    final product = productsList.firstWhere(
      (p) => p.id == productId,
      orElse: () => Product.allProducts.first,
    );
    return getCategorySellCountToday(product.category);
  }

  List<OrderModel> deletedOrders = [];

  void voidOrder(String orderId) {
    final idx = placedOrders.indexWhere((o) => o.id == orderId);
    if (idx != -1) {
      final order = placedOrders.removeAt(idx);
      order.status = 'voided';
      deletedOrders.insert(0, order);

      syncService.addToQueue('void_order', {
        'orderId': orderId,
      });
      if (networkService.isOnline) {
        syncService.processQueue(this);
      }

      notifyListeners();
    }
  }

  void restoreOrder(String orderId) {
    final idx = deletedOrders.indexWhere((o) => o.id == orderId);
    if (idx != -1) {
      final order = deletedOrders.removeAt(idx);
      order.status = 'delivered'; // restore as completed
      placedOrders.insert(0, order);

      syncService.addToQueue('restore_order', {
        'orderId': orderId,
      });
      if (networkService.isOnline) {
        syncService.processQueue(this);
      }

      notifyListeners();
    }
  }

  void deleteOrderItem(String orderId, String productId) {
    final orderIdx = placedOrders.indexWhere((o) => o.id == orderId);
    if (orderIdx != -1) {
      final order = placedOrders[orderIdx];
      order.items.removeWhere((item) => item.product.id == productId);
      _recalculateOrderTotal(order);
      if (order.items.isEmpty) {
        placedOrders.removeAt(orderIdx);
        order.status = 'voided';
        deletedOrders.insert(0, order);
      }

      syncService.addToQueue('delete_item', {
        'orderId': orderId,
        'productId': productId,
      });
      if (networkService.isOnline) {
        syncService.processQueue(this);
      }

      notifyListeners();
    }
  }

  void updateOrderItemQuantity(String orderId, String productId, int newQuantity) {
    final orderIdx = placedOrders.indexWhere((o) => o.id == orderId);
    if (orderIdx != -1) {
      final order = placedOrders[orderIdx];
      final itemIdx = order.items.indexWhere((item) => item.product.id == productId);
      if (itemIdx != -1) {
        if (newQuantity <= 0) {
          order.items.removeAt(itemIdx);
        } else {
          order.items[itemIdx].quantity = newQuantity;
        }
        _recalculateOrderTotal(order);
        if (order.items.isEmpty) {
          placedOrders.removeAt(orderIdx);
          order.status = 'voided';
          deletedOrders.insert(0, order);
        }

        syncService.addToQueue('update_quantity', {
          'orderId': orderId,
          'productId': productId,
          'newQuantity': newQuantity,
        });
        if (networkService.isOnline) {
          syncService.processQueue(this);
        }

        notifyListeners();
      }
    }
  }

  void _recalculateOrderTotal(OrderModel order) {
    if (order.items.isEmpty) {
      order.total = 0.0;
      return;
    }

    double subtotal = 0.0;
    int itemsCount = 0;
    for (var item in order.items) {
      subtotal += item.product.price * item.quantity;
      itemsCount += item.quantity;
    }

    double discountAmount = 0.0;
    if (order.landmark != 'POS Order' && appliedPromoCode.isNotEmpty && promoDiscountPercentage > 0.0) {
      discountAmount = subtotal * promoDiscountPercentage;
    }
    
    double calculatedFee = 0.0;
    if (order.landmark != 'POS Order') {
      if (freeDeliveryEnabled && subtotal >= freeDeliveryThreshold) {
        calculatedFee = 0.0;
      } else {
        final double dx = 15.0 * (order.deliveryLatitude - 0.2);
        final double dy = 15.0 * (order.deliveryLongitude - 0.8);
        final dist = sqrt(dx * dx + dy * dy);
        
        double baseFee = 0.0;
        if (dist < 6.0) {
          baseFee = 0.0;
        } else if (dist < 8.0) {
          baseFee = itemsCount >= 2 ? 0.0 : 40.0;
        } else if (dist <= 12.0) {
          baseFee = itemsCount >= 3 ? 0.0 : 40.0;
        } else {
          baseFee = 40.0;
        }
        calculatedFee = baseFee + (order.isExpressDelivery ? 30.0 : 0.0) + deliveryFeeSurcharge;
      }
    }
    
    order.total = subtotal - discountAmount + calculatedFee;
    if (order.total < 0) order.total = 0;
  }
}
