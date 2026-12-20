import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../utils/format.dart';
import '../widgets/empty_state.dart';
import '../widgets/product_image.dart';

// The shopping cart: change quantity, remove, see total, place order.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  // Place the order and tell the user if it worked or failed.
  Future<void> _placeOrder(BuildContext context, CartProvider cart) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await cart.placeOrder();
      messenger.showSnackBar(const SnackBar(content: Text('Order placed!')));
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('Could not place the order, try again')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('My Cart')),
      body: cart.items.isEmpty
          ? const EmptyState(icon: Icons.shopping_cart_outlined, message: 'Your cart is empty')
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: cart.items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final item = cart.items[i];
                return Card(
                  child: Row(
                    children: [
                      ProductImage(path: item.image, width: 80, height: 100),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              formatPrice(item.price),
                              style: TextStyle(color: Theme.of(context).colorScheme.primary),
                            ),
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline),
                                  onPressed: () => cart.changeQuantity(item, -1),
                                ),
                                Text('${item.quantity}'),
                                IconButton(
                                  icon: const Icon(Icons.add_circle_outline),
                                  onPressed: () => cart.changeQuantity(item, 1),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        onPressed: () => cart.remove(item),
                      ),
                    ],
                  ),
                );
              },
            ),
      // Total price and the Place Order button
      bottomNavigationBar: cart.items.isEmpty
          ? null
          : Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total', style: TextStyle(fontSize: 18)),
                        Text(
                          formatPrice(cart.total),
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _placeOrder(context, cart),
                        child: const Text('Place Order'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
