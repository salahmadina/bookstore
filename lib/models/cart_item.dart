// One product inside the cart, with its quantity.
class CartItem {
  final String id; // same as the product id
  final String title;
  final String image;
  final double price;
  final int quantity;

  CartItem({
    required this.id,
    required this.title,
    required this.image,
    required this.price,
    required this.quantity,
  });

  factory CartItem.fromMap(String id, Map<String, dynamic> data) {
    return CartItem(
      id: id,
      title: data['title'] ?? '',
      image: data['image'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      quantity: data['quantity'] ?? 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {'title': title, 'image': image, 'price': price, 'quantity': quantity};
  }
}
