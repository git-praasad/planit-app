import 'package:flutter/material.dart';
import '../models/user_model.dart';

class UserProvider extends ChangeNotifier {
  AppUser _user = const AppUser(name: 'Guest', email: '');

  AppUser get user => _user;
  bool get isSignedIn => _user.email.isNotEmpty;

  void signIn(String name, String email) {
    _user = AppUser(name: name, email: email);
    notifyListeners();
  }

  void signOut() {
    _user = const AppUser(name: 'Guest', email: '');
    notifyListeners();
  }

  void updateUser({String? name, String? email}) {
    _user = AppUser(
      name: name ?? _user.name,
      email: email ?? _user.email,
    );
    notifyListeners();
  }
}
