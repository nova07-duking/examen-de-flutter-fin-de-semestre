import '../entities/user_entity.dart';

abstract class UserRepository {
  Future<UserEntity?> login(String email, String password);
  Future<UserEntity> register(UserEntity user);
  Future<UserEntity?> getUserByEmail(String email);
}
