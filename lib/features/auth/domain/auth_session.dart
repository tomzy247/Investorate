class AuthSession {
  const AuthSession({
    required this.isSignedIn,
    required this.isGuest,
    required this.onboardingComplete,
    this.email,
    this.categories = const [],
  });

  final bool isSignedIn;
  final bool isGuest;
  final bool onboardingComplete;
  final String? email;
  final List<String> categories;

  bool get hasCategories => categories.isNotEmpty;

  AuthSession copyWith({
    bool? isSignedIn,
    bool? isGuest,
    bool? onboardingComplete,
    String? email,
    List<String>? categories,
    bool clearEmail = false,
  }) {
    return AuthSession(
      isSignedIn: isSignedIn ?? this.isSignedIn,
      isGuest: isGuest ?? this.isGuest,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
      email: clearEmail ? null : email ?? this.email,
      categories: categories ?? this.categories,
    );
  }
}
