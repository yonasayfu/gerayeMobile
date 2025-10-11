import '../../domain/entities/user.dart';

enum MobilePersona { superAdmin, executive, doctor, nurse, staff, patient, unsupported }

class MobileAccessControl {
  static const _explicitDoctorRoles = {'doctor'};
  static const _explicitNurseRoles = {'nurse'};
  static const _explicitPatientRoles = {'patient'};

  static MobilePersona classify(User user) {
    final roles = user.roles.map((role) => role.toLowerCase()).toSet();
    final moduleKeys = user.modules.map((module) => module.key).toSet();
    final staffPosition = user.staff?.position?.toLowerCase();

    if (roles.contains('super-admin')) {
      return MobilePersona.superAdmin;
    }

    if (_isExecutive(roles)) {
      return MobilePersona.executive;
    }

    // Infer from staff position when role is generic (e.g., 'staff')
    if (staffPosition != null && staffPosition.isNotEmpty) {
      if (staffPosition.contains('doctor')) {
        return MobilePersona.doctor;
      }
      if (staffPosition.contains('nurse')) {
        return MobilePersona.nurse;
      }
    }

    if (roles.any(_explicitDoctorRoles.contains)) {
      return MobilePersona.doctor;
    }

    if (roles.any(_explicitNurseRoles.contains)) {
      return MobilePersona.nurse;
    }

    if (roles.any(_explicitPatientRoles.contains)) {
      return MobilePersona.patient;
    }

    if (roles.contains('staff')) {
      if (_hasClinicalAccess(moduleKeys, user.permissions)) {
        return MobilePersona.nurse;
      }
      return MobilePersona.staff;
    }

    if (_hasClinicalAccess(moduleKeys, user.permissions)) {
      return MobilePersona.doctor;
    }

    if (_looksLikeExecutive(moduleKeys)) {
      return MobilePersona.executive;
    }

    if (_looksLikeStaff(moduleKeys)) {
      return MobilePersona.staff;
    }

    if (_looksLikePatient(moduleKeys, user.permissions)) {
      return MobilePersona.patient;
    }

    return MobilePersona.unsupported;
  }

  static bool isAllowed(User user) => classify(user) != MobilePersona.unsupported;

  static bool _hasClinicalAccess(Set<String> moduleKeys, List<String> permissions) {
    if (moduleKeys.contains('clinical') || moduleKeys.contains('tasking')) {
      return true;
    }

    return permissions.any((permission) =>
        permission.startsWith('view visit services') ||
        permission.startsWith('create visit services') ||
        permission.contains('prescription') ||
        permission.contains('lab results'));
  }

  static bool _looksLikePatient(Set<String> moduleKeys, List<String> permissions) {
    final adminModules = {
      'dashboards',
      'staff-ops',
      'inventory',
      'marketing',
      'financial',
      'system',
      'events',
    };

    if (moduleKeys.any(adminModules.contains)) {
      return false;
    }

    final hasCommunications = moduleKeys.contains('communication') ||
        permissions.any((perm) => perm.contains('messages'));

    final hasSelfPermissions = permissions.any(
      (perm) => perm.contains('my ') || perm.contains('patients/me'),
    );

    return hasCommunications || hasSelfPermissions;
  }

  static bool _isExecutive(Set<String> roles) {
    return roles.contains('ceo') || roles.contains('coo') || roles.contains('admin');
  }

  static bool _looksLikeExecutive(Set<String> moduleKeys) {
    const execModules = {
      'dashboards',
      'marketing',
      'financial',
      'partnerships',
      'insurance',
      'events',
    };
    return moduleKeys.any(execModules.contains);
  }

  static bool _looksLikeStaff(Set<String> moduleKeys) {
    const staffModules = {
      'staff-ops',
      'inventory',
      'tasking',
      'services',
      'communication',
    };
    return moduleKeys.any(staffModules.contains);
  }
}
