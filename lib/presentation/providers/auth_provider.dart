import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../data/repositories/user_repository_impl.dart';
import '../../domain/entities/user_entity.dart';

final userRepositoryProvider = Provider((ref) => UserRepositoryImpl());

/// Ce provider stocke l'utilisateur actuellement connecté.
/// S'il est 'null', cela signifie que l'utilisateur est déconnecté.
final authProvider = StateNotifierProvider<AuthNotifier, UserEntity?>((ref) {
  return AuthNotifier(ref.watch(userRepositoryProvider));
});

class AuthNotifier extends StateNotifier<UserEntity?> {
  final UserRepositoryImpl _repository;

  AuthNotifier(this._repository) : super(null);

  Future<String?> login(String email, String password) async {
    try {
      final user = await _repository.login(email, password);
      if (user == null) {
        return 'Email ou mot de passe incorrect';
      }
      state = user;
      return null; // Succès
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> register(String name, String email, String password) async {
    try {
      final user = UserEntity(
        id: const Uuid().v4(),
        name: name,
        email: email,
        password: password,
      );
      await _repository.register(user);
      state = user;
      return null; // Succès
    } catch (e) {
      return e.toString();
    }
  }

  void logout() {
    state = null;
  }
}