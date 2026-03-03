import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/category_repository_impl.dart';
import '../../domain/entities/category_entity.dart';

final categoryRepositoryProvider = Provider((ref) => CategoryRepositoryImpl());

final categoryListProvider = FutureProvider<List<CategoryEntity>>((ref) async {
  final repo = ref.watch(categoryRepositoryProvider);
  await repo.initDefaultCategories(); // S'assure que les bases sont là
  return repo.getAllCategories();
});