import 'package:uuid/uuid.dart';
import '../../services/hive_service.dart';
import '../models/product_model.dart';
// import 'package:cloud_firestore/cloud_firestore.dart'; // Removed

class DemoDataService {
  // final FirebaseFirestore _db = FirebaseFirestore.instance; // Removed

  Future<void> seedDemoData() async {
     // 1. Create Demo Products only (Users are Auth handled)
     // We use HiveService directly or accesses the box
     
     final products = [
      ProductModel(
        id: const Uuid().v4(), 
        sellerId: 'demo_user_1', 
        title: 'Flutter Book for Beginners', 
        price: 350, 
        description: 'Used only for one semester. In good condition.',
        category: 'Books', 
        imageUrls: ['https://picsum.photos/id/24/400/400'], 
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      ProductModel(
        id: const Uuid().v4(), 
        sellerId: 'demo_user_2', 
        title: 'Scientific Calculator fx-991ES', 
        price: 1200, 
        description: 'Original Casio calculator. Box included.',
        category: 'Gadgets', 
        imageUrls: ['https://picsum.photos/id/180/400/400'], 
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
      ProductModel(
        id: const Uuid().v4(), 
        sellerId: 'demo_user_1', 
        title: 'Wooden Study Table', 
        price: 1500, 
        description: 'Small study table, perfect for hostel room.',
        category: 'Furniture', 
        imageUrls: ['https://picsum.photos/id/20/400/400'], 
        createdAt: DateTime.now().subtract(const Duration(hours: 4)),
      ),
    ];

    final fakeImageFile = null; // Demo data uses URLs, not files
    
    // We can't use HiveService.addProduct easily because it expects a File for non-web
    // But our ProductModel supports URLs. So we just put directly to Box.
    
    final hiveService = HiveService();
    // Assuming Hive is already open from main
    await hiveService.addDemoProducts(products); // We need to add this method or just access box
  }
}
