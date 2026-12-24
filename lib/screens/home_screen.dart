import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/product_service.dart';
import '../widgets/empty_state.dart';
import '../widgets/product_grid.dart';

// Shows all products, with search and category filter.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _productsStream = ProductService().getProducts();
  final _categories = ['All', 'Novels', 'Study Books', 'Notebooks', 'Pens'];
  String _search = '';
  String _category = 'All';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ATHAR')),
      body: Column(
        children: [
          // Search bar (its look comes from the theme)
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search by title or author',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) =>
                  setState(() => _search = value.trim().toLowerCase()),
            ),
          ),
          // Category chips
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              children: [
                for (final c in _categories)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(c),
                      selected: _category == c,
                      onSelected: (_) => setState(() => _category = c),
                    ),
                  ),
              ],
            ),
          ),
          // Products grid
          Expanded(
            child: StreamBuilder<List<Product>>(
              stream: _productsStream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                // Keep only the products that match the search and the category.
                final products = snapshot.data!.where((p) {
                  final matchSearch =
                      p.title.toLowerCase().contains(_search) ||
                      p.author.toLowerCase().contains(_search);
                  final matchCategory =
                      _category == 'All' || p.category == _category;
                  return matchSearch && matchCategory;
                }).toList();

                if (products.isEmpty) {
                  return const EmptyState(
                    icon: Icons.search_off,
                    message: 'No products found',
                  );
                }
                return ProductGrid(products: products);
              },
            ),
          ),
        ],
      ),
    );
  }
}
