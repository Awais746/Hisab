import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import '../../data/datasources/database_helper.dart';
import '../../core/constants/app_constants.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserState {
  final String? username;
  final String? imagePath;

  const UserState({this.username, this.imagePath});

  UserState copyWith({String? username, String? imagePath}) {
    return UserState(
      username: username ?? this.username,
      imagePath: imagePath ?? this.imagePath,
    );
  }
}

class UserNotifier extends StateNotifier<UserState> {
  final SharedPreferences prefs;

  UserNotifier(this.prefs) : super(const UserState()) {
    _loadUser();
  }

  Future<void> _loadUser() async {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser != null) {
      final db = await DatabaseHelper.instance.database;
      final maps = await db.query(
        AppConstants.tableUserProfile,
        where: 'userId = ?',
        whereArgs: [firebaseUser.uid],
      );

      if (maps.isNotEmpty) {
        state = UserState(
          username: maps.first['username'] as String?,
          imagePath: maps.first['imagePath'] as String?,
        );
        return;
      }
    }
    // Fallback or if no profile in DB yet
    final username = prefs.getString('username');
    final imagePath = prefs.getString('user_image');
    state = UserState(username: username, imagePath: imagePath);
  }

  Future<void> setUser(String name, String? imagePath) async {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser != null) {
      final db = await DatabaseHelper.instance.database;
      await db.insert(
        AppConstants.tableUserProfile,
        {'userId': firebaseUser.uid, 'username': name, 'imagePath': imagePath},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await prefs.setString('username', name);
    if (imagePath != null) {
      await prefs.setString('user_image', imagePath);
    } else {
      await prefs.remove('user_image');
    }
    state = UserState(username: name, imagePath: imagePath);
  }

  Future<void> clearUser() async {
    await prefs.remove('username');
    await prefs.remove('user_image');
    state = const UserState();
  }
}

// We will override this in main.dart
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError();
});

final userProvider = StateNotifierProvider<UserNotifier, UserState>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return UserNotifier(prefs);
});
