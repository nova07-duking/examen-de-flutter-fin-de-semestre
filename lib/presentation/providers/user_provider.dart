import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/user_entity.dart';

// Ce provider gardera en mémoire l'utilisateur connecté
final currentUserProvider = StateProvider<UserEntity?>((ref) => null);