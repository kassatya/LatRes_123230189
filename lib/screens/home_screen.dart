import 'package:flutter/material.dart';
import '../providers/auth_provider.dart';
import '../widgets/menu_card.dart';
import 'list_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _username = '';

  @override
  void initState() {
    super.initState();
    _loadUsername();
  }

  Future<void> _loadUsername() async {
    final name = await AuthProvider.getCurrentUser();
    if (mounted) setState(() => _username = name);
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Logout'),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await AuthProvider.logout();
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  void _navigateTo(String type) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ListScreen(type: type)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text('Hai, $_username!'),
        backgroundColor: const Color(0xFF1A1A2E),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: _logout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Banner
          Container(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            decoration: const BoxDecoration(
              color: Color(0xFF1A1A2E),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(28),
                bottomRight: Radius.circular(28),
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Spaceflight News',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Pilih kategori yang ingin kamu jelajahi',
                  style: TextStyle(color: Colors.white60, fontSize: 13),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Menu Cards
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 16),
              children: [
                MenuCard(
                  title: 'News',
                  description:
                      'Get an overview of the latest SpaceFlight news, from various sources. Easily link your users to the right websites.',
                  icon: Icons.newspaper,
                  color: const Color(0xFF2196F3),
                  onTap: () => _navigateTo('News'),
                ),
                MenuCard(
                  title: 'Blog',
                  description:
                      'Blogs often provide a more detailed overview of launches and missions. A must-have for the serious spaceflight enthusiast.',
                  icon: Icons.article_outlined,
                  color: const Color(0xFF9C27B0),
                  onTap: () => _navigateTo('Blog'),
                ),
                MenuCard(
                  title: 'Report',
                  description:
                      'Space stations and other missions often publish their data. With SNAPI, you can include it in your app!',
                  icon: Icons.bar_chart,
                  color: const Color(0xFF4CAF50),
                  onTap: () => _navigateTo('Report'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
