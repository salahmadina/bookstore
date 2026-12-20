import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../utils/format.dart';
import '../widgets/empty_state.dart';

// Shows the old orders of the user, newest first.
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(title: const Text('Order History')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .collection('orders')
            .orderBy('date', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final orders = snapshot.data!.docs;
          if (orders.isEmpty) {
            return const EmptyState(icon: Icons.receipt_long_outlined, message: 'No orders yet');
          }
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: orders.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (_, i) {
              final order = orders[i].data();
              final date = (order['date'] as Timestamp?)?.toDate();
              final items = order['items'] as List;

              return Card(
                child: ExpansionTile(
                  shape: const Border(), // remove the lines when opened
                  title: Text('Total: ${formatPrice(order['total'] as num)}'),
                  subtitle: Text(
                    date == null ? '' : '${date.day}/${date.month}/${date.year}',
                  ),
                  children: [
                    for (final item in items)
                      ListTile(
                        dense: true,
                        title: Text(item['title']),
                        trailing: Text('${item['quantity']} x ${formatPrice(item['price'])}'),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
