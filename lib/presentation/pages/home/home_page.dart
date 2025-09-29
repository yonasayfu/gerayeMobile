import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/access/mobile_access_control.dart';
import '../../../core/router/app_router.dart';
import '../../providers/auth_provider.dart';
import '../../providers/module_provider.dart';
import '../../providers/persona_provider.dart';
import '../../../domain/entities/module_access.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final modules = ref.watch(moduleAccessProvider);
    final persona = ref.watch(mobilePersonaProvider);
    final moduleMap = {for (final module in modules) module.key: module};

    final navItems = _buildNavItems(context, persona, moduleMap, modules);

    return Scaffold(
      appBar: AppBar(
        title: Text('Hi, ${authState.user?.displayName ?? 'Guest'}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authProvider.notifier).logout(),
            tooltip: 'Sign out',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildAccessSummary(authState.user?.roles ?? const [], modules, persona),
            const SizedBox(height: 24),
            if (navItems.isEmpty)
              const _EmptyAccessNotice()
            else
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.2,
                  ),
                  itemCount: navItems.length,
                  itemBuilder: (context, index) {
                    final item = navItems[index];
                    return _ModuleCard(item: item);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<_NavigationItem> _buildNavItems(
    BuildContext context,
    MobilePersona persona,
    Map<String, ModuleAccess> moduleMap,
    List<ModuleAccess> modules,
  ) {
    switch (persona) {
      case MobilePersona.superAdmin:
        return _administratorNavItems(context, moduleMap);
      case MobilePersona.doctor:
      case MobilePersona.nurse:
        return _clinicianNavItems(context, moduleMap);
      case MobilePersona.patient:
        return _patientNavItems(context, moduleMap);
      case MobilePersona.unsupported:
        return const [];
    }
  }

  List<_NavigationItem> _administratorNavItems(
    BuildContext context,
    Map<String, ModuleAccess> moduleMap,
  ) {
    final items = <_NavigationItem>[];

    if (_canViewModule(moduleMap, 'dashboards')) {
      items.add(_NavigationItem(
        title: 'Dashboards',
        subtitle: 'KPIs and operational metrics',
        icon: Icons.dashboard,
        onTap: () => context.push(AppRoutes.dashboard),
      ));
    }

    if (_canViewModule(moduleMap, 'patients')) {
      items.add(_NavigationItem(
        title: 'Patients',
        subtitle: 'Roster and care journeys',
        icon: Icons.personal_injury,
        onTap: () => AppNavigation.toPatients(context),
      ));
    }

    if (_canViewModule(moduleMap, 'clinical')) {
      items.add(_NavigationItem(
        title: 'Visits',
        subtitle: 'Field services and check-ins',
        icon: Icons.local_hospital,
        onTap: () => AppNavigation.toVisits(context),
      ));
    }

    if (_canViewModule(moduleMap, 'staff-ops')) {
      items.add(_NavigationItem(
        title: 'Staff',
        subtitle: 'Team roster and schedules',
        icon: Icons.badge,
        onTap: () => AppNavigation.toStaff(context),
      ));
    }

    if (_canViewModule(moduleMap, 'tasking')) {
      items.add(_NavigationItem(
        title: 'Assignments',
        subtitle: 'Task delegation and follow-up',
        icon: Icons.assignment_ind,
        onTap: () => AppNavigation.toMySchedule(context),
      ));
    }

    if (_canViewModule(moduleMap, 'communication')) {
      items.addAll(_communicationItems(context));
    }

    if (_canViewModule(moduleMap, 'inventory')) {
      items.add(_NavigationItem(
        title: 'Inventory',
        subtitle: 'Supplies and logistics',
        icon: Icons.inventory_2,
        onTap: () => AppNavigation.toInventory(context),
      ));
    }

    if (_canViewModule(moduleMap, 'financial')) {
      items.add(_NavigationItem(
        title: 'Financials',
        subtitle: 'Invoices, payouts, budgets',
        icon: Icons.payments,
        onTap: () => context.push(AppRoutes.analytics),
      ));
    }

    if (_canViewModule(moduleMap, 'marketing')) {
      items.add(_NavigationItem(
        title: 'Marketing',
        subtitle: 'Campaigns and leads',
        icon: Icons.campaign,
        onTap: () => AppNavigation.toMarketing(context),
      ));
    }

    if (_canViewModule(moduleMap, 'insurance')) {
      items.add(_NavigationItem(
        title: 'Insurance',
        subtitle: 'Policies and claims',
        icon: Icons.health_and_safety,
        onTap: () => AppNavigation.toInsurance(context),
      ));
    }

    items.addAll(_profileItems(context));
    return items;
  }

  List<_NavigationItem> _clinicianNavItems(
    BuildContext context,
    Map<String, ModuleAccess> moduleMap,
  ) {
    final items = <_NavigationItem>[];

    if (_canViewModule(moduleMap, 'dashboards')) {
      items.add(_NavigationItem(
        title: 'Today\'s Overview',
        subtitle: 'Your performance metrics',
        icon: Icons.insights,
        onTap: () => context.push(AppRoutes.dashboard),
      ));
    }

    if (_canViewModule(moduleMap, 'clinical')) {
      items.add(_NavigationItem(
        title: 'My Visits',
        subtitle: 'Schedule, check-ins, notes',
        icon: Icons.event_available,
        onTap: () => AppNavigation.toVisits(context),
      ));
    }

    if (_canViewModule(moduleMap, 'patients')) {
      items.add(_NavigationItem(
        title: 'Patients',
        subtitle: 'Care plans and profiles',
        icon: Icons.people_alt,
        onTap: () => AppNavigation.toPatients(context),
      ));
    }

    if (_canViewModule(moduleMap, 'tasking')) {
      items.add(_NavigationItem(
        title: 'My Assignments',
        subtitle: 'Delegated tasks and follow-ups',
        icon: Icons.task_alt,
        onTap: () => AppNavigation.toMySchedule(context),
      ));
    }

    if (_canViewModule(moduleMap, 'communication')) {
      items.addAll(_communicationItems(context));
    }

    items.addAll(_profileItems(context));
    return items;
  }

  List<_NavigationItem> _patientNavItems(
    BuildContext context,
    Map<String, ModuleAccess> moduleMap,
  ) {
    final items = <_NavigationItem>[];

    if (_canViewModule(moduleMap, 'clinical') || _canViewModule(moduleMap, 'patients')) {
      items.add(_NavigationItem(
        title: 'My Visits',
        subtitle: 'Upcoming and past appointments',
        icon: Icons.event_note,
        onTap: () => AppNavigation.toVisits(context),
      ));
    }

    if (_canViewModule(moduleMap, 'communication')) {
      items.addAll(_communicationItems(context));
    }

    // Self-service
    items.add(_NavigationItem(
      title: 'My Documents',
      subtitle: 'Prescriptions and medical files',
      icon: Icons.description_outlined,
      onTap: () => AppNavigation.toDocuments(context),
    ));

    items.add(_NavigationItem(
      title: 'My Invoices',
      subtitle: 'Billing history and totals',
      icon: Icons.receipt_long,
      onTap: () => AppNavigation.toMyInvoices(context),
    ));

    items.addAll(_profileItems(context));
    return items;
  }

  List<_NavigationItem> _communicationItems(BuildContext context) {
    return [
      _NavigationItem(
        title: 'Messages',
        subtitle: 'Stay in touch with the care team',
        icon: Icons.message,
        onTap: () => AppNavigation.toMessages(context),
      ),
      _NavigationItem(
        title: 'Notifications',
        subtitle: 'Alerts and reminders',
        icon: Icons.notifications_active,
        onTap: () => AppNavigation.toNotifications(context),
      ),
    ];
  }

  List<_NavigationItem> _profileItems(BuildContext context) {
    return [
      _NavigationItem(
        title: 'Profile',
        subtitle: 'Manage your account',
        icon: Icons.person,
        onTap: () => context.push(AppRoutes.profile),
      ),
      _NavigationItem(
        title: 'Settings',
        subtitle: 'Personalize your experience',
        icon: Icons.settings,
        onTap: () => AppNavigation.toSettings(context),
      ),
    ];
  }

  bool _canViewModule(Map<String, ModuleAccess> moduleMap, String key) {
    final module = moduleMap[key];
    return module?.canView ?? false;
  }

  Widget _buildAccessSummary(
    List<String> roles,
    List<ModuleAccess> modules,
    MobilePersona persona,
  ) {
    final roleText = roles.isEmpty ? 'No role assigned' : roles.join(', ');
    final personaText = _personaLabel(persona);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Mobile Persona: $personaText',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(roleText),
        const SizedBox(height: 12),
        Text(
          'Enabled Modules',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        if (modules.isEmpty)
          const Text('No mobile modules assigned yet. Contact an administrator if this is unexpected.')
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: modules
                .map(
                  (module) => Chip(
                    label: Text(module.label),
                    avatar: Icon(
                      module.canFull
                          ? Icons.star
                          : module.canManage
                              ? Icons.manage_accounts
                              : Icons.visibility,
                      size: 16,
                    ),
                  ),
                )
                .toList(),
          ),
      ],
    );
  }

  String _personaLabel(MobilePersona persona) {
    switch (persona) {
      case MobilePersona.superAdmin:
        return 'Super Admin';
      case MobilePersona.doctor:
        return 'Doctor';
      case MobilePersona.nurse:
        return 'Nurse';
      case MobilePersona.patient:
        return 'Patient';
      case MobilePersona.unsupported:
        return 'Web-only Role';
    }
  }
}

class _NavigationItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _NavigationItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });
}

class _ModuleCard extends StatelessWidget {
  final _NavigationItem item;

  const _ModuleCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: item.onTap,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(item.icon, size: 32),
              const Spacer(),
              Text(
                item.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.subtitle,
                style: TextStyle(
                  fontSize: 13,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyAccessNotice extends StatelessWidget {
  const _EmptyAccessNotice();

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.lock_outline, size: 48),
            SizedBox(height: 16),
            Text(
              'No modules enabled yet',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'Contact your administrator to request access.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
