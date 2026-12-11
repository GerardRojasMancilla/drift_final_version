import 'package:flutter/material.dart';
import 'package:my_progress/UI/product_detail.dart';
import 'package:my_progress/models/product.dart';
import 'package:my_progress/utils/database.dart';
import 'package:my_progress/utils/http_helper.dart';

class CategorySearchScreen extends StatefulWidget {
  final AppDatabase db;
  const CategorySearchScreen({super.key, required this.db});

  @override
  State<CategorySearchScreen> createState() => _CategorySearchScreenState();
}

class _CategorySearchScreenState extends State<CategorySearchScreen> {
  final HttpHelper _helper = HttpHelper();

  // Categorías comunes de DummyJSON; ajústalas si tu examen pide otras.
  final List<String> _categories = const [
    'smartphones',
    'laptops',
    'fragrances',
    'skincare',
    'groceries',
    'home-decoration',
  ];

  String? _selectedCategory;
  List<Product> _products = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _selectedCategory = _categories.first;
    _searchByCategory();
  }

  Future<void> _searchByCategory() async {
    if (_selectedCategory == null) return;
    setState(() => _loading = true);
    final items = await _helper.getProductsByCategory(_selectedCategory!);
    if (!mounted) return;
    setState(() {
      _products = items;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buscar por categoría')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'Categoría',
                      border: OutlineInputBorder(),
                    ),
                    items: _categories
                        .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                        .toList(),
                    onChanged: (value) {
                      setState(() => _selectedCategory = value);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _searchByCategory,
                  child: const Text('Buscar'),
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _products.isEmpty
                ? const Center(child: Text('No hay productos en esta categoría'))
                : ListView.builder(
              itemCount: _products.length,
              itemBuilder: (_, i) {
                final p = _products[i];
                final url = p.thumbnail ?? '';
                return Card(
                  child: ListTile(
                    leading: url.isNotEmpty
                        ? Image.network(
                      url,
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                      const Icon(Icons.production_quantity_limits),
                    )
                        : const Icon(Icons.production_quantity_limits),
                    title: Text(p.title ?? ''),
                    subtitle: Text('\$${p.price ?? 0} | Stock: ${p.stock ?? 0}'),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProductDetail(product: p, db: widget.db),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}