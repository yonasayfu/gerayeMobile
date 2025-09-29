import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/module_access.dart';
import 'auth_provider.dart';

final moduleAccessProvider = Provider<List<ModuleAccess>>((ref) {
  final authState = ref.watch(authProvider);
  return authState.user?.modules ?? const [];
});

ModuleAccess? findModule(WidgetRef ref, String key) {
  final modules = ref.watch(moduleAccessProvider);
  for (final module in modules) {
    if (module.key == key) {
      return module;
    }
  }
  return null;
}
