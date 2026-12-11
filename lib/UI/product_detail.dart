import 'package:drift/drift.dart' as drift; // Para usar drift.Value(...) al crear MoviesCompanion.
import 'package:flutter/material.dart'; // Widgets básicos de Flutter.

import 'package:my_progress/models/product.dart'; // Modelo Movie.
import 'package:my_progress/utils/database.dart'; // Base de datos Drift.


class ProductDetail extends StatefulWidget {
  final Product product;
  final AppDatabase db;
  const ProductDetail({super.key, required this.product, required this.db});

  @override
  State<ProductDetail> createState() => _ProductDetailState();
}

class _ProductDetailState extends State<ProductDetail> {

  late bool _favorite;

  @override
  void initState() {
    super.initState();
    _favorite = widget.product.isFavorite;

    _checkFavorite();
  }

  Future<void> _checkFavorite() async {
    if (widget.product.id == null) return;

    final bool fav = await widget.db.isProductFavorite(widget.product.id!);

    if (!mounted) return;

    setState(() {
      _favorite = fav;
      widget.product.isFavorite = fav;
    });
  }

  //Esto es del DB
  ProductsDbCompanion _toCompanion(Product product) {
    return ProductsDbCompanion(
      id: drift.Value(product.id!),
      title: drift.Value(product.title ?? ''),
      category: drift.Value(product.category ?? ''),
      price: drift.Value(product.price ?? 0),
      stock: drift.Value(product.stock ?? 0),
      description: drift.Value(product.description ?? ''),
      thumbnail: drift.Value(product.thumbnail ?? ''),
      //Especial para el compuesto
      tags: drift.Value((product.tags ?? const[]).join(',')),
      isFavorite: const drift.Value(true),
    );
  }

  Future<void> _toggleFavorite() async {
    if (widget.product.id == null) return;

    if (_favorite) {
      await widget.db.deleteProductById(widget.product.id!);
    } else {
      await widget.db.insertProduct(_toCompanion(widget.product));
    }

    if (!mounted) return;
    setState(() {
      _favorite = !_favorite;
      widget.product.isFavorite = _favorite;
    });
  }
  // Abre el diálogo encapsulado y guarda el nuevo título en Drift si aplica.
  Future<void> _editInformation() async {
    if (widget.product.id == null) return;

    /*
    Por si me piden solo cambiar un aspecto
      final String? newTitle = await showDialog<String>(
      context: context,
      builder: (dialogContext) =>
          _EditTitleDialog(initialTitle: widget.product.title ?? ''),
    );
    * */

    // Delega el ciclo de vida del TextEditingController a _EditTitleDialog.
    final Map<String,dynamic>? result = await showDialog(
      context: context,
      builder: (dialogContext) =>
          _EditInformation(
            initialTitle: widget.product.title ?? '',
            initialDescription: widget.product.description ?? '',
            initialTags: (widget.product.tags ?? const[]).join(',') ,
          ),
    );

    if (result == null) return;

    // Extrae ambos valores del Map devuelto por el diálogo.
    final String newTitle = result['title'] ?? '';
    final String newDescription = result['description'] ?? '';
    final String newTags = result['tags'] ?? '';

    if (_favorite) {
      // Envía título y descripción actualizados a Drift.
      await widget.db.updateProductInfo(
        widget.product.id!,
        newTitle,
        newDescription,
        newTags,

      );
    }
    if (!mounted) return;

    // Actualiza ambos campos en la vista de detalle. AQUI CAMBIO TAMBIEN
    setState(() {
      widget.product.title = newTitle;
      widget.product.description = newDescription;
      widget.product.tags = newTags.split(',').map((e) => e.trim()).toList();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Producto Actualizado')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final url = widget.product.thumbnail ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.product.title ?? 'Detalle'),
        actions: [
          IconButton(
            icon: Icon(
              Icons.favorite,
              color: _favorite ? Colors.red : Colors.grey,
            ),
            onPressed: _toggleFavorite,
          ),
        ],
      ),
      //Aqui cerramos AppBar
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            //aqui es donde llamo al url
            if (widget.product.thumbnail != null)
              Center(
                child: Image.network(
                  url,
                  height: 260,
                  fit: BoxFit.cover,
                  // por si hay algun error me devuelv el icono generico de movie
                  errorBuilder: (_, __, ___) => const Icon(
                      Icons.production_quantity_limits,
                      size: 120),
                ),
              ),
            const SizedBox(height: 16),
            Text(
              widget.product.title ?? '',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text('Descripcion del producto: ${widget.product.description ?? ''}'),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _editInformation,
              icon: const Icon(Icons.edit),
              label: const Text('Editar título'),
            ),
          ],
        ),
      ),
    );
  }
}


// Widget propio para que el TextEditingController nazca y muera junto con el diálogo.
class _EditInformation extends StatefulWidget {
  //Aqui se pone las variablees que se van a actualizar en el apartado de favoritos
  // y que se presentaran solo ahi donde en el API ahi se mantiene
  final String initialTitle;
  final String initialDescription;
  final String initialTags;

  const _EditInformation({required this.initialTitle, required this.initialDescription,required this.initialTags});

  @override
  State<_EditInformation> createState() => _EditTitleDialogState();
}

class _EditTitleDialogState extends State<_EditInformation> {
  late final TextEditingController _controller;
  //el TextEditingController ya viene pre dado
  late final TextEditingController _descriptionController;

  late final TextEditingController _tagsController;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialTitle);
    // Inicializa el controlador de descripción con el valor actual.
    _descriptionController = TextEditingController(text: widget.initialDescription);

    _tagsController = TextEditingController(text: widget.initialTags);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Editar producto'),
      // Usa Column para apilar los TextField de título y descripción.
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _controller,
            decoration: const InputDecoration(hintText: 'Nuevo título'),
          ),
          // Espacio entre ambos campos de texto.
          const SizedBox(height: 12),
          // Segundo campo para editar la descripción.
          TextField(
            controller: _descriptionController,
            decoration: const InputDecoration(hintText: 'Nueva descripción'),
            maxLines: 2,
          ),

          const SizedBox(height: 12),
          TextField(
            //aqui tener cuidado
            controller: _tagsController,
            decoration: const InputDecoration(hintText: 'Nuevo tags'),
            maxLines: 2,
          ),


        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          // Devuelve ambos textos limpios en un Map al cerrar el diálogo.
          onPressed: () => Navigator.pop(context, {
            'title': _controller.text.trim(),
            'description': _descriptionController.text.trim(),
            'tags': _tagsController.text.trim(),
          }),
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}