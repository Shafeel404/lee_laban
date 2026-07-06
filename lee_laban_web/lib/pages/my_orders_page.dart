import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/cart.dart';

class MyOrdersPage extends StatelessWidget {
  final Cart cart;
  final Function(String) onNavigate;

  const MyOrdersPage({
    Key? key,
    required this.cart,
    required this.onNavigate,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Filter orders for the logged-in user
    final myOrders = cart.placedOrders
        .where((order) => order.userName == cart.loggedInUser)
        .toList();
    
    // Sort by timestamp descending (newest first)
    myOrders.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        title: const Text('My Orders'),
        backgroundColor: const Color(0xFF1545A5),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => onNavigate('home'),
        ),
      ),
      body: myOrders.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  const Text(
                    'You have no orders yet.',
                    style: TextStyle(fontSize: 18, color: Colors.black54),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => onNavigate('home'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1545A5),
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Start Shopping'),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: myOrders.length,
              itemBuilder: (context, index) {
                final order = myOrders[index];
                final dateFormat = DateFormat('MMM dd, yyyy - hh:mm a');
                
                // Determine color based on status
                Color statusColor = Colors.grey;
                String displayStatus = order.status;
                if (order.status == 'placed') {
                  statusColor = Colors.orange;
                  displayStatus = 'Placed';
                } else if (order.status == 'preparing') {
                  statusColor = Colors.blue;
                  displayStatus = 'Preparing';
                } else if (order.status == 'out_for_delivery') {
                  statusColor = Colors.purple;
                  displayStatus = 'Out for Delivery';
                } else if (order.status == 'delivered') {
                  statusColor = Colors.green;
                  displayStatus = 'Delivered';
                }

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Order #${order.id.substring(order.id.length > 8 ? order.id.length - 8 : 0)}',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: statusColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: statusColor.withValues(alpha: 0.5)),
                              ),
                              child: Text(
                                displayStatus,
                                style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          dateFormat.format(order.timestamp),
                          style: const TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                        const Divider(height: 24),
                        ...order.items.map((item) => Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('${item.quantity}x ${item.product.name}'),
                              Text('${item.product.price * item.quantity}/-'),
                            ],
                          ),
                        )),
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total', style: TextStyle(fontWeight: FontWeight.bold)),
                            Text('${order.total}/-', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1545A5))),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
