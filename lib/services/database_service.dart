import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/product_model.dart';
import '../models/chat_model.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --- User Operations ---
  Future<void> createUser(UserModel user) async {
    await _db.collection('users').doc(user.id).set(user.toMap());
  }

  Future<UserModel?> getUser(String uid) async {
    DocumentSnapshot doc = await _db.collection('users').doc(uid).get();
    if (doc.exists) {
      return UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    }
    return null;
  }

  // --- Product Operations ---
  Future<void> uploadProduct(ProductModel product) async {
    // Note: Creating a new doc ID if not provided, usually we let Firestore generate it
    DocumentReference ref = _db.collection('products').doc();
    // Assuming we want to use the generated ID, we might need to update the model or just save with that ID
    // For simplicity, let's say the ProductModel passed in might not have the ID yet if it's new.
    // Adjusting logic:
    
    await ref.set({
      ...product.toMap(),
      'createdAt': FieldValue.serverTimestamp(), // Ensure server timestamp
    });
  }
  
  Stream<List<ProductModel>> getProducts() {
    return _db.collection('products')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) {
        return snapshot.docs.map((doc) => ProductModel.fromMap(doc.data(), doc.id)).toList();
      });
  }

  // --- Chat Operations ---
    Stream<List<ChatModel>> getChats(String userId) {
    return _db.collection('chats')
      .where('participants', arrayContains: userId)
      .orderBy('timestamp', descending: true)
      .snapshots()
      .map((snapshot) {
        return snapshot.docs.map((doc) => ChatModel.fromMap(doc.data(), doc.id)).toList();
      });
  }
  
  Future<void> sendMessage(String chatId, String message, String senderId) async {
      await _db.collection('chats').doc(chatId).collection('messages').add({
          'senderId': senderId,
          'text': message,
          'timestamp': FieldValue.serverTimestamp(),
      });
      
      // Update last message
      await _db.collection('chats').doc(chatId).update({
          'lastMessage': message,
          'timestamp': FieldValue.serverTimestamp(),
      });
  }

  Future<String> createChat(String userId, String otherUserId) async {
    // Check if chat exists
    final query = await _db.collection('chats')
      .where('participants', arrayContains: userId)
      .get();
      
    for (var doc in query.docs) {
      List<dynamic> users = doc['participants'];
      if (users.contains(otherUserId)) {
        return doc.id;
      }
    }
    
    // Create new chat
    final docRef = await _db.collection('chats').add({
      'participants': [userId, otherUserId],
      'lastMessage': '',
      'timestamp': FieldValue.serverTimestamp(),
    });
    return docRef.id;
  }
}

