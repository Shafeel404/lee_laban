import 'dart:async';
import 'package:flutter/material.dart';
import '../models/cart.dart';

class OrderTrackerPage extends StatefulWidget {
  final Cart cart;
  final Function(String) onNavigate;

  const OrderTrackerPage({
    Key? key,
    required this.cart,
    required this.onNavigate,
  }) : super(key: key);

  @override
  State<OrderTrackerPage> createState() => _OrderTrackerPageState();
}

class _OrderTrackerPageState extends State<OrderTrackerPage> {
  Timer? _timer;
  final List<Map<String, String>> _chatMessages = [];
  final TextEditingController _chatController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Default initial greetings
    final isExpress = widget.cart.isExpressDelivery;
    _chatMessages.add({
      'sender': 'rider',
      'text': isExpress
          ? 'Salam! I am Captain Koshari, your **Express Runner**. I am rushing your order in top gear! ⚡💨 Guaranteed delivery within 30 minutes!'
          : 'Salam! I am Captain Koshari. I am currently packing your Lee Laban order. Ready to fly! 🛵💨'
    });

    // Simulate progress timer (speed up to 2s intervals for express simulation)
    _timer = Timer.periodic(Duration(seconds: isExpress ? 2 : 4), (timer) {
      final cart = widget.cart;
      double nextProgress = cart.deliveryScooterProgress + 0.1;
      if (nextProgress > 1.0) {
        nextProgress = 1.0;
        _timer?.cancel();
      }
      cart.updateScooterProgress(nextProgress);

      // Trigger automatic progress chat updates
      if ((nextProgress - 0.3).abs() < 0.05) {
        _addRiderMessage(isExpress
            ? 'Express packing complete! Whipped cream perfectly layered. Starting my engine now! ⚡'
            : 'Dessert is perfectly layered and packed! Starting my engine right now.');
      } else if ((nextProgress - 0.7).abs() < 0.05) {
        _addRiderMessage(isExpress
            ? 'On the road in Express Mode! ⚡ Flying through Nasr Road safely. Keep your spoon ready! 🥄💨'
            : 'Out for delivery! Cruising through Nasr Road. Get the spoons ready! 🥄');
      } else if (nextProgress >= 1.0) {
        _addRiderMessage('I have arrived at your building! Ringing the bell now. Enjoy your sweet feast! 🎉');
      }
    });
  }

  void _addRiderMessage(String text) {
    setState(() {
      _chatMessages.add({'sender': 'rider', 'text': text});
    });
    _scrollToBottom();
  }

  void _sendUserMessage() {
    final text = _chatController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _chatMessages.add({'sender': 'user', 'text': text});
      _chatController.clear();
    });
    _scrollToBottom();

    // Trigger automated funny response based on user input
    Timer(const Duration(milliseconds: 1500), () {
      final cleanText = text.toLowerCase();
      String response = "Zooming as fast as I can! Your Lee Laban treats are safe and chilled! 🛵🧁";

      if (cleanText.contains('spoon') || cleanText.contains('fork')) {
        response = "I slipped 3 extra spoons and a stack of napkins in the side bag, boss! 🥄✨";
      } else if (cleanText.contains('where') || cleanText.contains('location') || cleanText.contains('far')) {
        if (widget.cart.deliveryScooterProgress < 0.3) {
          response = "The chef is just finalizing the fresh whipped cream topping! Leaving in 2 minutes.";
        } else if (widget.cart.deliveryScooterProgress < 0.7) {
          response = "Passing Nasr Road intersection now! Avoided the traffic, see you in 7 minutes!";
        } else {
          response = "Turning into your street! I can see your district block, I will be at the gate in 2 minutes!";
        }
      } else if (cleanText.contains('hot') || cleanText.contains('cold') || cleanText.contains('fresh')) {
        response = "Your Crispy Ummu Ali is insulated in thermal foil, and the Lazy Cat is on ice! Perfectly fresh.";
      } else if (cleanText.contains('hurry') || cleanText.contains('fast') || cleanText.contains('hungry')) {
        response = "Pushing the throttle! Flying past the lights safely. Hang tight, dessert is coming! 🏁🔥";
      }

      _addRiderMessage(response);
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _chatController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = widget.cart;
    final isDesktop = MediaQuery.of(context).size.width > 950;

    // Map status strings to readable steps
    int activeStep = 0;
    if (cart.currentStatus == 'preparing') {
      activeStep = 1;
    } else if (cart.currentStatus == 'out_for_delivery') {
      activeStep = 2;
    } else if (cart.currentStatus == 'delivered') {
      activeStep = 3;
    }

    final stepperTimeline = Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Order Timeline',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
            ),
            const SizedBox(height: 24),
            
            // Stepper custom items
            _buildStepperItem(
              stepNumber: 1,
              title: 'Order Placed & Confirmed',
              subtitle: 'Received at Lee Laban Nasr City branch.',
              isActive: activeStep >= 0,
              isCompleted: activeStep > 0,
            ),
            _buildStepperDivider(isCompleted: activeStep > 0),
            _buildStepperItem(
              stepNumber: 2,
              title: 'Preparing Your Desserts',
              subtitle: 'Layering cold Koshari & baking hot Crispy Ummu Ali.',
              isActive: activeStep >= 1,
              isCompleted: activeStep > 1,
            ),
            _buildStepperDivider(isCompleted: activeStep > 1),
            _buildStepperItem(
              stepNumber: 3,
              title: 'Out for Delivery',
              subtitle: 'Captain Koshari is zooming with your thermal cooler bag.',
              isActive: activeStep >= 2,
              isCompleted: activeStep > 2,
            ),
            _buildStepperDivider(isCompleted: activeStep > 2),
            _buildStepperItem(
              stepNumber: 4,
              title: 'Delivered & Enjoyed',
              subtitle: 'Ring the doorbell! Enjoy your sweet feast.',
              isActive: activeStep >= 3,
              isCompleted: activeStep > 3,
              isLast: true,
            ),
          ],
        ),
      ),
    );

    final simulatedMap = Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Live Delivery Map',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                    ),
                    if (cart.isExpressDelivery) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [Colors.orange, Colors.red]),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.bolt, color: Colors.white, size: 12),
                            SizedBox(width: 4),
                            Text(
                              'Express Priority Mode Active',
                              style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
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
                    color: activeStep == 3 ? Colors.green : const Color(0xFF1545A5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    activeStep == 3
                        ? 'Delivered'
                        : (activeStep == 2 ? 'Out for Delivery' : 'Preparing'),
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Map canvas
            Container(
              height: 250,
              decoration: BoxDecoration(
                color: const Color(0xFFECEFF1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFCFD8DC)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  children: [
                    // Pathway painted background
                    Positioned.fill(
                      child: CustomPaint(
                        painter: TrackingRoutePainter(progress: cart.deliveryScooterProgress),
                      ),
                    ),
                    
                    // Client Address Pin
                    Positioned(
                      left: 280,
                      top: 40,
                      child: const Tooltip(
                        message: 'Your Address',
                        child: Icon(Icons.home_work, color: Color(0xFF1545A5), size: 36),
                      ),
                    ),

                    // Lee Laban Shop Branch
                    Positioned(
                      left: 40,
                      top: 170,
                      child: const Tooltip(
                        message: 'Lee Laban Nasr City',
                        child: Icon(Icons.storefront, color: Colors.orange, size: 32),
                      ),
                    ),

                    // Active moving scooter icon
                    _buildMovingScooter(cart.deliveryScooterProgress),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // Estimated time countdown
            Row(
              children: [
                const Icon(Icons.timer_outlined, color: Color(0xFF1545A5)),
                const SizedBox(width: 8),
                const Text('Estimated Delivery Time: ', style: TextStyle(color: Colors.grey)),
                Text(
                  activeStep == 3
                      ? 'Arrived!'
                      : (cart.isExpressDelivery
                          ? '${(12 - (cart.deliveryScooterProgress * 12)).toInt() + 3} mins'
                          : '${(25 - (cart.deliveryScooterProgress * 25)).toInt() + 5} mins'),
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1545A5)),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    final riderChat = Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      elevation: 3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Rider profile header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Color(0xFF1545A5),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 26,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.moped, color: Color(0xFF1545A5), size: 30),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Captain Koshari',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Fast Delivery Expert • Nasr City #442',
                        style: TextStyle(color: Colors.white70, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.call, color: Colors.white),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Calling Captain Koshari... dial number +201012345678')),
                    );
                  },
                ),
              ],
            ),
          ),

          // Messages area
          Container(
            height: 240,
            color: const Color(0xFFF8FAFC),
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _chatMessages.length,
              itemBuilder: (context, index) {
                final msg = _chatMessages[index];
                final isUser = msg['sender'] == 'user';
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: isUser ? const Color(0xFF1545A5) : Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(16),
                        topRight: const Radius.circular(16),
                        bottomLeft: isUser ? const Radius.circular(16) : Radius.zero,
                        bottomRight: isUser ? Radius.zero : const Radius.circular(16),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        )
                      ],
                    ),
                    constraints: const BoxConstraints(maxWidth: 280),
                    child: Text(
                      msg['text'] ?? '',
                      style: TextStyle(
                        color: isUser ? Colors.white : const Color(0xFF1E293B),
                        fontSize: 13,
                        height: 1.3,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Message input bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _chatController,
                    onSubmitted: (val) => _sendUserMessage(),
                    decoration: InputDecoration(
                      hintText: 'Type to Captain Koshari...',
                      hintStyle: const TextStyle(fontSize: 13),
                      filled: true,
                      fillColor: const Color(0xFFF1F5F9),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _sendUserMessage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1545A5),
                    foregroundColor: Colors.white,
                    shape: const CircleBorder(),
                    padding: const EdgeInsets.all(14),
                  ),
                  child: const Icon(Icons.send, size: 18),
                ),
              ],
            ),
          ),
        ],
      ),
    );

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
              'Live Order Tracker',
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
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isDesktop ? 40.0 : 20.0),
        child: isDesktop
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 4,
                    child: Column(
                      children: [
                        simulatedMap,
                        const SizedBox(height: 24),
                        stepperTimeline,
                      ],
                    ),
                  ),
                  const SizedBox(width: 40),
                  Expanded(
                    flex: 3,
                    child: Column(
                      children: [
                        riderChat,
                        const SizedBox(height: 24),
                        _buildBranchReturnCard(),
                      ],
                    ),
                  ),
                ],
              )
            : Column(
                children: [
                  simulatedMap,
                  const SizedBox(height: 20),
                  riderChat,
                  const SizedBox(height: 20),
                  stepperTimeline,
                  const SizedBox(height: 20),
                  _buildBranchReturnCard(),
                  const SizedBox(height: 40),
                ],
              ),
      ),
    );
  }

  // Back to home page trigger card
  Widget _buildBranchReturnCard() {
    return Card(
      color: const Color(0xFFE9F0FE),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Craving more dessert?',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1545A5)),
            ),
            const SizedBox(height: 8),
            const Text(
              'You can browse our full dessert menu and add items to your next booking while this one arrives.',
              style: TextStyle(fontSize: 12, color: Color(0xFF1545A5), height: 1.3),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => widget.onNavigate('home'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1545A5),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Back to Dessert Shop'),
            ),
          ],
        ),
      ),
    );
  }

  // Custom Stepper Item Widget
  Widget _buildStepperItem({
    required int stepNumber,
    required String title,
    required String subtitle,
    required bool isActive,
    required bool isCompleted,
    bool isLast = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: isCompleted
                  ? const Color(0xFF4CAF50)
                  : (isActive ? const Color(0xFF1545A5) : const Color(0xFFECEFF1)),
              child: isCompleted
                  ? const Icon(Icons.check, color: Colors.white, size: 16)
                  : Text(
                      '$stepNumber',
                      style: TextStyle(
                        color: isActive ? Colors.white : Colors.grey,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
            ),
          ],
        ),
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
                  color: isActive ? const Color(0xFF1E293B) : Colors.grey,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: isActive ? const Color(0xFF78909C) : Colors.grey.withOpacity(0.8),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Stepper divider lines
  Widget _buildStepperDivider({required bool isCompleted}) {
    return Container(
      margin: const EdgeInsets.only(left: 15, top: 4, bottom: 4),
      width: 2,
      height: 30,
      color: isCompleted ? const Color(0xFF4CAF50) : const Color(0xFFECEFF1),
    );
  }

  // Moving scooter placement calculation
  Widget _buildMovingScooter(double progress) {
    // Coordinate nodes mapping our custom painter path
    double x = 40.0;
    double y = 170.0;

    if (progress < 0.3) {
      double t = progress / 0.3;
      x = 40.0 + (110.0 - 40.0) * t;
      y = 170.0 + (125.0 - 170.0) * t;
    } else if (progress < 0.6) {
      double t = (progress - 0.3) / 0.3;
      x = 110.0 + (220.0 - 110.0) * t;
      y = 125.0 + (125.0 - 125.0) * t;
    } else {
      double t = (progress - 0.6) / 0.4;
      x = 220.0 + (280.0 - 220.0) * t;
      y = 125.0 + (40.0 - 125.0) * t;
    }

    // Centering widget offset
    return Positioned(
      left: x - 12,
      top: y - 12,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: const Color(0xFF1545A5),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1545A5).withOpacity(0.4),
              blurRadius: 8,
              offset: const Offset(0, 3),
            )
          ],
        ),
        child: const Icon(Icons.moped, color: Colors.white, size: 18),
      ),
    );
  }
}

// Vector Route painted background
class TrackingRoutePainter extends CustomPainter {
  final double progress;

  TrackingRoutePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final Paint bgPaint = Paint()..color = const Color(0xFFF1F5F9);
    final Paint linePaint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final Paint activeLinePaint = Paint()
      ..color = const Color(0xFF4CAF50)
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Draw background blocks
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bgPaint);

    // Decorative river / canals
    final Paint riverPaint = Paint()..color = const Color(0xFFE2E8F0);
    canvas.drawRect(Rect.fromLTWH(w * 0.4, 0, 16, h), riverPaint);

    // Grid coordinates
    // Start: (40, 170) -> Mid 1: (110, 125) -> Mid 2: (220, 125) -> End: (280, 40)
    final Path fullPath = Path()
      ..moveTo(40, 170)
      ..lineTo(110, 125)
      ..lineTo(220, 125)
      ..lineTo(280, 40);

    canvas.drawPath(fullPath, linePaint);

    // Draw active trail progress
    final Path activePath = Path()..moveTo(40, 170);

    if (progress < 0.3) {
      double t = progress / 0.3;
      double x = 40.0 + (110.0 - 40.0) * t;
      double y = 170.0 + (125.0 - 170.0) * t;
      activePath.lineTo(x, y);
    } else if (progress < 0.6) {
      double t = (progress - 0.3) / 0.3;
      double x = 110.0 + (220.0 - 110.0) * t;
      double y = 125.0 + (125.0 - 125.0) * t;
      activePath.lineTo(110, 125);
      activePath.lineTo(x, y);
    } else {
      double t = (progress - 0.6) / 0.4;
      double x = 220.0 + (280.0 - 220.0) * t;
      double y = 125.0 + (40.0 - 125.0) * t;
      activePath.lineTo(110, 125);
      activePath.lineTo(220, 125);
      activePath.lineTo(x, y);
    }

    if (progress > 0.0) {
      canvas.drawPath(activePath, activeLinePaint);
    }
  }

  @override
  bool shouldRepaint(covariant TrackingRoutePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
