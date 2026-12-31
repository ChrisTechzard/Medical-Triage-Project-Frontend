import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../mock/mock_store.dart';
import '../../models/user.dart';

final mockStoreProvider = ChangeNotifierProvider<MockStore>((ref) => MockStore());

final currentUserProvider = Provider<AppUser?>((ref) {
  final store = ref.watch(mockStoreProvider);
  return store.currentUser;
});

class AuthController {
  final Ref ref;
  AuthController(this.ref);

  Future<String?> login(String email, String password) async {
    // Simulate small network delay for realism.
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final user = ref.read(mockStoreProvider).login(email, password);
    if (user == null) return 'Invalid email or password. Use a demo account (see hint below).';
    return null;
  }

  void logout() {
    ref.read(mockStoreProvider).logout();
  }
}

final authControllerProvider = Provider<AuthController>((ref) => AuthController(ref));
