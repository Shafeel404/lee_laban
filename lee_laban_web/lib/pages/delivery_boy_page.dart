import 'package:flutter/material.dart';
import '../models/cart.dart';

class DeliveryBoyPage extends StatefulWidget {
  final Cart cart;
  final Function(String) onNavigate;

  const DeliveryBoyPage({
    Key? key,
    required this.cart,
    required this.onNavigate,
  }) : super(key: key);

  @override
  State<DeliveryBoyPage> createState() => _DeliveryBoyPageState();
}

class _DeliveryBoyPageState extends State<DeliveryBoyPage> {
  
  @override
  Widget build(BuildContext context) {
    // Only show orders assigned to this logged in delivery boy and not yet delivered
    final myOrders = widget.cart.placedOrders.where((o) => 
      o.deliveryBoyUsername == widget.cart.loggedInUser && o.status != 'delivered'
    ).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Deliveries'),
        backgroundColor: const Color(0xFF1545A5),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              widget.cart.logout();
              widget.onNavigate('home');
            },
          )
        ],
      ),
      body: myOrders.isEmpty
          ? const Center(
              child: Text(
                'No active deliveries assigned to you.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: myOrders.length,
              itemBuilder: (context, index) {
                final order = myOrders[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(order.id, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.orange.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                order.status.toUpperCase(),
                                style: const TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _buildInfoRow(Icons.person, order.userName),
                        _buildInfoRow(Icons.phone, order.userPhone),
                        _buildInfoRow(Icons.location_on, '${order.apartmentNumber}, ${order.streetAddress}, ${order.district}'),
                        if (order.landmark.isNotEmpty)
                          _buildInfoRow(Icons.map, order.landmark),
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('${order.items.length} items', style: const TextStyle(color: Colors.grey)),
                            Text('EGP ${order.total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            onPressed: () {
                              widget.cart.updateOrderStatus(order.id, 'delivered');
                            },
                            child: const Text('Mark as Delivered'),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }
}
