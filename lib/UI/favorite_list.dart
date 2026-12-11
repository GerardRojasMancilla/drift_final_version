import 'package:flutter/material.dart';

import 'package:my_progress/UI/product_detail.dart';

import 'package:my_progress/models/product.dart';

import 'package:my_progress/utils/database.dart';

class FavoriteList extends StatefulWidget {
  //Solo de estas varibles viene lo que es el widget
  final AppDatabase db;
  const FavoriteList({super.key, required this.db});

  @override
  State<FavoriteList> createState() => _FavoriteListState();
}

class _FavoriteListState extends State<FavoriteList> {
  List<Product> _favorites = [];
  bool _loading = true;
  @override
  void initState(){
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final List<Product> favs = await widget.db.getListProducts();
    if (!mounted) return;
    setState(() {
      _favorites = favs;
      _loading = false;
    });
  }

  Future<void> _removeFavorite(int index)async{
    final Product product = _favorites[index];

    if (product.id != null) {
      await widget.db.deleteProductById(product.id!);
    }

    if(!mounted) return;

    setState((){
      _favorites.removeAt(index);
    });


    //Esto es opcional y extra
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${product.title ?? 'Producto'} eliminado de favoritos')),
    );
  }

  @override
  Widget build(BuildContext context) {
    // [AQUI SE AGREGA 1/3] Calcula la suma del precio de todos los favoritos antes de retornar la UI.
    double total = 0;
    for (final item in _favorites) {
      total += item.price ?? 0;
    }

    if(_loading){
      return const Center(child: CircularProgressIndicator());
    }

    if(_favorites.isEmpty){
      return const Center(child: Text('No hay productos favoritos'));
    }

    // no se puede poner una variable usando un widget afuer de una instacia
    // ya que me dara error si hago eso
    //final String url = widget.product.thumbnail ?? '';


    return Column(
      children: [
        Text('Total: \$${total.toStringAsFixed(2)}'),
        Expanded(
          child: ListView.builder(
              itemCount: _favorites.length,
              itemBuilder: (context, index) {
                final Product product = _favorites[index];
                final String url = product.thumbnail ?? '';
                //Aqui es donde se hace el swipe para borrar un elemento de favoritos
                return Dismissible(
                  //Todo esto es propio del Dismissible
                    key: ValueKey(product.id ?? index),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      color: Colors.red,
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    //Cuando el usuario termina de deslizar y supera el umbral de eliminación:
                    onDismissed: (_) => _removeFavorite(index),
                    child: Card(
                        child: ListTile(
                            leading: url.isNotEmpty ?
                            Image.network(
                              url,
                              width: 50,
                              height: 75,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(Icons.production_quantity_limits),
                            ): const Icon(Icons.production_quantity_limits),
                            //Aqui se aumenta para que se vea datos
                            //Ademas estos son del ListTile osea predefinidos
                            title: Text(product.title ?? ''),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  product.description ?? '',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text('Precio: \$${product.price ?? 0} | Stock: ${product.stock ?? 0}'),
                                Text('Cat: ${product.category ?? ''}'),
                                Text('Tags: ${(product.tags ?? []).join(', ')}'),
                              ],
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ProductDetail(product: product, db: widget.db),
                                ),
                              ).then((_) => _loadFavorites());

                            }

                        )
                    )
                );
              }
          ),
        ),
      ],
    );

  }
}
