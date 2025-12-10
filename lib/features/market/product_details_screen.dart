import 'dart:io';
import 'package:flutter/foundation.dart'; // Added
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/product_model.dart';
import '../../services/auth_service.dart';
// import '../../services/database_service.dart'; // Removed
import '../chat/chat_room_screen.dart';

class ProductDetailsScreen extends StatelessWidget {
  final ProductModel product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final imagePath = product.imageUrls.isNotEmpty ? product.imageUrls.first : '';
    final isNetworkImage = imagePath.startsWith('http');

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const BackButton(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite_border, color: Colors.white),
            onPressed: () {},
          )
        ],
      ),
      body: Column(
        children: [
          // Image Header
          Expanded(
            flex: 4,
            child: Stack(
              children: [
                 Hero(
                  tag: product.id,
                  child: Container(
                    width: double.infinity,
                    child: imagePath.isEmpty 
                       ? Container(color: Colors.grey) 
                       : isNetworkImage
                          ? Image.network(imagePath, fit: BoxFit.cover)
                          : kIsWeb
                              ? Image.network(imagePath, fit: BoxFit.cover)
                              : Image.file(File(imagePath), fit: BoxFit.cover),
                  ),
                ),
                // Gradient overlay
                Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    height: 100,
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.black54, Colors.transparent], 
                          begin: Alignment.bottomCenter, 
                          end: Alignment.topCenter
                        )
                      ),
                    ),
                ),
              ],
            ),
          ),
          
          // Details Body
          Expanded(
            flex: 5,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          product.title,
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Text(
                        '৳${product.price.toStringAsFixed(0)}',
                        style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.bold
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Chip(label: Text(product.category)),
                  const SizedBox(height: 16),
                  
                  // Seller Info
                  Row(
                    children: [
                      const CircleAvatar(child: Icon(Icons.person)),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Seller Name', style: TextStyle(fontWeight: FontWeight.bold)),
                          Text('Student ID: ...', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                        ],
                      ),
                      const Spacer(),
                      IconButton(icon: const Icon(Icons.message), onPressed: () {}),
                    ],
                  ),
                  const Divider(height: 32),
                  
                  const Text('Description', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Text(
                        product.description,
                        style: TextStyle(color: Colors.grey[700], height: 1.5),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(blurRadius: 10, color: Colors.black12)]),
        child: SafeArea(
          child: ElevatedButton.icon(
            onPressed: () async {
                final authService = Provider.of<AuthService>(context, listen: false);
                final myUser = authService.firebaseUser;
                
                if (myUser == null) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please login to chat')));
                  return;
                }
                
                if (myUser.uid == product.sellerId) {
                   ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('You cannot chat with yourself')));
                   return;
                }

                // Chat local navigation - passing productId as chatId for simplicity in local demo or generating a unique combo string
                final chatId = '${myUser.uid}_${product.sellerId}'; 
                
                if (context.mounted) {
                  Navigator.push(
                    context, 
                    MaterialPageRoute(
                      builder: (_) => ChatRoomScreen(
                        chatId: chatId, 
                        otherUserId: product.sellerId,
                        otherUserName: 'Seller', 
                      )
                    )
                  );
                }
            },
            icon: const Icon(Icons.chat_bubble_outline),
            label: const Text('Chat with Seller (Local)'),
          ),
        ),
      ),
    );
  }
}
