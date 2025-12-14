class UserSession {
  static final UserSession _instance = UserSession._internal();
  factory UserSession() => _instance;
  UserSession._internal();

  // Minimal placeholder: file-based real session can be added later
  String? userId;
  String? userName;
}
