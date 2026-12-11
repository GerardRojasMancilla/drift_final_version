import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:my_progress/models/product.dart';


//Esto poner para que sepa q aqui aplcir el .g

part 'database.g.dart';

class ProductsDb extends Table{
  //primer () configura la columna.
  //segundo () "termina" la construcción de la columna y la hace obligatoria por defecto.
  IntColumn get id => integer()();
  TextColumn get title => text()();
  TextColumn get description => text()();
  TextColumn get category => text()();
  //para double RealColumn get price => real()();
  RealColumn get price => real()();
  TextColumn get thumbnail => text()();
  //Gracias a esto la persistencia solo se dara en los favoritos
  BoolColumn get isFavorite => boolean().withDefault(const Constant(true))();
  //como solo ser sql no afecta que este compuesto
  TextColumn get tags => text()();
  IntColumn get stock => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

LazyDatabase openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'db.sqlite'));

    return NativeDatabase(file);
  });
}

@DriftDatabase(tables: [ProductsDb])


class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(openConnection());

  @override
//Solo se cambia si agrego una tabla o valor en la tabla
  int get schemaVersion => 5;

  //A partir de aqui ejecutar dart run build_runner build --delete-conflicting-outputs
  Future<List<Product>> getListProducts() async{

    final rows = await select(productsDb).get();
    return rows.map( (row)=>Product(
      id: row.id,
      title: row.title,
      description: row.description,
      category: row.category,
      price: row.price,
      thumbnail: row.thumbnail,
      stock: row.stock,
      //Esta asi pq este es el compuesto
      tags: row.tags.isEmpty ? const [] : row.tags.split(','),
      isFavorite: row.isFavorite,
    )
    ).toList();

  }

  Future<int> insertProduct(ProductsDbCompanion productCompanion) async{
    return await into(productsDb).insertOnConflictUpdate(productCompanion);
  }

  Future<int> deleteProductById(int productsId)async{
    return await (delete(productsDb)..where((tbl)=> tbl.id.equals(productsId))).go();
  }

  Future<bool> isProductFavorite(int productId) async{
    final row = await(
        select(productsDb)..where(
                (tbl)=>tbl.id.equals(productId)
        )
    ).getSingleOrNull();

    return row != null;
  }

  Future<int> updateProductInfo(
      int productId,
      String newTitle,
      String newDescription,
      String newTag,
      ) async {
    return await (update(productsDb)..where((tbl) => tbl.id.equals(productId)))
        .write(
      ProductsDbCompanion(
        title: Value(newTitle),
        description: Value(newDescription),
        //Conjutno del tag
        tags: Value(newTag),
      ),
    );
  }


}

