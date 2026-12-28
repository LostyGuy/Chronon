import 'package:chronon/v1/Shared/l10n/lang.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:chronon/v1/AppSub/data/schedule_models.dart';
import 'package:chronon/v1/AppSub/data/schedule_repository.dart';
import 'package:chronon/v1/AppSub/l10n/app_l10n.dart';

class AppState extends ChangeNotifier {
  AppState({ScheduleRepository? repository})
      : _repository = repository ?? MockScheduleRepository();

  AppLocale _locale = AppLocale.pl;
  ThemeMode _themeMode = ThemeMode.dark;
  bool _isDemo = false;
  UserRole _role = UserRole.moderator;
  String _activeGroupId = 'pp-inf-4';
  String _selectedSubgroup = 'Wszystkie';
  bool _pushEnabled = true;
  bool _emailEnabled = false;
  ScheduleRepository _repository;

  AppLocale get locale => isPolish ? AppLocale.pl : AppLocale.en;
  AppStrings get strings => AppStrings(locale);
  ThemeMode get themeMode => _themeMode;
  bool get isDemo => _isDemo;
  UserRole get role => _role;
  String get activeGroupId => _activeGroupId;
  String get selectedSubgroup => _selectedSubgroup;
  bool get pushEnabled => _pushEnabled;
  bool get emailEnabled => _emailEnabled;
  ScheduleRepository get repository => _repository;

  bool get isAuthenticated {
    if (_isDemo) return true;
    try {
      return Supabase.instance.client.auth.currentSession != null;
    } catch (_) {
      return false;
    }
  }

  String get userEmail {
    if (_isDemo) return 'demo@chronon.com.pl';
    try {
      return Supabase.instance.client.auth.currentUser?.email ??
          'student@chronon.com.pl';
    } catch (_) {
      return 'student@chronon.com.pl';
    }
  }

  void toggleLocale() {
    _locale = _locale == AppLocale.pl ? AppLocale.en : AppLocale.pl;
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }

  void enterDemoMode() {
    _isDemo = true;
    _role = UserRole.moderator;
    _repository = MockScheduleRepository();
    notifyListeners();
  }

  Future<void> signOut() async {
    _isDemo = false;
    try {
      await Supabase.instance.client.auth.signOut();
    } catch (_) {}
    notifyListeners();
  }

  void setActiveGroup(String groupId) {
    _activeGroupId = groupId;
    _selectedSubgroup = 'Wszystkie';
    notifyListeners();
  }

  void setSelectedSubgroup(String subgroup) {
    _selectedSubgroup = subgroup;
    notifyListeners();
  }

  void setRole(UserRole role) {
    _role = role;
    notifyListeners();
  }

  void setPushEnabled(bool value) {
    _pushEnabled = value;
    notifyListeners();
  }

  void setEmailEnabled(bool value) {
    _emailEnabled = value;
    notifyListeners();
  }
}
