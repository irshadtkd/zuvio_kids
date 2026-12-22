import 'package:shared_preferences/shared_preferences.dart';
import 'package:zuvio_kids/core/constants/common_keys.dart';
import 'package:zuvio_kids/core/errors/app_exception.dart';
import '../models/user_profile_model.dart';
import 'onboarding_local_datasource.dart';

/// Implementation of [OnboardingLocalDataSource] using [SharedPreferences].
/// Layer: Data
class OnboardingLocalDataSourceImpl implements OnboardingLocalDataSource {
  const OnboardingLocalDataSourceImpl([this._prefs]);

  final SharedPreferences? _prefs;

  Future<SharedPreferences> get _instance async =>
      _prefs ?? await SharedPreferences.getInstance();

  @override
  Future<UserProfileModel?> getUserProfile() async {
    try {
      final prefs = await _instance;
      final isDone = prefs.getBool(CommonKeys.prefOnboardingDone) ?? false;
      final name = prefs.getString(CommonKeys.prefUserName);
      final studentClass = prefs.getString(CommonKeys.prefUserClass) ??
          prefs.getString(CommonKeys.prefStudentLevel);
      final friendAvatar = prefs.getString(CommonKeys.prefUserFriend);

      if (!isDone || name == null || name.isEmpty) {
        return null;
      }

      return UserProfileModel(
        name: name,
        studentClass: studentClass ?? '',
        friendAvatar: friendAvatar ?? CommonKeys.defaultFriend,
        isOnboardingCompleted: isDone,
      );
    } catch (e) {
      throw CacheException(message: 'Failed to read user profile: $e');
    }
  }

  @override
  Future<void> saveUserProfile(UserProfileModel model) async {
    try {
      final prefs = await _instance;
      await prefs.setBool(
        CommonKeys.prefOnboardingDone,
        model.isOnboardingCompleted,
      );
      await prefs.setString(CommonKeys.prefUserName, model.name);
      await prefs.setString(CommonKeys.prefUserClass, model.studentClass);
      await prefs.setString(CommonKeys.prefStudentLevel, model.studentClass);
      await prefs.setString(CommonKeys.prefUserFriend, model.friendAvatar);
    } catch (e) {
      throw CacheException(message: 'Failed to save user profile: $e');
    }
  }

  @override
  Future<void> clearUserProfile() async {
    try {
      final prefs = await _instance;
      await prefs.remove(CommonKeys.prefOnboardingDone);
      await prefs.remove(CommonKeys.prefUserName);
      await prefs.remove(CommonKeys.prefUserClass);
      await prefs.remove(CommonKeys.prefStudentLevel);
      await prefs.remove(CommonKeys.prefUserFriend);
    } catch (e) {
      throw CacheException(message: 'Failed to clear user profile: $e');
    }
  }
}
