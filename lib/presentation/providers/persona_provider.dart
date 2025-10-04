import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/access/mobile_access_control.dart';
export '../../core/access/mobile_access_control.dart';
import '../../core/analytics/analytics_service.dart';
import '../../core/di/injection.dart';
import '../../domain/entities/user.dart';
import 'auth_provider.dart';

final mobilePersonaProvider = Provider<MobilePersona>((ref) {
  final authState = ref.watch(authProvider);
  final User? user = authState.user;
  if (user == null) {
    return MobilePersona.unsupported;
  }
  final persona = MobileAccessControl.classify(user);
  getIt<AnalyticsService>().logEvent(
    'persona_detected',
    params: {'persona': persona.name},
  );
  return persona;
});

final mobileAccessAllowedProvider = Provider<bool>((ref) {
  final authState = ref.watch(authProvider);
  final user = authState.user;
  if (user == null) {
    return false;
  }
  return MobileAccessControl.isAllowed(user);
});
