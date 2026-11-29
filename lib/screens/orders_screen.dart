import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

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
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final orders = snapshot.data!.docs;
          if (orders.isEmpty) {
            return const Center(child: Text('No orders yet'));
          }
          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (_, i) {
              final order = orders[i].data();
              final date = (order['date'] as Timestamp?)?.toDate();
              final items = order['items'] as List;
              final total = (order['total'] as num).toStringAsFixed(0);

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ExpansionTile(
                  title: Text('Total: $total EGP'),
                  subtitle: Text(
                    date == null ? '' : '${date.day}/${date.month}/${date.year}',
                  ),
                  children: items
                      .map<Widget>((item) => ListTile(
                            dense: true,
                            title: Text(item['title']),
                            trailing: Text('${item['quantity']} x ${item['price']}'),
                          ))
                      .toList(),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
