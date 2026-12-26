class AnalyticsEvent {
  const AnalyticsEvent({
    required this.name,
    required this.tab,
    this.position,
    this.properties = const {},
  });

  final String name;
  final String tab;
  final int? position;
  final Map<String, Object?> properties;
}

class AppAnalytics {
  final List<AnalyticsEvent> events = [];

  void track(
    String name, {
    required String tab,
    int? position,
    Map<String, Object?> properties = const {},
  }) {
    events.add(
      AnalyticsEvent(
        name: name,
        tab: tab,
        position: position,
        properties: properties,
      ),
    );
  }
}
