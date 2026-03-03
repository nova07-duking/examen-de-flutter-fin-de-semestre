// lib/domain/entities/user_entity.dart
class UserEntity {
  final String id;
  final String name;
  final String email;
  final String password;
  final String currency;

  UserEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    this.currency = "FCFA",
  });
}