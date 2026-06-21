import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

abstract class LocalAuthDataSource {
  Future<void> cacheUser(UserModel user);
  Future<UserModel?> getCachedUser();
  Future<void> clearCache();
  Future<bool> isSessionValid();
}

class LocalAuthDataSourceImpl implements LocalAuthDataSource {
  final SharedPreferences sharedPreferences;
  static const String cachedUserKey = 'CACHED_USER';
  static const String authTimestampKey = 'AUTH_TIMESTAMP';
  static const int expiryDaysCount = 10;

  LocalAuthDataSourceImpl({required this.sharedPreferences});

  @override
  Future<void> cacheUser(UserModel user) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    await sharedPreferences.setString(
      cachedUserKey,
      json.encode(user.toJson()),
    );
    await sharedPreferences.setInt(authTimestampKey, timestamp);
  }

  @override
  Future<UserModel?> getCachedUser() async {
    final jsonString = sharedPreferences.getString(cachedUserKey);
    if (jsonString != null) {
      if (await isSessionValid()) {
        return UserModel.fromFirebase(json.decode(jsonString));
      } else {
        await clearCache();
        return null;
      }
    }
    return null;
  }

  @override
  Future<void> clearCache() async {
    await sharedPreferences.remove(cachedUserKey);
    await sharedPreferences.remove(authTimestampKey);
  }

  @override
  Future<bool> isSessionValid() async {
    final timestamp = sharedPreferences.getInt(authTimestampKey);
    if (timestamp == null) return false;

    final authDate = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final now = DateTime.now();
    final difference = now.difference(authDate).inDays;

    return difference < expiryDaysCount;
  }
}
