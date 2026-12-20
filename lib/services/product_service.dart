import 'package:cloud_firestore/cloud_firestore.dart';
import '../data/sample_products.dart';
import '../models/product.dart';

// Reads products from Firestore.
class ProductService {
  final _products = FirebaseFirestore.instance.collection('products');

  // A live list of all products (updates automatically).
  Stream<List<Product>> getProducts() {
    return _products.snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => Product.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  // Adds the sample products to Firestore, only if there are no products yet.
  // The document id is the image name (e.g. "alchemist").
  Future<void> addSampleProductsIfEmpty() async {
    final existing = await _products.limit(1).get();
    if (existing.docs.isNotEmpty) return;
    final batch = FirebaseFirestore.instance.batch();
    for (final product in sampleProducts) {
      final id = (product['image'] as String).split('/').last.split('.').first;
      batch.set(_products.doc(id), product);
    }
    await batch.commit();
  }
}
