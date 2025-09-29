import 'package:equatable/equatable.dart';

class ModuleAccess extends Equatable {
  final String key;
  final String label;
  final String description;
  final String accessLevel;
  final Map<String, List<String>> actions;

  const ModuleAccess({
    required this.key,
    required this.label,
    required this.description,
    required this.accessLevel,
    this.actions = const {},
  });

  bool get canView => accessLevel == 'view' || canManage || canFull;
  bool get canManage => accessLevel == 'manage' || canFull;
  bool get canFull => accessLevel == 'full';

  List<String> actionsFor(String level) => actions[level] ?? const [];

  @override
  List<Object?> get props => [key, label, description, accessLevel, actions];

  ModuleAccess copyWith({
    String? key,
    String? label,
    String? description,
    String? accessLevel,
    Map<String, List<String>>? actions,
  }) {
    return ModuleAccess(
      key: key ?? this.key,
      label: label ?? this.label,
      description: description ?? this.description,
      accessLevel: accessLevel ?? this.accessLevel,
      actions: actions ?? this.actions,
    );
  }
}
