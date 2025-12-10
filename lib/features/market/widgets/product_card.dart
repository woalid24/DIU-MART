import 'dart:io'; 
import 'package:flutter/foundation.dart'; // Added
import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // Added
import '../../../models/product_model.dart';
import '../../../services/auth_service.dart'; // Correct relative path
import '../product_details_screen.dart';

class ProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback? onDelete; // Added callback

  const ProductCard({super.key, required this.product, this.onDelete});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthService>(context, listen: false).firebaseUser;
    final isOwner = user != null && user.uid == product.sellerId;
    final imagePath = product.imageUrls.isNotEmpty ? product.imageUrls.first : '';
    final isNetworkImage = imagePath.startsWith('http');

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ProductDetailsScreen(product: product)),
        );
      },
      child: Stack(
        children: [
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image
                Hero(
                  tag: product.id,
                  child: AspectRatio(
                    aspectRatio: 1, 
                    child: imagePath.isEmpty
                      ? Container(color: Colors.grey[300], child: const Icon(Icons.image_not_supported))
                      : isNetworkImage 
                          ? Image.network(imagePath, fit: BoxFit.cover, errorBuilder: (_,__,___) => const Icon(Icons.error))
                          : kIsWeb
                              ? Image.network(imagePath, fit: BoxFit.cover, errorBuilder: (_,__,___) => const Icon(Icons.error))
                              : Image.file(File(imagePath), fit: BoxFit.cover, errorBuilder: (_,__,___) => const Icon(Icons.broken_image)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '৳${product.price.toStringAsFixed(0)}',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          // const Icon(Icons.favorite_border, size: 16, color: Colors.grey), // Removed for clean look
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Delete Button (Only for Owner)
          if (isOwner && onDelete != null)
            Positioned(
              top: 8,
              right: 8,
              child: GestureDetector(
                onTap: onDelete,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.delete, size: 16, color: Colors.white),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
