import 'package:flutter/material.dart';
import 'models/cart.dart';
import 'pages/home_page.dart';
import 'pages/booking_page.dart';
import 'pages/order_tracker_page.dart';
import 'pages/admin_page.dart';
import 'pages/login_page.dart';
import 'pages/my_orders_page.dart';
import 'pages/delivery_boy_page.dart';
import 'services/notification_service.dart';

void main() {
  runApp(const MyApp());
}

// InheritedNotifier to easily manage and listen to state changes of Cart across the app
class CartProvider extends InheritedNotifier<Cart> {
  const CartProvider({
    Key? key,
    required Cart cart,
    required Widget child,
  }) : super(key: key, notifier: cart, child: child);

  static Cart of(BuildContext context) {
    final provider = context.dependOnInheritedWidgetOfExactType<CartProvider>();
    assert(provider != null, 'No CartProvider found in context');
    return provider!.notifier!;
  }
}

class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final Cart _cart;

  @override
  void initState() {
    super.initState();
    _cart = Cart();
  }

  @override
  Widget build(BuildContext context) {
    return CartProvider(
      cart: _cart,
      child: AnimatedBuilder(
        animation: _cart,
        builder: (context, child) {
          return MaterialApp(
            title: 'Lee Laban Dessert Shop',
            debugShowCheckedModeBanner: false,
            themeMode: _cart.themeMode,
            theme: ThemeData(
              primaryColor: const Color(0xFF1545A5),
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF1545A5),
                primary: const Color(0xFF1545A5),
                secondary: const Color(0xFF2196F3),
                brightness: Brightness.light,
              ),
              useMaterial3: true,
              fontFamily: 'Roboto', // Beautiful clean default sans font
              scaffoldBackgroundColor: const Color(0xFFF4F6FB),
              cardColor: Colors.white,
            ),
            darkTheme: ThemeData(
              primaryColor: const Color(0xFF1545A5),
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF1545A5),
                primary: const Color(0xFF90CAF9),
                secondary: const Color(0xFF64B5F6),
                brightness: Brightness.dark,
              ),
              useMaterial3: true,
              fontFamily: 'Roboto',
              scaffoldBackgroundColor: const Color(0xFF0F172A),
              cardColor: const Color(0xFF1E293B),
              dialogBackgroundColor: const Color(0xFF1E293B),
            ),
            home: const MainLayout(),
          );
        },
      ),
    );
  }
}

class MainLayout extends StatefulWidget {
  const MainLayout({Key? key}) : super(key: key);

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  String _currentPage = 'home'; // 'home', 'checkout', 'tracker', 'admin', 'login'
  String? _loggedInUser;
  String _userRole = 'users';
  String? _redirectPage;
  
  final NotificationService _notificationService = NotificationService();

  @override
  void initState() {
    super.initState();
    _notificationService.onNewNotification = _showNotificationSnackBar;
  }

  @override
  void dispose() {
    _notificationService.stopPolling();
    _notificationService.dispose();
    super.dispose();
  }

  void _showNotificationSnackBar(AppNotification notif) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(notif.message),
        backgroundColor: Colors.blueAccent,
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Dismiss',
          textColor: Colors.white,
          onPressed: () {
            _notificationService.markAsRead(notif.id);
          },
        ),
      ),
    );
  }

  void _navigateToPage(String pageName) {
    setState(() {
      if (pageName == 'checkout' && _loggedInUser == null) {
        _redirectPage = 'checkout';
        _currentPage = 'login';
      } else if (pageName == 'admin' && (_loggedInUser == null || _userRole == 'users')) {
        _redirectPage = 'admin';
        _currentPage = 'login';
      } else {
        _currentPage = pageName;
      }
    });
  }

  void _handleLoginSuccess(String username, String role) {
    setState(() {
      _loggedInUser = username;
      _userRole = role;
      if (_redirectPage != null) {
        if (_redirectPage == 'admin' && role == 'users') {
          _currentPage = 'home';
          _redirectPage = null;
          // Trigger a micro-task or post-frame callback to show snackbar cleanly
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Access Denied: Customer accounts cannot access the admin console.'),
                backgroundColor: Colors.redAccent,
                behavior: SnackBarBehavior.floating,
              ),
            );
          });
        } else {
          _currentPage = _redirectPage!;
          _redirectPage = null;
        }
      } else {
        if (role == 'delivery_boy') {
          _currentPage = 'delivery_boy';
        } else if (role != 'users') {
          _currentPage = 'admin';
        } else {
          _currentPage = 'home';
        }
      }
      
      // Start polling if admin, billing, or delivery_boy
      final cart = CartProvider.of(context);
      if (cart.authToken != null && (role == 'admin' || role == 'billing' || role == 'delivery_boy')) {
        _notificationService.startPolling(cart.authToken!);
      }
    });
  }

  void _handleLogout() {
    setState(() {
      _loggedInUser = null;
      _userRole = 'users';
      _currentPage = 'home';
      _redirectPage = null;
    });
    _notificationService.stopPolling();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Logged out successfully.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = CartProvider.of(context);

    // Dynamic page routing based on state variable
    Widget currentWidget;
    switch (_currentPage) {
      case 'home':
        currentWidget = HomePage(
          cart: cart,
          onNavigate: _navigateToPage,
          loggedInUser: _loggedInUser,
          userRole: _userRole,
          onLogout: _handleLogout,
        );
        break;
      case 'checkout':
        currentWidget = BookingPage(
          cart: cart,
          onNavigate: _navigateToPage,
        );
        break;
      case 'tracker':
        currentWidget = OrderTrackerPage(
          cart: cart,
          onNavigate: _navigateToPage,
        );
        break;
      case 'admin':
        currentWidget = AdminPage(
          cart: cart,
          onNavigate: _navigateToPage,
        );
        break;
      case 'login':
        currentWidget = LoginPage(
          onLoginSuccess: _handleLoginSuccess,
          onCancel: () {
            setState(() {
              _currentPage = 'home';
              _redirectPage = null;
            });
          },
        );
        break;
      case 'my_orders':
        currentWidget = MyOrdersPage(
          cart: cart,
          onNavigate: _navigateToPage,
        );
        break;
      case 'delivery_boy':
        currentWidget = DeliveryBoyPage(
          cart: cart,
          onNavigate: _navigateToPage,
        );
        break;
      default:
        currentWidget = HomePage(
          cart: cart,
          onNavigate: _navigateToPage,
          loggedInUser: _loggedInUser,
          userRole: _userRole,
          onLogout: _handleLogout,
        );
    }

    return SafeArea(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        switchInCurve: Curves.easeInCubic,
        switchOutCurve: Curves.easeOutCubic,
        transitionBuilder: (Widget child, Animation<double> animation) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
        child: KeyedSubtree(
          key: ValueKey<String>(_currentPage),
          child: currentWidget,
        ),
      ),
    );
  }
}
