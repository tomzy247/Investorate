import '../../../core/network/nairametrics_api_client.dart';
import '../../../core/storage/app_prefs.dart';

class MediaPlayInfo {
  const MediaPlayInfo({
    required this.url,
    this.positionSeconds = 0,
    this.durationSeconds,
  });

  final String url;
  final int positionSeconds;
  final int? durationSeconds;
}

class MediaApiService {
  MediaApiService(this._client, this._prefs);

  final NairametricsApiClient _client;
  final AppPrefs _prefs;

  bool get _useAuth => _prefs.accessToken != null;

  Future<MediaPlayInfo> fetchPlay(String mediaId) async {
    final json = await _client.getJson(
      '/api/v1/media/$mediaId/play',
      auth: _useAuth,
    );
    final url = json['url'] as String? ??
        json['playbackUrl'] as String? ??
        (json['sources'] is List && (json['sources'] as List).isNotEmpty
            ? ((json['sources'] as List).first as Map<String, dynamic>)['url']
                as String?
            : null) ??
        '';
    return MediaPlayInfo(
      url: url,
      positionSeconds: (json['positionSec'] as num?)?.toInt() ??
          (json['positionSeconds'] as num?)?.toInt() ??
          0,
      durationSeconds: (json['durationSec'] as num?)?.toInt() ??
          (json['durationSeconds'] as num?)?.toInt(),
    );
  }

  Future<int> fetchProgress(String mediaId) async {
    if (!_useAuth) return 0;
    try {
      final json = await _client.getJson(
        '/api/v1/media/$mediaId/progress',
        auth: true,
      );
      return (json['positionSec'] as num?)?.toInt() ??
          (json['positionSeconds'] as num?)?.toInt() ??
          0;
    } catch (_) {
      return 0;
    }
  }

  Future<void> saveProgress(
    String mediaId, {
    required int positionSec,
    int? durationSec,
  }) async {
    if (!_useAuth) return;
    await _client.putJson(
      '/api/v1/media/$mediaId/progress',
      body: {
        'positionSec': positionSec,
        if (durationSec != null) 'durationSec': durationSec,
      },
    );
  }
}