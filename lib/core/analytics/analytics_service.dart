class AnalyticsService {
  void logEvent(String name, {Map<String, dynamic>? params}) {
    final payload = params == null || params.isEmpty ? '' : ' ${params.toString()}';
    // TODO: wire up a real analytics SDK (Firebase, Segment, etc.).
    // ignore: avoid_print
    print('[Analytics] $name$payload');
  }
}
