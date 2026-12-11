class Product{
  //variables
  int? id;
  String? title;
  String? description;
  String? category;
  double? price;
  String? thumbnail;
  //Aqui como el de futbol
  int? stock;
  //Aqui esta el especial
  List<String>? tags;
  bool isFavorite;
  //constructor
  Product({this.id,this.title,this.description,this.category,this.price,this.thumbnail,this.isFavorite = false
  ,this.tags = const[],this.stock});

  //Trae desde el json

  factory Product.fromJson(Map<String,dynamic> json){
    return Product(
      id: (json['id'] as num?)?.toInt(),
      //Si json['title'] es null, no llama a .toString() y devuelve null. por eso se usa el ?.toString()
      title: json['title']?.toString(),
      description:json['description']?.toString(),
      category: json['category']?.toString(),
      price: (json['price'] as num?)?.toDouble(),
      thumbnail: json['thumbnail']?.toString(),
      //por tags
      tags: (json['tags'] as List?)?.map((element) => element.toString()).toList() ?? const[],
      isFavorite: false,
      //sumar futuro
      stock: (json['stock'] as num?)?.toInt()

    );
  }

}

