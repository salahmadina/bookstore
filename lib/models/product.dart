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
    return Product(
      id: id,
      title: data['title'] ?? '',
      author: data['author'] ?? '',
      category: data['category'] ?? '',
      description: data['description'] ?? '',
      image: data['image'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
    );
  }
}
