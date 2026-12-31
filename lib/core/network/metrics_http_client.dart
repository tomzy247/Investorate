import 'package:chucker_flutter/chucker_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Shared HTTP client; wraps traffic with Chucker in debug when enabled.
http.Client createMetricsHttpClient({required bool chuckerEnabled}) {
  final base = http.Client();
  if (!chuckerEnabled) return base;
  if (kDebugMode || ChuckerFlutter.showOnRelease) {
    return ChuckerHttpClient(base);
  }
  return base;
}