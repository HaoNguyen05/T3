import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService extends ChangeNotifier {
  final _client = Supabase.instance.client;
  User? _user;

  AuthService() {
    _user = _client.auth.currentUser;
    _client.auth.onAuthStateChange.listen((e) {
      _user = e.session?.user ?? _client.auth.currentUser;
      notifyListeners();
    });
  }

  User? get user => _user;
  String? get userId => _user?.id;
  bool get isAuthenticated => _user != null;

  Future<void> signUp(String email, String password, {String? name}) async {
    final res = await _client.auth.signUp(email: email, password: password);
    if (res.user == null) throw Exception('Sign up failed');
    try {
      await _client.from('users').insert({
        'id': res.user!.id,
        'email': email,
        'name': name ?? '',
      });
    } catch (e) {
      if (kDebugMode) print('create profile error: $e');
    }
  }

  Future<void> signIn(String email, String password) async {
    final res =
        await _client.auth.signInWithPassword(email: email, password: password);
    if (res.session == null) throw Exception('Login failed');
    _user = res.session!.user;
    notifyListeners();
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
    _user = null;
    notifyListeners();
  }
}
