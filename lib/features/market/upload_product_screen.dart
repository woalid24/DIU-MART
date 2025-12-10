import 'dart:io';
import 'package:flutter/foundation.dart'; // For kIsWeb
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart'; // Added
import '../../services/hive_service.dart'; // Added
import '../../services/auth_service.dart';
import '../../models/product_model.dart';

class UploadProductScreen extends StatefulWidget {
  const UploadProductScreen({super.key});

  @override
  State<UploadProductScreen> createState() => _UploadProductScreenState();
}

class _UploadProductScreenState extends State<UploadProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _priceController = TextEditingController();
  final _descController = TextEditingController();
  
  String _selectedCategory = 'Books';
  final List<String> _categories = ['Books', 'Gadgets', 'Furniture', 'Bikes', 'Others'];
  
  File? _selectedImage; // Single image for MVP as requested
  bool _isUploading = false;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  Future<void> _uploadProduct() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select an image')));
      return;
    }

    setState(() => _isUploading = true);

    final scaffold = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final hiveService = Provider.of<HiveService>(context, listen: false);
      final user = authService.firebaseUser;
      
      if (user == null) throw Exception("User not logged in");

      // Create Product Model
      final product = ProductModel(
        id: const Uuid().v4(), // Generate Local ID
        sellerId: user.uid,
        title: _titleController.text.trim(),
        price: double.parse(_priceController.text.trim()),
        description: _descController.text.trim(),
        category: _selectedCategory,
        imageUrls: [], // Logic inside service adds the path
        createdAt: DateTime.now(), 
      );

      // Save to Hive (Service handles image copy)
      await hiveService.addProduct(product, _selectedImage);

      if (mounted) {
        navigator.pop();
        scaffold.showSnackBar(const SnackBar(content: Text('Product Listed Locally!')));
      }
    } catch (e) {
      if (mounted) {
        scaffold.showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sell Item')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Image Picker
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey),
                  ),
                  child: _selectedImage == null
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo, size: 50, color: Colors.grey),
                          Text('Tap to Add Photo'),
                        ],
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: kIsWeb
                            ? Image.network(_selectedImage!.path, fit: BoxFit.cover)
                            : Image.file(_selectedImage!, fit: BoxFit.cover),
                      ),
                ),
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (v) => v!.isEmpty ? 'Enter title' : null,
              ),
              const SizedBox(height: 16),
              
              Row(
                children: [
                   Expanded(
                     child: TextFormField(
                      controller: _priceController,
                      decoration: const InputDecoration(labelText: 'Price (BDT)', prefixText: '৳'),
                      keyboardType: TextInputType.number,
                      validator: (v) => v!.isEmpty ? 'Enter price' : null,
                  ),
                   ),
                   const SizedBox(width: 16),
                   Expanded(
                     child: DropdownButtonFormField<String>(
                       value: _selectedCategory,
                       decoration: const InputDecoration(labelText: 'Category'),
                       items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                       onChanged: (val) => setState(() => _selectedCategory = val!),
                     ),
                   ),
                ],
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 4,
                validator: (v) => v!.isEmpty ? 'Enter description' : null,
              ),
              const SizedBox(height: 24),
              
              ElevatedButton(
                onPressed: _isUploading ? null : _uploadProduct,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                ),
                child: _isUploading 
                   ? const CircularProgressIndicator(color: Colors.white) 
                   : const Text('List Item'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
