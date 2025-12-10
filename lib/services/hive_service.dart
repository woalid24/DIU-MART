import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import '../models/product_model.dart';
import '../models/chat_model.dart';

class HiveService {
  static const String boxProducts = 'products';
  static const String boxChats = 'chats';

  // Initialize Hive (Call this in main.dart)
  static Future<void> initHive() async {
    await Hive.initFlutter();
    
    // Register Adapters
    Hive.registerAdapter(ProductModelAdapter());
    Hive.registerAdapter(ChatModelAdapter());
    
    // Open Boxes
    await Hive.openBox<ProductModel>(boxProducts);
    await Hive.openBox<ChatModel>(boxChats);
  }

  // --- PRODUCTS ---

  Future<void> addProduct(ProductModel product, File? imageFile) async {
    final box = Hive.box<ProductModel>(boxProducts);
    
    String savedImagePath = '';
    
    if (imageFile != null) {
      if (kIsWeb) {
        // Web: Image handling is different (Data URL or IndexedDB blob). 
        // For simplicity in this "path_provider" demo, we might store the path if it's a blob url 
        // OR we just fail gracefully. kIsWeb check added for safety.
        // Assuming this is primarily for Mobile/Desktop as requested.
        savedImagePath = imageFile.path;
      } else {
        // Mobile/Desktop: Copy file to App Documents Directory
        final appDir = await getApplicationDocumentsDirectory();
        final fileName = '${DateTime.now().millisecondsSinceEpoch}_${imageFile.uri.pathSegments.last}';
        final savedImage = await imageFile.copy('${appDir.path}/$fileName');
        savedImagePath = savedImage.path;
      }
    }

    // Create a new product instance with the LOCAL path
    final newProduct = ProductModel(
      id: product.id,
      sellerId: product.sellerId,
      title: product.title,
      price: product.price,
      description: product.description,
      category: product.category,
      imageUrls: [savedImagePath], // Storing LOCAL path here
      createdAt: product.createdAt,
      isSold: product.isSold,
    );

    await box.put(newProduct.id, newProduct);
  }

  List<ProductModel> getAllProducts() {
    final box = Hive.box<ProductModel>(boxProducts);
    return box.values.toList().reversed.toList(); // Newest first
  }

  Future<void> deleteProduct(String id) async {
    final box = Hive.box<ProductModel>(boxProducts);
    await box.delete(id);
  }

  // Demo Data Helper
  Future<void> addDemoProducts(List<ProductModel> products) async {
    final box = Hive.box<ProductModel>(boxProducts);
    for (var product in products) {
       await box.put(product.id, product);
    }
  }

  // --- CHATS ---

  Future<void> sendMessage(ChatModel chat) async {
    final box = Hive.box<ChatModel>(boxChats);
    await box.put(chat.id, chat);
  }

  List<ChatModel> getChatsForProduct(String productId) {
    final box = Hive.box<ChatModel>(boxChats);
    return box.values.where((c) => c.productId == productId).toList();
  }
}
