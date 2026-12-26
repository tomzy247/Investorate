import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Current app path, including Flutter web hash URLs such as `/#/videos`.
String metricsCurrentPath(BuildContext context) {
  final state = GoRouter.of(context).state;
  final fragment = state.uri.fragment;
  if (fragment.startsWith('/')) {
    return fragment.split('?').first;
  }
  if (state.matchedLocation.isNotEmpty) {
    return state.matchedLocation;
  }
  return state.uri.path;
}
