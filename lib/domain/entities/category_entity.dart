// lib/domain/entities/category_entity.dart
class CategoryEntity {
  final String id;
  final String name;
  final String icon;  // Stocké en String (nom de l'icône ou code)
  final String color; // Stocké en String Hexadécimal (ex: "#FF5733")

  CategoryEntity({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
  });
}