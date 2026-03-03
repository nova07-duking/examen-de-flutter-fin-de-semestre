import 'package:sqflite/sqflite.dart';

import '../../domain/entities/category_entity.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/local/database_service.dart';
import '../models/category_model.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  final dbService = DatabaseService.instance;

  @override
  Future<List<CategoryEntity>> getAllCategories() async {
    final db = await dbService.database;
    final result = await db.query('categories');
    return result.map((map) => CategoryModel.fromMap(map)).toList();
  }

  @override
  Future<void> initDefaultCategories() async {
    final db = await dbService.database;
    // Vérifier si la table est vide
    final count = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM categories'));

    if (count == 0) {
      final defaults = [
        CategoryEntity(id: '1', name: 'Alimentation', icon: 'fastfood', color: '#FF9800'),
        CategoryEntity(id: '2', name: 'Transport', icon: 'directions_car', color: '#2196F3'),
        CategoryEntity(id: '3', name: 'Loisirs', icon: 'videogame_asset', color: '#E91E63'),
        CategoryEntity(id: '4', name: 'Salaire', icon: 'payments', color: '#4CAF50'),
      ];

      for (var cat in defaults) {
        await db.insert('categories', CategoryModel(
            id: cat.id, name: cat.name, icon: cat.icon, color: cat.color
        ).toMap());
      }
    }
  }

  @override
  Future<void> addCategory(CategoryEntity category) async {
    final db = await dbService.database;
    final model = CategoryModel(id: category.id, name: category.name, icon: category.icon, color: category.color);
    await db.insert('categories', model.toMap());
  }
}