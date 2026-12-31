/// Local-only authentication service with demo credentials (no Firebase or backend).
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

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final Map<String, ({String name, String password})> _accounts = {
    demoEmail: (name: demoName, password: demoPassword),
  };

  DemoUser? _currentUser;
  DemoUser? get currentUser => _currentUser;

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

  /// Authenticates against the demo account or any locally registered account.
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

  /// Registers a local-only account for the current session.
  void register({
    required String name,
    required String email,
    required String password,
  }) {
    final normalizedEmail = email.trim().toLowerCase();
    _accounts[normalizedEmail] = (name: name.trim(), password: password);
  }

  /// Clears the active local session and resets any custom accounts if needed.
  void logout() {
    _currentUser = null;
  }
}
