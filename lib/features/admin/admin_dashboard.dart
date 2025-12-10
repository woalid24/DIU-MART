import 'package:flutter/material.dart';
import '../../services/demo_data_service.dart'; // Import


class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _AdminOptionCard(
            icon: Icons.delete_forever,
            title: 'Delete Illegal Post',
            color: Colors.red,
            onTap: () {
              // Navigate to a list of posts with delete option
            },
          ),
          const SizedBox(height: 16),
          _AdminOptionCard(
            icon: Icons.block,
            title: 'Ban User',
            color: Colors.orange,
            onTap: () {
               // Navigate to user list
            },
          ),
          const SizedBox(height: 16),
           _AdminOptionCard(
            icon: Icons.upload_file,
            title: 'Load Demo Data (Debug)',
            color: Colors.blue,
            onTap: () async {
               final scaffold = ScaffoldMessenger.of(context);
               await DemoDataService().seedDemoData();
               scaffold.showSnackBar(const SnackBar(content: Text('Demo Data Added! Refresh Home.')));
            },
          ),
        ],
      ),
    );
  }
}

class _AdminOptionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  const _AdminOptionCard({required this.icon, required this.title, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: ListTile(
        leading: Icon(icon, color: color, size: 32),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      ),
    );
  }
}
