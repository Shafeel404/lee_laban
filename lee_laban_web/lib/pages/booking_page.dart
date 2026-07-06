import 'dart:math';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../models/cart.dart';

class BookingPage extends StatefulWidget {
  final Cart cart;
  final Function(String) onNavigate;

  const BookingPage({
    Key? key,
    required this.cart,
    required this.onNavigate,
  }) : super(key: key);

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  bool _isMapLocationPinned = false;
  bool _isSatelliteMode = false;
  bool _isLocating = false;

  // Text Controllers
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _streetController = TextEditingController();
  final _districtController = TextEditingController();
  final _aptController = TextEditingController();
  final _landmarkController = TextEditingController();

  // Card Controllers
  final _cardNumberController = TextEditingController();
  final _cardHolderController = TextEditingController();
  final _cardExpiryController = TextEditingController();
  final _cardCvvController = TextEditingController();

  // Card Flipping Animation
  late AnimationController _cardFlipController;
  late Animation<double> _cardFlipAnimation;
  bool _isCardBack = false;

  // Selected schedule time index
  final List<String> _timeSlots = [
    '12:00 PM - 1:00 PM',
    '3:00 PM - 4:00 PM',
    '6:00 PM - 7:00 PM',
    '8:00 PM - 9:00 PM',
    '10:00 PM - 11:00 PM',
  ];

  @override
  void initState() {
    super.initState();
    final cart = widget.cart;
    _isMapLocationPinned = (cart.deliveryLatitude != 0.2 || cart.deliveryLongitude != 0.8);
    _nameController.text = cart.userName;
    _phoneController.text = cart.userPhone;
    _streetController.text = cart.streetAddress;
    _districtController.text = cart.district;
    _aptController.text = cart.apartmentNumber;
    _landmarkController.text = cart.landmark;

    _cardNumberController.text = cart.cardNumber;
    _cardHolderController.text = cart.cardHolder;
    _cardExpiryController.text = cart.cardExpiry;
    _cardCvvController.text = cart.cardCvv;

    // Set up card flip controller
    _cardFlipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _cardFlipAnimation = Tween<double>(begin: 0, end: pi).animate(
      CurvedAnimation(parent: _cardFlipController, curve: Curves.easeInOut),
    );

    // Watch CVV focus to flip card
    _cardNumberController.addListener(_updateCardState);
    _cardHolderController.addListener(_updateCardState);
    _cardExpiryController.addListener(_updateCardState);
    _cardCvvController.addListener(_updateCardState);
  }

  void _updateCardState() {
    widget.cart.updateCardDetails(
      number: _cardNumberController.text,
      holder: _cardHolderController.text,
      expiry: _cardExpiryController.text,
      cvv: _cardCvvController.text,
    );
  }

  void _flipCard(bool showBack) {
    if (showBack == _isCardBack) return;
    setState(() {
      _isCardBack = showBack;
      if (_isCardBack) {
        _cardFlipController.forward();
      } else {
        _cardFlipController.reverse();
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _streetController.dispose();
    _districtController.dispose();
    _aptController.dispose();
    _landmarkController.dispose();
    _cardNumberController.dispose();
    _cardHolderController.dispose();
    _cardExpiryController.dispose();
    _cardCvvController.dispose();
    _cardFlipController.dispose();
    super.dispose();
  }

  void _submitBooking() {
    if (widget.cart.isExpressDelivery && widget.cart.deliveryDistance > 10.0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Express delivery is only available up to 10 km!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    
    // Save info to model
    final double dist = widget.cart.deliveryDistance;
    final String streetMock = "Street ${(widget.cart.deliveryLatitude * 150).toInt() + 10}, Building ${(widget.cart.deliveryLongitude * 50).toInt() + 1}";
    final String districtMock = dist < 6.0 ? "Connaught Place" : (dist < 10.0 ? "Karol Bagh" : "South Ex");

    widget.cart.updateBookingDetails(
      name: _nameController.text,
      phone: _phoneController.text,
      street: streetMock,
      dist: districtMock,
      apt: "Apt ${(widget.cart.deliveryLatitude * 12).toInt() + 1}",
      land: "Google Map Pinned (Coordinates: ${widget.cart.deliveryLatitude.toStringAsFixed(4)}, ${widget.cart.deliveryLongitude.toStringAsFixed(4)})",
      asap: widget.cart.isASAP,
      date: widget.cart.scheduledDate,
      slot: widget.cart.scheduledTimeSlot,
    );

    // Reset live order tracker scooter
    widget.cart.resetOrderTracking();

    // Visual order placed pop-up
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          elevation: 16,
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Color(0xFFE8F5E9),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    color: Color(0xFF4CAF50),
                    size: 72,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Booking Confirmed!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1545A5),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Your hot Koshari & chilling Qusthuta are being carefully layered. The rider is gearing up!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF78909C),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () {
                    widget.cart.placeOrder();
                    Navigator.of(context).pop();
                    widget.onNavigate('tracker');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1545A5),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('Track Order Live', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _getUserLocation() async {
    setState(() {
      _isLocating = true;
    });

    try {
      // MOCK LOCATION FOR TESTING
      await Future.delayed(const Duration(milliseconds: 500));
      
      if (mounted) {
        setState(() {
          _isLocating = false;
          _isMapLocationPinned = true;
          widget.cart.updateLocation(0.35, 0.65);
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Mock location enabled for testing!'),
              backgroundColor: Colors.green.shade700,
            ),
          );
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLocating = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not fetch location: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showLocationServiceDisabledDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.location_off, color: Colors.orange, size: 28),
              SizedBox(width: 12),
              Text('Location Services Off', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          content: const Text(
            'Your device\'s Location/GPS services are currently turned off. '
            'Please pull down your mobile device quick-settings panel and turn on "Location" or "GPS" to pinpoint your current location.',
            style: TextStyle(height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK', style: TextStyle(color: Color(0xFF1545A5), fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _showPermissionDeniedForeverDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.security_outlined, color: Colors.red, size: 28),
              SizedBox(width: 12),
              Text('Permission Blocked', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          content: const Text(
            'Location permission is blocked in your browser settings. '
            'To allow location access:\n\n'
            '1. Tap the site settings/lock icon in your browser URL bar.\n'
            '2. Change Location permission to "Allow".\n'
            '3. Reload the booking page and try again.',
            style: TextStyle(height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK', style: TextStyle(color: Color(0xFF1545A5), fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _showOutsideIndiaLocationDialog(Position position, double distanceInKm) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.check_circle_outline, color: Colors.green, size: 28),
              SizedBox(width: 12),
              Text('Active GPS Verified!', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Your browser\'s active GPS sensor was successfully verified!',
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green, height: 1.4),
              ),
              const SizedBox(height: 12),
              Text(
                'Since you are testing from outside New Delhi, India (detected distance: ${distanceInKm.toStringAsFixed(0)} km), '
                'we have simulated a close-range delivery (approx. 2.4 km from our Connaught Place branch) so you can complete checkout '
                'and watch the live scooter tracker animation work!',
                style: const TextStyle(fontSize: 13, height: 1.4, color: Color(0xFF475569)),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Test Checkout Now', style: TextStyle(color: Color(0xFF1545A5), fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = widget.cart;
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isMobileCompact = screenWidth < 600;
    final isDesktop = screenWidth > 950;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).cardColor,
        elevation: 1,
        title: Row(
          children: [
            IconButton(
              icon: Icon(
                Icons.arrow_back,
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white
                    : const Color(0xFF1545A5),
              ),
              onPressed: () => widget.onNavigate('home'),
            ),
            const SizedBox(width: 8),
            Text(
              'Delivery Booking',
              style: TextStyle(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white
                    : const Color(0xFF1A1F36),
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
        automaticallyImplyLeading: false,
      ),
      body: AnimatedBuilder(
        animation: cart,
        builder: (context, child) {
          if (cart.items.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.shopping_cart_outlined, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('No items in cart', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => widget.onNavigate('home'),
                    child: const Text('Return to Menu'),
                  )
                ],
              ),
            );
          }

          final checkoutForm = Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Delivery Contact Details
                _buildSectionHeader('1. Contact Information'),
                const SizedBox(height: 16),
                isMobileCompact
                    ? Column(
                        children: [
                          _buildTextField(
                            controller: _nameController,
                            label: 'Full Name',
                            hint: 'e.g. Shafeeq',
                            icon: Icons.person_outline,
                          ),
                          const SizedBox(height: 16),
                          _buildTextField(
                            controller: _phoneController,
                            label: 'Phone Number',
                            hint: 'e.g. +20 101 234 5678',
                            icon: Icons.phone_android_outlined,
                            keyboardType: TextInputType.phone,
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              controller: _nameController,
                              label: 'Full Name',
                              hint: 'e.g. Shafeeq',
                              icon: Icons.person_outline,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildTextField(
                              controller: _phoneController,
                              label: 'Phone Number',
                              hint: 'e.g. +20 101 234 5678',
                              icon: Icons.phone_android_outlined,
                              keyboardType: TextInputType.phone,
                            ),
                          ),
                        ],
                      ),
                const SizedBox(height: 24),

                // 2. Google Map Delivery Location
                _buildSectionHeader('2. Delivery Location'),
                const SizedBox(height: 16),
                
                // Map control panel (Search bar & View toggles)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                        offset: Offset(0, -1),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Search bar
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.search, color: Colors.grey, size: 20),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Search for delivery address...',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: Colors.grey, fontSize: 13),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      
                      // Map vs Satellite Toggles
                      Container(
                        height: 38,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _isSatelliteMode = false;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: !_isSatelliteMode ? const Color(0xFF1545A5) : Colors.transparent,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  'Map',
                                  style: TextStyle(
                                    color: !_isSatelliteMode ? Colors.white : const Color(0xFF475569),
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _isSatelliteMode = true;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: _isSatelliteMode ? const Color(0xFF1545A5) : Colors.transparent,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  'Satellite',
                                  style: TextStyle(
                                    color: _isSatelliteMode ? Colors.white : const Color(0xFF475569),
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Interactive Vector Google Map Frame
                LayoutBuilder(
                  builder: (context, mapConstraints) {
                    final double mapWidth = mapConstraints.maxWidth;
                    final double mapHeight = 320.0;
                    return Container(
                      height: mapHeight,
                      decoration: const BoxDecoration(
                        border: Border(
                          left: BorderSide(color: Color(0xFFE2E8F0)),
                          right: BorderSide(color: Color(0xFFE2E8F0)),
                        ),
                      ),
                      child: Stack(
                        children: [
                          // Tap/Drag Map gesture detector
                          GestureDetector(
                            onPanUpdate: (details) {
                              setState(() {
                                _isMapLocationPinned = true;
                                double dx = (details.localPosition.dx / mapWidth).clamp(0.0, 1.0);
                                double dy = (details.localPosition.dy / mapHeight).clamp(0.0, 1.0);
                                cart.updateLocation(dx, dy);
                              });
                            },
                            onTapDown: (details) {
                              setState(() {
                                _isMapLocationPinned = true;
                                double dx = (details.localPosition.dx / mapWidth).clamp(0.0, 1.0);
                                double dy = (details.localPosition.dy / mapHeight).clamp(0.0, 1.0);
                                cart.updateLocation(dx, dy);
                              });
                            },
                            child: Positioned.fill(
                              child: CustomPaint(
                                painter: MapVectorPainter(isSatelliteMode: _isSatelliteMode),
                              ),
                            ),
                          ),
                          
                          // Lee Laban Store Branch Marker (Connaught Place)
                          Positioned(
                            left: 0.2 * (mapWidth - 36),
                            top: 0.8 * (mapHeight - 48),
                            child: Tooltip(
                              message: 'Lee Laban Store (Connaught Place)',
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: const BoxDecoration(
                                      color: Colors.orange,
                                      shape: BoxShape.circle,
                                      boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)],
                                    ),
                                    child: const Icon(Icons.storefront, color: Colors.white, size: 20),
                                  ),
                                  const SizedBox(height: 2),
                                  const ContainerMiniLabel(text: 'Lee Laban Shop'),
                                ],
                              ),
                            ),
                          ),
                          
                          // Customer Pinned Marker
                          Positioned(
                            left: cart.deliveryLatitude * (mapWidth - 36),
                            top: cart.deliveryLongitude * (mapHeight - 48),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Pulsing delivery marker pin
                                const Icon(Icons.location_pin, color: Colors.red, size: 40),
                                const SizedBox(height: 2),
                                ContainerMiniLabel(
                                  text: _isLocating ? 'Locating...' : 'Deliver Here',
                                ),
                              ],
                            ),
                          ),
                          
                          // Floating Zoom Buttons (+ / -) & GPS Button
                          Positioned(
                            right: 16,
                            bottom: 16,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Current location (GPS) button
                                FloatingActionButton.small(
                                  heroTag: 'gps_btn',
                                  onPressed: _isLocating ? null : _getUserLocation,
                                  backgroundColor: Colors.white,
                                  foregroundColor: const Color(0xFF1545A5),
                                  child: _isLocating
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(strokeWidth: 2.0),
                                        )
                                      : const Icon(Icons.my_location),
                                ),
                                const SizedBox(height: 8),
                                
                                // Zoom-in Zoom-out mocks
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
                                  ),
                                  child: Column(
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.add, size: 20),
                                        onPressed: () {},
                                      ),
                                      const Divider(height: 1, color: Colors.grey),
                                      IconButton(
                                        icon: const Icon(Icons.remove, size: 20),
                                        onPressed: () {},
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                ),
                
                // Footer Address Display bar mimicking Google Maps
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.red, size: 22),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _isMapLocationPinned
                                  ? 'Street ${(cart.deliveryLatitude * 150).toInt() + 10}, Building ${(cart.deliveryLongitude * 50).toInt() + 1}'
                                  : 'Location not set',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF1E293B)),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _isMapLocationPinned
                                  ? 'Coordinates: ${cart.deliveryLatitude.toStringAsFixed(4)}, ${cart.deliveryLongitude.toStringAsFixed(4)} (New Delhi, India)'
                                  : 'Drag the pin or click GPS to set delivery address.',
                              style: const TextStyle(fontSize: 11, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _buildMapStatusBanner(cart),
                const SizedBox(height: 24),

                // 3. Delivery Option
                _buildSectionHeader('3. Delivery Option'),
                const SizedBox(height: 16),
                _buildDeliveryOptions(cart),
                const SizedBox(height: 24),

                // 4. Scheduling System
                _buildSectionHeader('4. Delivery Scheduling'),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.flash_on, size: 16),
                            SizedBox(width: 8),
                            Text('Deliver ASAP (30 mins)'),
                          ],
                        ),
                        selected: cart.isASAP,
                        onSelected: (val) {
                          setState(() {
                            cart.isASAP = true;
                          });
                        },
                        selectedColor: const Color(0xFFE3F2FD),
                        labelStyle: TextStyle(
                          color: cart.isASAP ? const Color(0xFF1545A5) : const Color(0xFF78909C),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ChoiceChip(
                        label: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.schedule, size: 16),
                            SizedBox(width: 8),
                            Text('Schedule for Later'),
                          ],
                        ),
                        selected: !cart.isASAP,
                        onSelected: (val) {
                          setState(() {
                            cart.isASAP = false;
                          });
                        },
                        selectedColor: const Color(0xFFE3F2FD),
                        labelStyle: TextStyle(
                          color: !cart.isASAP ? const Color(0xFF1545A5) : const Color(0xFF78909C),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                if (!cart.isASAP) ...[
                  const SizedBox(height: 16),
                  const Text('Select Time Slot:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 40,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _timeSlots.length,
                      itemBuilder: (context, index) {
                        final slot = _timeSlots[index];
                        final isSelected = cart.scheduledTimeSlot == slot;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            label: Text(slot),
                            selected: isSelected,
                            onSelected: (val) {
                              setState(() {
                                cart.scheduledTimeSlot = slot;
                              });
                            },
                            selectedColor: const Color(0xFF1545A5),
                            labelStyle: TextStyle(
                              color: isSelected ? Colors.white : const Color(0xFF1545A5),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
                const SizedBox(height: 24),

                // 5. Payment Methods & Flipping Card Widget
                _buildSectionHeader('5. Payment Method'),
                const SizedBox(height: 16),
                _buildPaymentOption(
                  id: 'cod',
                  title: 'Cash on Delivery (COD)',
                  subtitle: 'Pay at your doorstep with Cash or POS card.',
                  icon: Icons.monetization_on_outlined,
                  cart: cart,
                ),
                const SizedBox(height: 12),
                _buildPaymentOption(
                  id: 'card',
                  title: 'Credit / Debit Card',
                  subtitle: 'Secure direct payment via credit provider.',
                  icon: Icons.credit_card_outlined,
                  cart: cart,
                ),
                const SizedBox(height: 12),
                _buildPaymentOption(
                  id: 'wallet',
                  title: 'Digital Wallet / Fawry',
                  subtitle: 'Quick pay with online wallets.',
                  icon: Icons.account_balance_wallet_outlined,
                  cart: cart,
                ),

                // Flipping Credit Card Form
                if (cart.paymentMethod == 'card') ...[
                  const SizedBox(height: 24),
                  
                  // Interactive Credit Card Graphic with 3D Flipping Rotation
                  Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: AnimatedBuilder(
                        animation: _cardFlipAnimation,
                        builder: (context, child) {
                          final angle = _cardFlipAnimation.value;
                          final isBack = angle >= pi / 2;
                          return Transform(
                            transform: Matrix4.identity()
                              ..setEntry(3, 2, 0.001) // perspective
                              ..rotateY(angle),
                            alignment: Alignment.center,
                            child: isBack
                                ? Transform(
                                    transform: Matrix4.identity()..rotateY(pi),
                                    alignment: Alignment.center,
                                    child: _buildCreditCardBack(cart),
                                  )
                                : _buildCreditCardFront(cart),
                          );
                        },
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Card input fields
                  _buildTextField(
                    controller: _cardNumberController,
                    label: 'Card Number',
                    hint: 'XXXX XXXX XXXX XXXX',
                    icon: Icons.credit_card,
                    onTap: () => _flipCard(false),
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _cardHolderController,
                    label: 'Card Holder Name',
                    hint: 'e.g. Shafeeq Ahmed',
                    icon: Icons.person,
                    onTap: () => _flipCard(false),
                  ),
                  const SizedBox(height: 16),
                  isMobileCompact
                      ? Column(
                          children: [
                            _buildTextField(
                              controller: _cardExpiryController,
                              label: 'Expiry Date',
                              hint: 'MM/YY',
                              icon: Icons.calendar_today,
                              onTap: () => _flipCard(false),
                            ),
                            const SizedBox(height: 16),
                            _buildTextField(
                              controller: _cardCvvController,
                              label: 'CVV Code',
                              hint: 'XXX',
                              icon: Icons.lock_outline,
                              onTap: () => _flipCard(true),
                            ),
                          ],
                        )
                      : Row(
                          children: [
                            Expanded(
                              child: _buildTextField(
                                controller: _cardExpiryController,
                                label: 'Expiry Date',
                                hint: 'MM/YY',
                                icon: Icons.calendar_today,
                                onTap: () => _flipCard(false),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildTextField(
                                controller: _cardCvvController,
                                label: 'CVV Code',
                                hint: 'XXX',
                                icon: Icons.lock_outline,
                                onTap: () => _flipCard(true),
                              ),
                            ),
                          ],
                        ),
                ],
                const SizedBox(height: 40),
              ],
            ),
          );

          final checkoutSummary = Card(
            color: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Order Summary',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A1F36)),
                  ),
                  const SizedBox(height: 16),
                  
                  // Order item totals
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: cart.items.length,
                    itemBuilder: (context, index) {
                      final item = cart.items.values.toList()[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '${item.product.name} x${item.quantity}',
                                style: const TextStyle(fontSize: 14, color: Color(0xFF4A5568)),
                              ),
                            ),
                            Text(
                              '${(item.product.price * item.quantity).toInt()}/-',
                              style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1545A5)),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const Divider(color: Color(0xFFECEFF1), height: 24),
                  
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Subtotal', style: TextStyle(color: Color(0xFF78909C))),
                      Text('${cart.subtotal.toInt()}/-', style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 8),

                  if (cart.promoDiscountPercentage > 0) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Discount (${(cart.promoDiscountPercentage * 100).toInt()}%)', style: const TextStyle(color: Color(0xFF4CAF50))),
                        Text('-${cart.discountAmount.toInt()}/-', style: const TextStyle(color: Color(0xFF4CAF50), fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Delivery Fee', style: TextStyle(color: Color(0xFF78909C))),
                          if (_isMapLocationPinned)
                            Text(
                              'Distance: ${cart.deliveryDistance.toStringAsFixed(1)} km',
                              style: const TextStyle(fontSize: 10, color: Colors.grey),
                            )
                          else
                            const Text(
                              'Location not pinned',
                              style: TextStyle(fontSize: 10, color: Colors.grey),
                            ),
                        ],
                      ),
                      Text(
                        (cart.deliveryFee - (cart.isExpressDelivery ? 30.0 : 0.0)) == 0.0
                            ? 'FREE'
                            : '${(cart.deliveryFee - (cart.isExpressDelivery ? 30.0 : 0.0)).toInt()}/-',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: (cart.deliveryFee - (cart.isExpressDelivery ? 30.0 : 0.0)) == 0.0
                              ? Colors.green.shade700
                              : const Color(0xFF1545A5),
                        ),
                      ),
                    ],
                  ),
                  if (cart.isExpressDelivery) ...[
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.bolt, color: Colors.orange, size: 14),
                            SizedBox(width: 4),
                            Text(
                              'Express Charge',
                              style: TextStyle(
                                color: Colors.orange,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '+30/-',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.orange.shade800,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const Divider(color: Color(0xFFECEFF1), height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Grand Total',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A1F36)),
                      ),
                      Text(
                        '${cart.total.toInt()}/-',
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF1545A5)),
                      ),
                    ],
                  ),
                  // Blocker warning if store is closed or minimum order value not met
                  if (!cart.isStoreOpen) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.lock_outline, color: Colors.redAccent, size: 16),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Ordering is currently disabled as the store is closed.',
                              style: TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ] else if (cart.subtotal < cart.minimumOrderValue) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orangeAccent.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.warning_amber_rounded, color: Colors.orangeAccent, size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Minimum order amount of ₹ ${cart.minimumOrderValue.toInt()} is required to checkout. Add ₹ ${(cart.minimumOrderValue - cart.subtotal).toInt()} more of desserts first.',
                              style: const TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Submit Booking Button
                  ElevatedButton(
                    onPressed: (!cart.isStoreOpen || cart.subtotal < cart.minimumOrderValue) ? null : _submitBooking,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1545A5),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.delivery_dining),
                        const SizedBox(width: 10),
                        const Text(
                          'Confirm Booking & Pay',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 12),
                  const Center(
                    child: Text(
                      'No charges will be placed yet. Pay on delivery/completion.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ),
                ],
              ),
            ),
          );

          return LayoutBuilder(
            builder: (context, constraints) {
              if (isDesktop) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(40.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: checkoutForm,
                      ),
                      const SizedBox(width: 40),
                      Expanded(
                        flex: 2,
                        child: checkoutSummary,
                      ),
                    ],
                  ),
                );
              } else {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      checkoutForm,
                      const SizedBox(height: 20),
                      checkoutSummary,
                      const SizedBox(height: 40),
                    ],
                  ),
                );
              }
            },
          );
        },
      ),
    );
  }

  Widget _buildDeliveryOptions(Cart cart) {
    final double dist = cart.deliveryDistance;
    final bool isPinned = _isMapLocationPinned;
    final bool isExpressAvailable = isPinned && dist <= 10.0;
    
    return Column(
      children: [
        _buildDeliveryOptionCard(
          id: 'standard',
          title: 'Standard Delivery',
          subtitle: 'Regular delivery based on distance. Free delivery conditions apply.',
          icon: Icons.delivery_dining,
          priceText: 'Base Rate',
          isSelected: !cart.isExpressDelivery,
          isEnabled: true,
          badgeText: null,
          gradientColors: [const Color(0xFF1545A5), const Color(0xFF0D47A1)],
          onTap: () {
            cart.setExpressDelivery(false);
          },
        ),
        const SizedBox(height: 12),
        _buildDeliveryOptionCard(
          id: 'express',
          title: 'Premium Express Delivery',
          subtitle: '⚡ Lightning fast delivery within 30 minutes! Limited to 10 km range.',
          icon: Icons.bolt,
          priceText: '+30/- Rs Extra',
          isSelected: cart.isExpressDelivery,
          isEnabled: isExpressAvailable,
          badgeText: !isPinned 
              ? 'PIN LOCATION FIRST' 
              : (dist > 10.0 ? 'OUT OF RANGE (>10 km)' : '⚡ FASTEST'),
          gradientColors: [Colors.orange.shade700, Colors.red.shade700],
          onTap: () {
            if (isExpressAvailable) {
              cart.setExpressDelivery(true);
            } else if (dist > 10.0) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Express delivery is only available up to 10 km!'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
        ),
      ],
    );
  }

  Widget _buildDeliveryOptionCard({
    required String id,
    required String title,
    required String subtitle,
    required IconData icon,
    required String priceText,
    required bool isSelected,
    required bool isEnabled,
    required String? badgeText,
    required List<Color> gradientColors,
    required VoidCallback onTap,
  }) {
    final Color activeColor = isSelected 
        ? (id == 'express' ? Colors.orange.shade800 : const Color(0xFF1545A5))
        : const Color(0xFFE2E8F0);
        
    return GestureDetector(
      onTap: isEnabled ? onTap : null,
      child: Opacity(
        opacity: isEnabled ? 1.0 : 0.6,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected 
                ? (id == 'express' ? Colors.orange.shade50 : const Color(0xFFE3F2FD)) 
                : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? activeColor : const Color(0xFFE2E8F0),
              width: isSelected ? 2.5 : 1.0,
            ),
            boxShadow: isSelected 
                ? [
                    BoxShadow(
                      color: activeColor.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    )
                  ]
                : null,
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: isSelected 
                      ? LinearGradient(colors: gradientColors)
                      : null,
                  color: isSelected ? null : const Color(0xFFF1F5F9),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon, 
                  color: isSelected ? Colors.white : Colors.grey, 
                  size: 24
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? activeColor : const Color(0xFF1E293B),
                          ),
                        ),
                        if (badgeText != null) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: isSelected 
                                  ? (id == 'express' ? Colors.orange.shade700 : const Color(0xFF1545A5))
                                  : Colors.grey.shade400,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              badgeText,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11,
                        color: isSelected ? activeColor.withOpacity(0.8) : Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    priceText,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: isSelected ? activeColor : const Color(0xFF475569),
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (isSelected)
                    Icon(Icons.check_circle, color: activeColor, size: 22)
                  else
                    const Icon(Icons.circle_outlined, color: Colors.grey, size: 22),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Section Headers
  Widget _buildSectionHeader(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: Color(0xFF1545A5),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: 60,
          height: 3,
          decoration: BoxDecoration(
            color: const Color(0xFF1545A5),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ],
    );
  }

  // Styled Form Fields
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool validatorRequired = true,
    VoidCallback? onTap,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      onTap: onTap,
      validator: (val) {
        if (validatorRequired && (val == null || val.isEmpty)) {
          return '$label is required';
        }
        return null;
      },
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: const Color(0xFF1545A5)),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFECEFF1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF1545A5), width: 1.5),
        ),
      ),
    );
  }

  // Choice Selectors for Payments
  Widget _buildPaymentOption({
    required String id,
    required String title,
    required String subtitle,
    required IconData icon,
    required Cart cart,
  }) {
    final isSelected = cart.paymentMethod == id;
    return GestureDetector(
      onTap: () {
        cart.setPaymentMethod(id);
        _flipCard(false);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE3F2FD) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xFF1545A5) : const Color(0xFFE2E8F0),
            width: isSelected ? 2.0 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? const Color(0xFF1545A5) : Colors.grey, size: 24),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? const Color(0xFF1545A5) : const Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: isSelected ? const Color(0xFF1545A5).withOpacity(0.8) : Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: Color(0xFF1545A5), size: 22)
            else
              const Icon(Icons.circle_outlined, color: Colors.grey, size: 22),
          ],
        ),
      ),
    );
  }

  // Credit Card Front Graphic
  Widget _buildCreditCardFront(Cart cart) {
    return Container(
      width: 320,
      height: 190,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1545A5), Color(0xFF0D47A1)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1545A5).withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Icon(Icons.wifi, color: Colors.white70, size: 24),
              Text(
                'Lee Laban Card',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            cart.cardNumber.isEmpty ? 'XXXX XXXX XXXX XXXX' : cart.cardNumber,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 2.0,
              fontFamily: 'Courier',
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('CARD HOLDER', style: TextStyle(color: Colors.white70, fontSize: 8, letterSpacing: 0.5)),
                  const SizedBox(height: 4),
                  Text(
                    cart.cardHolder.isEmpty ? 'SHAHEEQ AHMED' : cart.cardHolder.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('EXPIRES', style: TextStyle(color: Colors.white70, fontSize: 8, letterSpacing: 0.5)),
                  const SizedBox(height: 4),
                  Text(
                    cart.cardExpiry.isEmpty ? 'MM/YY' : cart.cardExpiry,
                    style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Credit Card Back Graphic
  Widget _buildCreditCardBack(Cart cart) {
    return Container(
      width: 320,
      height: 190,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0D47A1), Color(0xFF0A2E63)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1545A5).withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 24),
          // Magnetic Stripe
          Container(
            height: 40,
            color: Colors.black87,
          ),
          const SizedBox(height: 24),
          // CVV Box
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 36,
                    color: Colors.white,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: const Text(
                      'AUTHORIZED SIGNATURE',
                      style: TextStyle(color: Colors.grey, fontSize: 8, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                Container(
                  width: 60,
                  height: 36,
                  color: Colors.orangeAccent,
                  alignment: Alignment.center,
                  child: Text(
                    cart.cardCvv.isEmpty ? 'XXX' : cart.cardCvv,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2.0,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Lee Laban Dessert Co. Support: support@leelaban.com',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapStatusBanner(Cart cart) {
    if (!_isMapLocationPinned) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          border: Border.all(color: Colors.red.shade200),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.location_searching, color: Colors.red, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Please tap on the map to pin your delivery location.',
                style: TextStyle(color: Colors.red.shade800, fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      );
    }

    final double dist = cart.deliveryDistance;
    if (dist > 12.0) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          border: Border.all(color: Colors.red.shade300, width: 1.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.block, color: Colors.red, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'We do not deliver beyond 12 km! (Current: ${dist.toStringAsFixed(1)} km from shop)',
                style: const TextStyle(color: Colors.red, fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      );
    }

    // Within delivery range
    final int items = cart.totalItemsCount;
    bool isFree = false;
    String message = '';
    IconData icon = Icons.info_outline;
    Color color = const Color(0xFF1545A5);
    Color bgColor = const Color(0xFFE9F0FE);
    Color borderColor = const Color(0xFFC3D8FD);

    if (dist < 6.0) {
      isFree = true;
      message = 'Free delivery for orders under 6 km! (Current: ${dist.toStringAsFixed(1)} km)';
    } else if (dist < 8.0) {
      if (items >= 2) {
        isFree = true;
        message = 'Free delivery! Distance < 8 km with $items items in cart. (Current: ${dist.toStringAsFixed(1)} km)';
      } else {
        isFree = false;
        int diff = 2 - items;
        message = 'Standard delivery fee is 40/-. Add $diff more item${diff > 1 ? "s" : ""} for FREE delivery! (Current: ${dist.toStringAsFixed(1)} km)';
      }
    } else {
      // 8 to 12 km
      if (items >= 3) {
        isFree = true;
        message = 'Free delivery! Distance 8-12 km with $items items in cart. (Current: ${dist.toStringAsFixed(1)} km)';
      } else {
        isFree = false;
        int diff = 3 - items;
        message = 'Standard delivery fee is 40/-. Add $diff more item${diff > 1 ? "s" : ""} for FREE delivery! (Current: ${dist.toStringAsFixed(1)} km)';
      }
    }

    if (isFree) {
      icon = Icons.check_circle;
      color = Colors.green.shade700;
      bgColor = Colors.green.shade50;
      borderColor = Colors.green.shade200;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

// Custom Mini Label widget
class ContainerMiniLabel extends StatelessWidget {
  final String text;
  const ContainerMiniLabel({Key? key, required this.text}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
      ),
    );
  }
}

// Vector painted map interface
class MapVectorPainter extends CustomPainter {
  final bool isSatelliteMode;

  MapVectorPainter({required this.isSatelliteMode});

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final Paint roadPaint = Paint()
      ..color = isSatelliteMode ? const Color(0xFFE2E8F0) : Colors.white
      ..strokeWidth = 14.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final Paint borderPaint = Paint()
      ..color = isSatelliteMode ? const Color(0xFF334155) : const Color(0xFFCFD8DC)
      ..strokeWidth = 16.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final Paint blockPaint = Paint()
      ..color = isSatelliteMode ? const Color(0xFF0F172A) : const Color(0xFFDCEDC8)
      ..style = PaintingStyle.fill;

    // Draw background blocks
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = isSatelliteMode ? const Color(0xFF1E293B) : const Color(0xFFECEFF1),
    );

    // Satellite terrain details or standard park spaces
    if (isSatelliteMode) {
      final Paint forestPaint = Paint()..color = const Color(0xFF022C22);
      final Paint waterPaint = Paint()..color = const Color(0xFF0C4A6E);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(20, 20, w * 0.3, h * 0.4), const Radius.circular(8)), forestPaint);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.6, 20, w * 0.3, h * 0.35), const Radius.circular(8)), waterPaint);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(20, h * 0.65, w * 0.5, h * 0.25), const Radius.circular(8)), forestPaint);
    } else {
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(20, 20, w * 0.3, h * 0.4), const Radius.circular(8)), blockPaint);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.6, 20, w * 0.3, h * 0.35), const Radius.circular(8)), blockPaint);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(20, h * 0.65, w * 0.5, h * 0.25), const Radius.circular(8)), blockPaint);
    }

    // Grid Roads
    final Path roads = Path()
      ..moveTo(w * 0.1, 0)
      ..lineTo(w * 0.1, h)
      ..moveTo(w * 0.55, 0)
      ..lineTo(w * 0.55, h)
      ..moveTo(0, h * 0.5)
      ..lineTo(w, h * 0.5)
      ..moveTo(0, h * 0.2)
      ..quadraticBezierTo(w * 0.5, h * 0.2, w, h * 0.1)
      ..moveTo(w * 0.5, h * 0.5)
      ..quadraticBezierTo(w * 0.75, h * 0.75, w, h * 0.85);

    // Draw borders then roads for clean visual contrast
    canvas.drawPath(roads, borderPaint);
    canvas.drawPath(roads, roadPaint);
  }

  @override
  bool shouldRepaint(covariant MapVectorPainter oldDelegate) {
    return oldDelegate.isSatelliteMode != isSatelliteMode;
  }
}
