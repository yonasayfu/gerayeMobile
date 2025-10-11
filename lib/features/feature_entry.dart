import 'package:flutter/material.dart';

import '../core/access/mobile_access_control.dart';
import '../domain/entities/module_access.dart';

typedef FeatureNavigator = void Function(BuildContext context);

class FeatureEntry {
  const FeatureEntry({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.personas,
    required this.requiredModules,
    required this.onTap,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Set<MobilePersona> personas;
  final Set<String> requiredModules;
  final FeatureNavigator onTap;

  bool isVisibleFor(MobilePersona persona) =>
      personas.isEmpty || personas.contains(persona);

  bool hasModuleAccess(Map<String, ModuleAccess> moduleMap) {
    if (requiredModules.isEmpty) return true;
    for (final module in requiredModules) {
      final access = moduleMap[module];
      if (access != null && access.canView) {
        return true;
      }
    }
    return false;
  }
}
