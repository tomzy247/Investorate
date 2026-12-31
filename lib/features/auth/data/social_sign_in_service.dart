import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../../core/auth/oauth_config.dart';
import '../../../core/network/api_exception.dart';

class GoogleSignInResult {
  const GoogleSignInResult({required this.idToken});
  final String idToken;
}

class AppleSignInResult {
  const AppleSignInResult({
    required this.identityToken,
    required this.authorizationCode,
    required this.rawNonce,
    this.givenName,
    this.familyName,
  });

  final String identityToken;
  final String authorizationCode;
  final String rawNonce;
  final String? givenName;
  final String? familyName;
}

class SocialSignInService {
  bool _googleInitialized = false;

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    await GoogleSignIn.instance.initialize(
      serverClientId: OAuthConfig.googleConfigured
          ? OAuthConfig.googleServerClientId
          : null,
    );
    _googleInitialized = true;
  }

  Future<GoogleSignInResult> signInWithGoogle() async {
    if (kIsWeb) {
      throw ApiException(
        'Google Sign-In on web is not set up in this build.',
      );
    }
    await _ensureGoogleInitialized();
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
    try {
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw ApiException(
          OAuthConfig.googleConfigured
              ? 'Could not get a Google ID token.'
              : 'Add GOOGLE_SERVER_CLIENT_ID (web client) via --dart-define to enable Google Sign-In.',
        );
      }
      return GoogleSignInResult(idToken: idToken);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw ApiException('Google sign-in was cancelled.');
      }
      throw ApiException(e.toString());
    }
  }

  Future<AppleSignInResult> signInWithApple() async {
    if (kIsWeb || (!Platform.isIOS && !Platform.isMacOS)) {
      throw ApiException(
        'Sign in with Apple is only available on Apple devices.',
      );
    }
    final available = await SignInWithApple.isAvailable();
    if (!available) {
      throw ApiException('Sign in with Apple is not available on this device.');
    }
    final rawNonce = _generateNonce();
    final hashedNonce = sha256.convert(utf8.encode(rawNonce)).toString();
    final credential = await SignInWithApple.getAppleIDCredential(
      scopes: const [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
      nonce: hashedNonce,
    );
    final identityToken = credential.identityToken;
    final code = credential.authorizationCode;
    if (identityToken == null ||
        identityToken.isEmpty ||
        code.isEmpty) {
      throw ApiException('Apple did not return the tokens needed to sign in.');
    }
    return AppleSignInResult(
      identityToken: identityToken,
      authorizationCode: code,
      rawNonce: rawNonce,
      givenName: credential.givenName,
      familyName: credential.familyName,
    );
  }

  String _generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(
      length,
      (_) => charset[random.nextInt(charset.length)],
    ).join();
  }
}