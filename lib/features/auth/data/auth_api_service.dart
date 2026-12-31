import '../../../core/network/api_exception.dart';
import '../../../core/network/nairametrics_api_client.dart';
import '../../../core/storage/app_prefs.dart';
import '../../news/data/news_api_mapper.dart';

class EmailCodeSent {
  const EmailCodeSent({
    required this.expiresInSeconds,
    required this.resendAfterSeconds,
  });

  final int expiresInSeconds;
  final int resendAfterSeconds;
}

class MeProfile {
  const MeProfile({
    required this.email,
    required this.displayName,
    required this.categoryLabels,
    required this.needsCategoryStep,
  });

  final String? email;
  final String? displayName;
  final List<String> categoryLabels;
  final bool needsCategoryStep;
}

class AuthApiService {
  AuthApiService(this._client, this._prefs);

  final NairametricsApiClient _client;
  final AppPrefs _prefs;

  Future<EmailCodeSent> startEmail(String email) async {
    final json = await _client.postJson(
      '/api/v1/auth/email/start',
      body: {'email': email.trim()},
    );
    return EmailCodeSent(
      expiresInSeconds: (json['expiresInSeconds'] as num?)?.toInt() ?? 600,
      resendAfterSeconds: (json['resendAfterSeconds'] as num?)?.toInt() ?? 60,
    );
  }

  Future<MeProfile> verifyEmail(String email, String code) async {
    final json = await _client.postJson(
      '/api/v1/auth/email/verify',
      body: {
        'email': email.trim(),
        'code': code.trim(),
        'device': _client.devicePayload(),
      },
    );
    if (json['challengeToken'] != null) {
      throw ApiException(
        'Two-step verification is required for this account.',
        code: 'MFA_REQUIRED',
      );
    }
    await _client.saveAuthTokens(json);
    return fetchMe();
  }

  Future<MeProfile> fetchMe() async {
    final json = await _client.getJson('/api/v1/me', auth: true);
    final categories = <String>[];
    final cats = json['categories'];
    if (cats is List) {
      for (final c in cats) {
        if (c is String) {
          categories.add(categoryLabelFromSlug(c));
        } else if (c is Map<String, dynamic>) {
          final name = c['name'] as String?;
          if (name != null) {
            categories.add(name);
          } else {
            final slug = c['slug'] as String?;
            if (slug != null) categories.add(categoryLabelFromSlug(slug));
          }
        }
      }
    }
    final email = json['email'] as String?;
    return MeProfile(
      email: email,
      displayName: json['displayName'] as String? ?? json['name'] as String?,
      categoryLabels: categories,
      needsCategoryStep: json['needsCategoryStep'] as bool? ??
          json['showCategoryStep'] as bool? ??
          categories.isEmpty,
    );
  }

  Future<void> setCategories(List<String> labels) async {
    final slugs = labels.map((l) => l.toLowerCase()).toList();
    await _client.putJson(
      '/api/v1/me/categories',
      body: {'categories': slugs},
    );
  }

  Future<void> signOut() async {
    final refresh = _prefs.refreshToken;
    if (refresh != null) {
      try {
        await _client.postJson(
          '/api/v1/auth/logout',
          body: {'refreshToken': refresh},
        );
      } catch (_) {}
    }
    await _prefs.clearTokens();
  }

  Future<void> deleteAccount() async {
    await _client.delete('/api/v1/me');
    await _prefs.clearTokens();
  }

  Future<MeProfile> signInWithGoogle(String idToken) async {
    final json = await _client.postJson(
      '/api/v1/auth/google',
      body: {
        'idToken': idToken,
        'device': _client.devicePayload(),
      },
    );
    if (json['challengeToken'] != null) {
      throw ApiException(
        'Two-step verification is required for this account.',
        code: 'MFA_REQUIRED',
      );
    }
    await _client.saveAuthTokens(json);
    return fetchMe();
  }

  Future<MeProfile> signInWithApple({
    required String identityToken,
    required String authorizationCode,
    required String nonce,
    String? givenName,
    String? familyName,
  }) async {
    final json = await _client.postJson(
      '/api/v1/auth/apple',
      body: {
        'identityToken': identityToken,
        'authorizationCode': authorizationCode,
        'nonce': nonce,
        'device': _client.devicePayload(),
        if (givenName != null && givenName.isNotEmpty) 'givenName': givenName,
        if (familyName != null && familyName.isNotEmpty)
          'familyName': familyName,
      },
    );
    if (json['challengeToken'] != null) {
      throw ApiException(
        'Two-step verification is required for this account.',
        code: 'MFA_REQUIRED',
      );
    }
    await _client.saveAuthTokens(json);
    return fetchMe();
  }

  Future<bool> restoreSessionFromStoredTokens() async {
    if (_prefs.accessToken == null) return false;
    try {
      await fetchMe();
      return true;
    } catch (_) {
      return false;
    }
  }
}