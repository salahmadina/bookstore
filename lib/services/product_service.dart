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

  // Adds the sample products to Firestore.
  // The document id is the image name (e.g. "alchemist"), so pressing this
  // again replaces the products instead of making duplicates.
  Future<void> addSampleProducts() async {
    final batch = FirebaseFirestore.instance.batch();
    for (final product in sampleProducts) {
      final id = (product['image'] as String).split('/').last.split('.').first;
      batch.set(_products.doc(id), product);
    }
    await batch.commit();
  }
}
