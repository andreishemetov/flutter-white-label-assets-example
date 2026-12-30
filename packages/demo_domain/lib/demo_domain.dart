import 'dart:async';

final class DemoProfile {
  const DemoProfile({
    required this.name,
    required this.email,
    required this.bio,
    this.activity = const [],
  });
  final String name;
  final String email;
  final String bio;
  final List<String> activity;
}

final class DemoPreferences {
  const DemoPreferences({
    this.notifications = true,
    this.weeklyDigest = false,
    this.darkMode = false,
  });
  final bool notifications;
  final bool weeklyDigest;
  final bool darkMode;
  DemoPreferences copyWith({bool? notifications, bool? weeklyDigest, bool? darkMode}) =>
      DemoPreferences(
        notifications: notifications ?? this.notifications,
        weeklyDigest: weeklyDigest ?? this.weeklyDigest,
        darkMode: darkMode ?? this.darkMode,
      );
}

final class DemoException implements Exception {
  const DemoException(this.message);
  final String message;
}

abstract interface class AccountRepository {
  Future<DemoProfile> signIn({required String email, required String password});
  Future<DemoProfile> loadProfile();
  Future<DemoProfile> saveProfile({required String name, required String bio});
  Future<DemoPreferences> loadPreferences();
  Future<DemoPreferences> savePreferences(DemoPreferences preferences);
  Future<void> signOut();
}

/// Fictional data, simulated latency and process-local state. No network or storage.
final class MockAccountRepository implements AccountRepository {
  MockAccountRepository({this.latency = const Duration(milliseconds: 350)});
  final Duration latency;
  static const email = 'avery@example.com';
  static const password = 'demo1234';
  bool _signedIn = false;
  DemoProfile _profile = const DemoProfile(
    name: 'Avery Lane',
    email: email,
    bio: 'Collecting small adventures and good ideas.',
  );
  DemoPreferences _preferences = const DemoPreferences();
  Future<void> _wait() => Future<void>.delayed(latency);
  void _requireSession() {
    if (!_signedIn) throw const DemoException('Please sign in to continue.');
  }

  @override
  Future<DemoProfile> signIn({required String email, required String password}) async {
    await _wait();
    if (email.trim().toLowerCase() != MockAccountRepository.email ||
        password != MockAccountRepository.password) {
      throw const DemoException('That combination did not match. Try the demo account below.');
    }
    _signedIn = true;
    return _profile;
  }

  @override
  Future<DemoProfile> loadProfile() async {
    await _wait();
    _requireSession();
    return _profile;
  }

  @override
  Future<DemoProfile> saveProfile({required String name, required String bio}) async {
    await _wait();
    _requireSession();
    final clean = name.trim();
    if (clean.isEmpty || clean.length > 40) {
      throw const DemoException('Use a name between 1 and 40 characters.');
    }
    _profile = DemoProfile(
      name: clean,
      email: _profile.email,
      bio: bio.trim(),
      activity: List.unmodifiable(['Updated your profile', ..._profile.activity]),
    );
    return _profile;
  }

  @override
  Future<DemoPreferences> loadPreferences() async {
    await _wait();
    _requireSession();
    return _preferences;
  }

  @override
  Future<DemoPreferences> savePreferences(DemoPreferences preferences) async {
    await _wait();
    _requireSession();
    _preferences = preferences;
    return preferences;
  }

  @override
  Future<void> signOut() async {
    _signedIn = false;
  }
}
