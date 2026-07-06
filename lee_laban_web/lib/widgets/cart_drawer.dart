import 'package:flutter/material.dart';
import '../models/cart.dart';

class CartDrawer extends StatefulWidget {
  final Cart cart;
  final VoidCallback onClose;
  final VoidCallback onCheckout;

  const CartDrawer({
    Key? key,
    required this.cart,
    required this.onClose,
    required this.onCheckout,
  }) : super(key: key);

  @override
  State<CartDrawer> createState() => _CartDrawerState();
}

class _CartDrawerState extends State<CartDrawer> {
  final TextEditingController _promoController = TextEditingController();
  String _promoMessage = '';
  bool _isSuccessMessage = true;

  void _applyPromo() {
    if (_promoController.text.isEmpty) return;
    bool success = widget.cart.applyPromo(_promoController.text);
    setState(() {
      if (success) {
        _promoMessage = 'Promo code applied successfully!';
        _isSuccessMessage = true;
      } else {
        _promoMessage = 'Invalid promo code! Try "LABAN15"';
        _isSuccessMessage = false;
      }
    });
  }

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = widget.cart;
    final cartItems = cart.items.values.toList();

    final double screenWidth = MediaQuery.of(context).size.width;
    return Container(
      width: screenWidth < 420 ? screenWidth : 420.0,
      height: double.infinity,
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Color(0xFF1545A5)),
                  onPressed: widget.onClose,
                ),
                const SizedBox(width: 12),
                const Text(
                  'My Order',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1F36),
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9F0FE),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '${cart.totalItemsCount} items',
                    style: const TextStyle(
                      color: Color(0xFF1545A5),
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          const Divider(height: 1, color: Color(0xFFECEFF1)),

          // Items list
          Expanded(
            child: cartItems.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.restaurant_menu_outlined,
                          size: 72,
                          color: const Color(0xFF1545A5).withOpacity(0.15),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Your cart is empty',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF78909C),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Add delicious Lee Laban desserts to start!',
                          style: TextStyle(
                            fontSize: 13,
                            color: const Color(0xFF78909C).withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    itemCount: cartItems.length,
                    itemBuilder: (context, index) {
                      final item = cartItems[index];
                      final p = item.product;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Mini graphic indicator
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF5F8FF),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Icon(
                                  Icons.rice_bowl,
                                  size: 26,
                                  color: const Color(0xFF1545A5).withOpacity(0.8),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            
                            // Info
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      color: Color(0xFF1A1F36),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${p.price.toInt()}/- each',
                                    style: TextStyle(
                                      color: const Color(0xFF1A1F36).withOpacity(0.5),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            
                            // Quantity selector
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline, size: 20),
                                  color: const Color(0xFF1545A5),
                                  onPressed: () => cart.decrementItemQuantity(p.id),
                                ),
                                Container(
                                  constraints: const BoxConstraints(minWidth: 24),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '${item.quantity}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      color: Color(0xFF1A1F36),
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add_circle_outline, size: 20),
                                  color: const Color(0xFF1545A5),
                                  onPressed: () => cart.addItem(p),
                                ),
                              ],
                            ),
                            
                            // Price
                            Text(
                              '${(p.price * item.quantity).toInt()}/-',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: Color(0xFF1545A5),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          
          const Divider(height: 1, color: Color(0xFFECEFF1)),

          // Billing panel
          if (cartItems.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Promos banner suggestion card
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3F2FD),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF90CAF9).withOpacity(0.6)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.discount, color: Color(0xFF1545A5), size: 18),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Use code "LABAN15" for 15% off!',
                            style: TextStyle(
                              color: Color(0xFF1545A5),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Promo code textfield
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _promoController,
                          decoration: InputDecoration(
                            hintText: 'Enter Coupon Code',
                            hintStyle: const TextStyle(fontSize: 13),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFFECEFF1)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFF1545A5)),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: _applyPromo,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1545A5),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Apply', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  
                  if (_promoMessage.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0, left: 4),
                      child: Text(
                        _promoMessage,
                        style: TextStyle(
                          fontSize: 12,
                          color: _isSuccessMessage ? const Color(0xFF4CAF50) : const Color(0xFFF44336),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  
                  const SizedBox(height: 16),

                  // Receipt rows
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
                        Row(
                          children: [
                            const Text('Discount ', style: TextStyle(color: Color(0xFF78909C))),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFF4CAF50).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                '${(cart.promoDiscountPercentage * 100).toInt()}%',
                                style: const TextStyle(color: Color(0xFF4CAF50), fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '-${cart.discountAmount.toInt()}/-',
                          style: const TextStyle(color: Color(0xFF4CAF50), fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Delivery Fee', style: TextStyle(color: Color(0xFF78909C))),
                      Text('${cart.deliveryFee.toInt()}/-', style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                  
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12.0),
                    child: Divider(height: 1, color: Color(0xFFECEFF1)),
                  ),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Amount',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A1F36)),
                      ),
                      Text(
                        '${cart.total.toInt()}/-',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF1545A5)),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Blocker text if minimum order value not met, or store closed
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
                    const SizedBox(height: 12),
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
                              'Minimum order amount of ₹ ${cart.minimumOrderValue.toInt()} is required to checkout. Add ₹ ${(cart.minimumOrderValue - cart.subtotal).toInt()} more.',
                              style: const TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  
                  // Checkout booking button
                  ElevatedButton(
                    onPressed: (cart.isStoreOpen && cart.subtotal >= cart.minimumOrderValue)
                        ? widget.onCheckout
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1545A5),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Proceed to Delivery Booking',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward, size: 18),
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
}
