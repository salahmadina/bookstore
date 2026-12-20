import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/favorites_provider.dart';
import '../services/product_service.dart';
import '../widgets/empty_state.dart';
import '../widgets/product_grid.dart';

// Shows only the products the user marked with a heart.
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final _productsStream = ProductService().getProducts();

  @override
  Widget build(BuildContext context) {
    final favoriteIds = context.watch<FavoritesProvider>().ids;

    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: StreamBuilder<List<Product>>(
        stream: _productsStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final products =
              snapshot.data!.where((p) => favoriteIds.contains(p.id)).toList();

          if (products.isEmpty) {
            return const EmptyState(
              icon: Icons.favorite_border,
              message: 'No favorites yet',
            );
          }
          return ProductGrid(products: products);
        },
      ),
    );
  }
}
