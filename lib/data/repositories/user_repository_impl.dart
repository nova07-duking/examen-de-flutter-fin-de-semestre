import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/local/database_service.dart';
import '../models/user_model.dart';

class UserRepositoryImpl implements UserRepository {
  final dbService = DatabaseService.instance;

  @override
  Future<UserEntity> register(UserEntity user) async {
    final db = await dbService.database;

    // Vérifier si l'email existe déjà
    final existing = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [user.email],
    );

    if (existing.isNotEmpty) {
      throw Exception('Un compte avec cet email existe déjà');
    }

    final model = UserModel(
      id: user.id,
      name: user.name,
      email: user.email,
      password: user.password,
      currency: user.currency,
    );

    await db.insert('users', model.toMap());
    return user;
  }

  @override
  Future<UserEntity?> login(String email, String password) async {
    final db = await dbService.database;
    final result = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );

    if (result.isEmpty) return null;
    return UserModel.fromMap(result.first);
  }

  @override
  Future<UserEntity?> getUserByEmail(String email) async {
    final db = await dbService.database;
    final result = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );

    if (result.isEmpty) return null;
    return UserModel.fromMap(result.first);
  }
}
