import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../storage/app_prefs.dart';
import 'api_config.dart';
import 'api_exception.dart';

class NairametricsApiClient {
  NairametricsApiClient(this._prefs, {http.Client? httpClient})
      : _http = httpClient ?? http.Client();

  final AppPrefs _prefs;
  final http.Client _http;

  Uri uri(String path, [Map<String, dynamic>? query]) {
    if (query == null || query.isEmpty) {
      return Uri.parse('$nairametricsApiBaseUrl$path');
    }
    final params = <String, dynamic>{};
    for (final entry in query.entries) {
      final value = entry.value;
      if (value is List) {
        params[entry.key] = value.map((e) => e.toString()).toList();
      } else {
        params[entry.key] = value.toString();
      }
    }
    return Uri.parse('$nairametricsApiBaseUrl$path')
        .replace(queryParameters: params);
  }

  Map<String, String> _headers({bool auth = false}) {
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'X-Device-Id': _prefs.deviceId,
      if (auth && _prefs.accessToken != null)
        'Authorization': 'Bearer ${_prefs.accessToken}',
    };
  }

  Map<String, dynamic> devicePayload() {
    return {
      'id': _prefs.deviceId,
      'platform': Platform.isIOS
          ? 'ios'
          : Platform.isAndroid
              ? 'android'
              : 'web',
      'appVersion': kAppVersionLabel,
    };
  }

  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, dynamic>? query,
    bool auth = false,
  }) async {
    return _decode(await _send(() => _http.get(uri(path, query), headers: _headers(auth: auth))));
  }

  Future<Map<String, dynamic>> postJson(
    String path, {
    Map<String, dynamic>? body,
    bool auth = false,
  }) async {
    return _decode(await _send(
      () => _http.post(
        uri(path),
        headers: _headers(auth: auth),
        body: jsonEncode(body ?? const {}),
      ),
    ));
  }

  Future<Map<String, dynamic>> putJson(
    String path, {
    required Map<String, dynamic> body,
    bool auth = true,
  }) async {
    return _decode(await _send(
      () => _http.put(
        uri(path),
        headers: _headers(auth: auth),
        body: jsonEncode(body),
      ),
    ));
  }

  Future<Map<String, dynamic>> patchJson(
    String path, {
    required Map<String, dynamic> body,
    bool auth = true,
  }) async {
    return _decode(await _send(
      () => _http.patch(
        uri(path),
        headers: _headers(auth: auth),
        body: jsonEncode(body),
      ),
    ));
  }

  Future<void> delete(
    String path, {
    bool auth = true,
  }) async {
    await _send(
      () => _http.delete(uri(path), headers: _headers(auth: auth)),
    );
  }

  Future<http.Response> _send(Future<http.Response> Function() request) async {
    var response = await request();
    if (response.statusCode == 401 && _prefs.refreshToken != null) {
      final refreshed = await _tryRefresh();
      if (refreshed) {
        response = await request();
      }
    }
    return response;
  }

  Future<void> saveAuthTokens(Map<String, dynamic> json) =>
      _persistTokens(json);

  Future<bool> _tryRefresh() async {
    final refresh = _prefs.refreshToken;
    if (refresh == null) return false;
    try {
      final response = await _http.post(
        uri('/api/v1/auth/refresh'),
        headers: _headers(),
        body: jsonEncode({'refreshToken': refresh}),
      );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        await _prefs.clearTokens();
        return false;
      }
      final map = jsonDecode(response.body) as Map<String, dynamic>;
      await _persistTokens(map);
      return true;
    } catch (_) {
      await _prefs.clearTokens();
      return false;
    }
  }

  Future<void> _persistTokens(Map<String, dynamic> json) async {
    final tokens = json['tokens'] is Map<String, dynamic>
        ? json['tokens'] as Map<String, dynamic>
        : json;
    final access = tokens['accessToken'] as String? ??
        tokens['access_token'] as String?;
    final refresh = tokens['refreshToken'] as String? ??
        tokens['refresh_token'] as String?;
    if (access != null) await _prefs.setAccessToken(access);
    if (refresh != null) await _prefs.setRefreshToken(refresh);
  }

  Map<String, dynamic> _decode(http.Response response) {
    Map<String, dynamic>? map;
    if (response.body.isNotEmpty) {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) map = decoded;
    }
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return map ?? {};
    }
    final message = map?['message'] as String? ??
        'Request failed (${response.statusCode})';
    throw ApiException(
      message,
      statusCode: response.statusCode,
      code: map?['code'] as String?,
    );
  }
}