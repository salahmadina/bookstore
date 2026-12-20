import 'package:flutter/material.dart';

// Shows a product photo from the assets folder (assets/images/).
// One widget used everywhere (card, details, cart).
// If the file is missing, a grey placeholder with the file name is shown,
// so you know which photo you still have to add.
class ProductImage extends StatelessWidget {
  final String path;
  final double? width;
  final double? height;

  const ProductImage({super.key, required this.path, this.width, this.height});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      path,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => _placeholder(),
    );
  }

  Widget _placeholder() {
    return Container(
      width: width,
      height: height,
      color: Colors.grey.shade200,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.image_outlined, color: Colors.grey.shade500, size: 32),
          Text(
            path.split('/').last, // the file name you must add
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}
