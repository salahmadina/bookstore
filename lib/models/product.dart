import '../data/sample_products.dart';

// One book or stationery item.
class Product {
  final String id;
  final String title;
  final String author;
  final String category;
  final String description;
  final String image;
  final double price;

  Product({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.description,
    required this.image,
    required this.price,
  });

  // Make a Product from a Firestore document.
  factory Product.fromMap(String id, Map<String, dynamic> data) {
    // Use the local photo for known products, so old image values saved in
    // Firestore (like web links) do not break the pictures.
    String image = data['image'] ?? '';
    for (final sample in sampleProducts) {
      if (sample['title'] == data['title']) {
        image = sample['image'] as String;
        break;
      }
    }
    return Product(
      id: id,
      title: data['title'] ?? '',
      author: data['author'] ?? '',
      category: data['category'] ?? '',
      description: data['description'] ?? '',
      image: image,
      price: (data['price'] ?? 0).toDouble(),
    );
  }
}
