import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Local-only authentication & registration service (no Firebase or backend).
class DemoUser {
  const DemoUser({
    required this.name,
    required this.email,
  });

  final String name;
  final String email;
}

class DemoAuthResult {
  const DemoAuthResult.success(this.user)
      : isSuccess = true,
        errorMessage = null;

  const DemoAuthResult.failure(this.errorMessage)
      : isSuccess = false,
        user = null;

  final bool isSuccess;
  final DemoUser? user;
  final String? errorMessage;
}

class DemoAuthService {
  DemoAuthService._();

  static final DemoAuthService instance = DemoAuthService._();

  static const String demoEmail = 'demo@readybox.app';
  static const String demoPassword = 'readybox123';
  static const String demoName = 'ReadyBox Demo';
  static const String _storageKey = 'readybox_registered_users';

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final Map<String, ({String name, String password})> _accounts = {
    demoEmail: (name: demoName, password: demoPassword),
  };

  DemoUser? _currentUser;
  DemoUser? get currentUser => _currentUser;

  /// Validates full name presence and minimum length.
  static String? validateName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please enter your name';
    if (trimmed.length < 2) return 'Name must be at least 2 characters';
    return null;
  }

  /// Validates email format for login, signup, and password reset forms.
  static String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please enter your email';
    if (!_emailPattern.hasMatch(trimmed)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  /// Validates password presence and minimum length.
  static String? validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Please enter your password';
    if (password.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  /// Loads any previously registered users from local SharedPreferences.
  Future<void> loadSavedAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return;

    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    for (final entry in decoded.entries) {
      final data = entry.value as Map<String, dynamic>;
      _accounts[entry.key] = (
        name: data['name'] as String,
        password: data['password'] as String,
      );
    }
  }

  /// Authenticates against the demo account or any locally saved account.
  DemoAuthResult authenticate({
    required String email,
    required String password,
  }) {
    final normalizedEmail = email.trim().toLowerCase();
    final record = _accounts[normalizedEmail];

    if (record == null || record.password != password) {
      return const DemoAuthResult.failure(
        'Invalid email or password. Use demo@readybox.app / readybox123.',
      );
    }

    final user = DemoUser(name: record.name, email: normalizedEmail);
    _currentUser = user;
    return DemoAuthResult.success(user);
  }

  /// Registers a new user and persists their details locally.
  Future<DemoAuthResult> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final trimmedName = name.trim();

    if (_accounts.containsKey(normalizedEmail)) {
      return const DemoAuthResult.failure(
        'An account with this email already exists.',
      );
    }

    _accounts[normalizedEmail] = (name: trimmedName, password: password);
    await _persistAccounts();

    return DemoAuthResult.success(
      DemoUser(name: trimmedName, email: normalizedEmail),
    );
  }

  Future<void> _persistAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    final payload = <String, Map<String, String>>{};
    for (final entry in _accounts.entries) {
      if (entry.key == demoEmail) continue;
      payload[entry.key] = {
        'name': entry.value.name,
        'password': entry.value.password,
      };
    }
    await prefs.setString(_storageKey, jsonEncode(payload));
  }

  /// Clears the active session.
  void logout() {
    _currentUser = null;
  }

  /// Resets in-memory registered accounts back to demo-only (useful in tests).
  void resetForTesting() {
    _currentUser = null;
    _accounts
      ..clear()
      ..[demoEmail] = (name: demoName, password: demoPassword);
  }
}
