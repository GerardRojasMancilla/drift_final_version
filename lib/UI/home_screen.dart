import 'package:flutter/material.dart';
import 'package:my_progress/UI/category_screen.dart';
import 'package:my_progress/UI/favorite_list.dart';
import 'package:my_progress/UI/product_list.dart';
import 'package:my_progress/utils/database.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AppDatabase _db = AppDatabase();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Imagen/ícono de branding inicial
              const Icon(
                Icons.store_mall_directory_outlined,
                size: 110,
                color: Colors.deepPurple,
              ),
              const SizedBox(height: 16),
              const Text(
                'Store of Products',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 28),
              ElevatedButton.icon(
                icon: const Icon(Icons.store),
                label: const Text('Productos'),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => Scaffold(
                      appBar: AppBar(title: const Text('Productos')),
                      body: ProductList(db: _db),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                icon: const Icon(Icons.category),
                label: const Text('Categorías'),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CategorySearchScreen(db: _db),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                icon: const Icon(Icons.favorite),
                label: const Text('Favoritos'),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => Scaffold(
                      appBar: AppBar(title: const Text('Favoritos')),
                      body: FavoriteList(db: _db),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}