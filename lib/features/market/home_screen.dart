import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:hive_flutter/hive_flutter.dart'; // Added
import '../../services/hive_service.dart'; // Added
import '../../services/database_service.dart';
import '../../services/auth_service.dart'; // Added
import '../../models/product_model.dart';
import 'widgets/product_card.dart';
import 'upload_product_screen.dart';
import '../chat/chat_list_screen.dart'; // Added
import '../admin/admin_dashboard.dart'; // Added
import '../../services/demo_data_service.dart'; // Added for demo

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<String> categories = ['All', 'Books', 'Gadgets', 'Furniture', 'Bikes'];
  String selectedCategory = 'All';
  String searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final dbService = Provider.of<DatabaseService>(context, listen: false);
    final hiveService = Provider.of<HiveService>(context, listen: false); // Added

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Navigate to upload
           Navigator.push(context, MaterialPageRoute(builder: (_) => const UploadProductScreen()));
        },
        label: const Text('Sell Item'),
        icon: const Icon(Icons.add_a_photo),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Header & Search
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // App Bar Custom
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'DIU Mart',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      Row(
                        children: [
                           IconButton(
                            icon: const Icon(Icons.chat_bubble_outline), 
                            onPressed: () {
                               Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatListScreen()));
                            },
                          ),
                           IconButton(
                            icon: const CircleAvatar(backgroundImage: NetworkImage('https://via.placeholder.com/150')), 
                            onPressed: () {
                               final user = Provider.of<AuthService>(context, listen: false).userModel;
                               showModalBottomSheet(context: context, builder: (ctx) {
                                  return Container(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        ListTile(
                                          leading: const Icon(Icons.person),
                                          title: Text(user?.name ?? 'Profile'),
                                          subtitle: Text(user?.studentId ?? ''),
                                        ),
                                        if (user?.isAdmin == true)
                                          ListTile(
                                            leading: const Icon(Icons.admin_panel_settings, color: Colors.red),
                                            title: const Text('Admin Dashboard'),
                                            onTap: () {
                                              Navigator.pop(ctx);
                                              Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminDashboard()));
                                            },
                                          ),
                                        ListTile(
                                          leading: const Icon(Icons.logout),
                                          title: const Text('Logout'),
                                          onTap: () {
                                            Navigator.pop(ctx);
                                            Provider.of<AuthService>(context, listen: false).signOut();
                                          },
                                        ),
                                        ListTile(
                                          leading: const Icon(Icons.cloud_upload_outlined, color: Colors.blue),
                                          title: const Text('Load Demo Data (Testing)'),
                                          onTap: () async {
                                            Navigator.pop(ctx);
                                            final scaffold = ScaffoldMessenger.of(context);
                                            await DemoDataService().seedDemoData();
                                            scaffold.showSnackBar(const SnackBar(content: Text('Demo Data Added! Pull to refresh.')));
                                            setState(() {}); // Refresh home
                                          },
                                        ),
                                      ],
                                      ),
                                    );
                                 });
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _searchController,
                    onChanged: (val) => setState(() => searchQuery = val),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: 'Search campus items...',
                      suffixIcon: const Icon(Icons.filter_list),
                    ),
                  ),
                ],
              ),
            ),
            
            // Categories
            SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final cat = categories[index];
                  final isSelected = selectedCategory == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: isSelected,
                      onSelected: (bool selected) {
                        setState(() {
                          selectedCategory = cat;
                        });
                      },
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.black,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      selectedColor: Theme.of(context).primaryColor,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            
            // Product Grid
            Expanded(
              child: ValueListenableBuilder(
                valueListenable: Hive.box<ProductModel>('products').listenable(),
                builder: (context, Box<ProductModel> box, _) {
                  final allProducts = box.values.toList().reversed.toList();
                  
                  if (allProducts.isEmpty) {
                    return const Center(child: Text("No items listed locally"));
                  }
                  
                  // Filter logic
                  final products = allProducts.where((p) {
                    final matchesCategory = selectedCategory == 'All' || p.category == selectedCategory;
                    final matchesSearch = p.title.toLowerCase().contains(searchQuery.toLowerCase());
                    return matchesCategory && matchesSearch;
                  }).toList();

                  if (products.isEmpty) {
                     return const Center(child: Text("No items match your search"));
                  }

                  return MasonryGridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    padding: const EdgeInsets.all(16),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      return ProductCard(
                        product: products[index],
                        onDelete: () async {
                           // Simple delete confirmation
                           await hiveService.deleteProduct(products[index].id);
                        },
                      )
                      .animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
