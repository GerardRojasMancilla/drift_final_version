import 'package:my_progress/models/product.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';


class HttpHelper{
  //Api base
  final String urlBase = "https://dummyjson.com/products";
  //obtener datos de la api mediante el http.response de la libreria
  Future<List<Product>> getProducts()async{
    final http.Response result = await http.get(Uri.parse(urlBase));
    if(result.statusCode == HttpStatus.ok){
      final Map<String,dynamic> jsonResponse = json.decode(result.body) as Map<String,dynamic>;

      /*
      // CASO B: Si el JSON viene directo como lista [ {...}, {...} ],
      // en lugar de las líneas de arriba usarías esto:
      final List<dynamic> productList =
        (json.decode(result.body) as List<dynamic>?) ?? [];

      return productList
        .map((item) => Product.fromJson(item as Map<String, dynamic>))
        .toList();

      * */

      //Aqui es donde entro en especifo a una parte del Json donde se almacena los datos
      final List<dynamic> productMap = (jsonResponse['products']as List<dynamic>);

      return productMap.map((item) => Product.fromJson(item as Map<String,dynamic>)).toList();

    }else{
      throw Exception('Failed to load products (${result.statusCode})');
    }
  }

  Future<List<Product>> searchProduct(String query)async{
    //por si datos vienen con espacio, quita esos espacio
    final String cleanQuery = query.trim();

    if(cleanQuery.isEmpty){
      return getProducts();
    }
    //segundo endpoint https://dummyjson.com/products/search?q=
    final Uri uri = Uri.parse('$urlBase/search?q=${Uri.encodeComponent(cleanQuery)}');
    //de parametro pasamos el uri
    final http.Response result = await http.get(uri);

    if(result.statusCode == HttpStatus.ok){
      final Map<String,dynamic> jsonResponse = json.decode(result.body) as Map<String,dynamic>;

      final List<dynamic> productMap = (jsonResponse['products'] as List<dynamic>?)??[];

      return productMap.map((item)=> Product.fromJson(item as Map<String,dynamic>)).toList();
    }else{
      throw Exception('Failed to search products (${result.statusCode})');
    }
  }
  //Esto es para categorias
  Future<List<Product>> getProductsByCategory(String category)async{
    final String cleanCategory = category.trim();
    if(cleanCategory.isEmpty){
      return getProducts();
    }
    //tecer endpoint https://dummyjson.com/products/category/<categories>
    final Uri uri = Uri.parse('$urlBase/category/${Uri.encodeComponent(cleanCategory)}');
    final http.Response result = await http.get(uri);
    if(result.statusCode == HttpStatus.ok){
      final Map<String,dynamic> jsonResponse = json.decode(result.body) as Map<String,dynamic>;

      final List<dynamic> productMap = (jsonResponse['products'] as List<dynamic>?)??[];

      return productMap.map((item)=> Product.fromJson(item as Map<String,dynamic>)).toList();
    }else{
      throw Exception('Failed to load products by category (${result.statusCode})');
    }
  }
}


/*
otros:
Si la URL de ejemplo tiene ?algo=valor,
corta justo después de ?algo= y pega ahí ${Uri.encodeComponent(tuVariable)}.

*/