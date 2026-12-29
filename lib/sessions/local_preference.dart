// Dart imports:
import 'dart:convert';

// Package imports:
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import 'package:konstruct/src/profile/model/profile_model.dart';

class LocalPreference {
  static String? _refresh;
  static String? _isMakerInternal;
  static String? _contractorName;
  static String? _access;
  static bool? _isLogin;
  static bool? _isSafetyOfficer;
  static bool? _hasAccess;
  static bool? _isClient;
  static bool? _isManager;
  static bool? _superAdmin;
  static String? _loginDate;
  static String? _userName;
  static String? _email;
  static String? _mobileNo;
  static int? _userID;
  static int? _org;
  static String? _profileImage;
  static const String _selectedProject = 'selected_project';
  static String? _role;
  static const String selectedLanguageKey = 'selected_language';

  static setLogin(bool value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('checkLogin', value);
  }

  static Future<bool> checkLogin() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    _isLogin = pref.getBool('checkLogin') ?? false;
    return _isLogin!;
  }

  static setSafetyOfficer(bool value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_safetyOfficer', value);
  }

  static Future<bool> checkSafetyOfficer() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    _isSafetyOfficer = pref.getBool('is_safetyOfficer') ?? false;
    return _isSafetyOfficer!;
  }

  static setIsMakerInternal(String value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('is_maker_internal', value);
  }

  static Future<String> getIsMakerInternal() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    _isMakerInternal = pref.getString('is_maker_internal') ?? "";
    return _isMakerInternal!;
  }

  static setContractorName(String value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('contractor_name', value);
  }

  static Future<String> getContractorName() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    _contractorName = pref.getString('contractor_name') ?? "";
    return _contractorName!;
  }

  static Future<void> setSelectedLanguage(String value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(selectedLanguageKey, value);
  }

  static Future<String> getSelectedLanguage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(selectedLanguageKey) ?? 'english';
  }

  static setHasAccess(bool value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_access', value);
  }

  static Future<bool> getHasAccess() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    _hasAccess = pref.getBool('has_access') ?? false;
    return _hasAccess!;
  }

  static setIsClient(bool value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_client', value);
  }

  static Future<bool> getIsClient() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    _isClient = pref.getBool('is_client') ?? false;
    return _isClient!;
  }

  static setIsManager(bool value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_manager', value);
  }

  static Future<bool> getIsManager() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    _isManager = pref.getBool('is_manager') ?? false;
    return _isManager!;
  }

  static setSuperAdmin(bool value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('superadmin', value);
  }

  static Future<bool> getSuperAdmin() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    _superAdmin = pref.getBool('superadmin') ?? false;
    return _superAdmin!;
  }

  static setRefreshToken(String value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('refresh', value);
  }

  static Future<String> getRefreshToken() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    _refresh = pref.getString('refresh') ?? "";
    return _refresh!;
  }

  static setLoginDate(String value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString("date", value);
  }

  static Future<String> getLoginDate() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    _loginDate = pref.getString('date') ?? "";
    return _loginDate!;
  }

  static setAccessToken(String value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('access', value);
  }

  static Future<String> getAccessToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    _access = prefs.getString('access') ?? "";
    return _access!;
  }

  static setUserID(int value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt('user_id', value);
  }

  static Future<int> getUserID() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    _userID = prefs.getInt('user_id') ?? 0;
    return _userID!;
  }

  static setOrg(int value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt('org', value);
  }

  static Future<int> getOrg() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    _org = prefs.getInt('org') ?? 0;
    return _org!;
  }

  static setUserName(String value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('username', value);
  }

  static Future<String> getUserName() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    _userName = prefs.getString('username') ?? "";
    return _userName!;
  }

  static setEmail(String value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('email', value);
  }

  static Future<String> getEmail() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    _email = prefs.getString('email') ?? "";
    return _email!;
  }

  // Single role storage (for selected role)
  static setRole(String value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('role', value);
  }

  static Future<String> getRole() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    _role = prefs.getString('role') ?? "";
    return _role!;
  }

  static setMobile(String value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('phone_number', value);
  }

  static Future<String> getMobile() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    _mobileNo = prefs.getString('phone_number') ?? "";
    return _mobileNo!;
  }

  static setProfileImage(String value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_image', value);
  }

  static Future<String> getProfileImage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    _profileImage = prefs.getString('profile_image') ?? "";
    return _profileImage!;
  }

  static Future<void> setSelectedProject(Accesses value) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(value.toJson());
    await prefs.setString(_selectedProject, jsonString);
  }

  static Future<Accesses?> getSelectedProject() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_selectedProject);
    if (jsonString == null) return null;
    return Accesses.fromJson(jsonDecode(jsonString));
  }

  static clearPreferences() async {
    try {
      await FirebaseMessaging.instance.deleteToken();
    } catch (_) {}
    SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.remove('token');
    await preferences.clear();
  }

  // Access list storage
  static const String accessList = 'accesses';

  static Future<void> setAccessList(String value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString(accessList, value);
  }

  static Future<List<Accesses>?> getAccessList() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (prefs.getString(accessList) != null) {
      final res = jsonDecode(prefs.getString(accessList) ?? '');
      final result = List<Accesses>.from(res.map((x) => Accesses.fromJson(x)));
      return result;
    } else {
      return null;
    }
  }

  // Roles list storage - FIXED KEY
  static const String rolesListKey =
      'roles_list'; // ✅ Changed from 'role' to 'roles_list'

  static Future<void> setRoleList(String value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(rolesListKey, value);
  }

  static Future<List<String>?> getRoleList() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? stored = prefs.getString(rolesListKey);
      if (stored != null && stored.isNotEmpty) {
        final List<dynamic> res = jsonDecode(stored);
        return List<String>.from(res);
      } else {
        return null;
      }
    } catch (e) {
      print("Error parsing roles list: $e");
      return null;
    }
  }

  // Helper method to clear roles list if needed
  static Future<void> clearRoleList() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(rolesListKey);
  }

  static const String _pendingNotificationKey = 'pending_notification_data';

  static Future<void> savePendingNotification(Map<String, dynamic> data) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_pendingNotificationKey, jsonEncode(data));
    } catch (_) {}
  }

  static Future<Map<String, dynamic>?> getPendingNotification() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? raw = prefs.getString(_pendingNotificationKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        } else if (decoded is Map) {
          return Map<String, dynamic>.from(decoded);
        }
      }
    } catch (_) {}
    return null;
  }

  static Future<void> clearPendingNotification() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.remove(_pendingNotificationKey);
    } catch (_) {}
  }
}
