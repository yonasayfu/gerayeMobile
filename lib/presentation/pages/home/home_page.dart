import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/access/mobile_access_control.dart';
import '../../../domain/entities/module_access.dart';
import '../../../features/feature_entry.dart';
import '../../../features/feature_registry.dart';
import '../../providers/auth_provider.dart';
import '../../providers/module_provider.dart';
import '../../providers/persona_provider.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final modules = ref.watch(moduleAccessProvider);
    final persona = ref.watch(mobilePersonaProvider);
    final moduleMap = {for (final module in modules) module.key: module};

    final featureEntries = FeatureRegistry.featuresFor(persona, moduleMap);
    final navItems = featureEntries
        .map(
          (entry) => _NavigationItem(
            title: entry.title,
            subtitle: entry.subtitle,
            icon: entry.icon,
            onTap: entry.onTap,
          ),
        )
        .toList(growable: false);
    final width = MediaQuery.of(context).size.width;
    final crossAxisCount = _resolveGridCount(width);
    final gridAspectRatio = _resolveCardAspectRatio(width);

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
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            sliver: SliverToBoxAdapter(
              child: _buildHeader(
                context,
                authState,
                persona,
                modules,
                featureEntries,
              ),
            ),
          ),
          if (navItems.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: const _EmptyAccessNotice(),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _ModuleCard(item: navItems[index]),
                  childCount: navItems.length,
                ),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: gridAspectRatio,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    AuthState authState,
    MobilePersona persona,
    List<ModuleAccess> modules,
    List<FeatureEntry> featureEntries,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final roles = authState.user?.roles ?? const [];
    final topModules = modules.take(3).toList();
    final hasMoreModules = modules.length > topModules.length;
    final quickActions = featureEntries.take(3).toList();

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.primary.withOpacity(0.92),
            colorScheme.secondary.withOpacity(0.85),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 34,
                backgroundColor: Colors.white.withOpacity(0.2),
                child: Text(
                  authState.user?.initials ?? 'GH',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome back',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white70,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      authState.user?.displayName ?? 'Guest',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _HeaderChip(
                          label: _personaLabel(persona),
                          icon: Icons.verified_user,
                        ),
                        if (roles.isEmpty)
                          const _HeaderChip(
                            label: 'No role assigned',
                            icon: Icons.info_outline,
                          )
                        else
                          ...roles.take(2).map(
                            (role) => _HeaderChip(
                              label: role,
                              icon: Icons.badge_outlined,
                            ),
                          ),
                        if (roles.length > 2)
                          _HeaderChip(
                            label: '+${roles.length - 2} more',
                            icon: Icons.more_horiz,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (quickActions.isNotEmpty) ...[
            Text(
              'Quick actions',
              style: theme.textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: quickActions
                  .map(
                    (item) => OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(color: Colors.white.withOpacity(0.6)),
                        backgroundColor: Colors.white.withOpacity(0.08),
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      ),
                      onPressed: () => item.onTap(context),
                      icon: Icon(item.icon, size: 18),
                      label: Text(item.title),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 20),
          ],
          _buildModuleOverview(theme, modules, topModules, hasMoreModules),
        ],
      ),
    );
  }

  Widget _buildModuleOverview(
    ThemeData theme,
    List<ModuleAccess> modules,
    List<ModuleAccess> topModules,
    bool hasMoreModules,
  ) {
    if (modules.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: const [
            Icon(Icons.lock_outline, color: Colors.white70),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'No mobile modules are enabled yet. Contact your administrator if this is unexpected.',
                style: TextStyle(color: Colors.white70),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Enabled modules',
          style: theme.textTheme.titleMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: topModules
              .map(
                (module) => _HeaderChip(
                  label: module.label,
                  icon: module.canFull
                      ? Icons.star
                      : module.canManage
                          ? Icons.manage_accounts
                          : Icons.visibility,
                ),
              )
              .toList(),
        ),
        if (hasMoreModules)
          Theme(
            data: theme.copyWith(
              dividerColor: Colors.white24,
              listTileTheme: const ListTileThemeData(
                iconColor: Colors.white,
                textColor: Colors.white,
              ),
            ),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              iconColor: Colors.white,
              collapsedIconColor: Colors.white,
              title: const Text(
                'View all modules',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              childrenPadding: const EdgeInsets.only(top: 8, bottom: 8),
              children: modules
                  .skip(topModules.length)
                  .map(
                    (module) {
                      final descriptionText = module.description.trim();

                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          module.canFull
                              ? Icons.emoji_events_outlined
                              : module.canManage
                                  ? Icons.tune
                                  : Icons.remove_red_eye_outlined,
                        ),
                        title: Text(module.label),
                        subtitle: descriptionText.isNotEmpty
                            ? Text(
                                descriptionText,
                                style: const TextStyle(color: Colors.white70),
                              )
                            : null,
                      );
                    },
                  )
                  .toList(),
            ),
          ),
      ],
    );
  }

  int _resolveGridCount(double width) {
    if (width >= 1024) return 4;
    if (width >= 768) return 3;
    if (width >= 480) return 2;
    return 1;
  }

  double _resolveCardAspectRatio(double width) {
    if (width >= 1200) return 1.25;
    if (width >= 900) return 1.2;
    if (width >= 600) return 1.1;
    if (width >= 480) return 1.0;
    return 1.2;
  }

  String _personaLabel(MobilePersona persona) {
    switch (persona) {
      case MobilePersona.superAdmin:
        return 'Super Admin';
      case MobilePersona.executive:
        return 'Executive';
      case MobilePersona.doctor:
        return 'Doctor';
      case MobilePersona.nurse:
        return 'Nurse';
      case MobilePersona.staff:
        return 'Staff';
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
  final FeatureNavigator onTap;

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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => item.onTap(context),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: theme.brightness == Brightness.dark
                ? colorScheme.surfaceVariant.withOpacity(0.6)
                : Colors.white,
            gradient: theme.brightness == Brightness.dark
                ? null
                : LinearGradient(
                    colors: [
                      colorScheme.primary.withOpacity(0.12),
                      colorScheme.secondary.withOpacity(0.08),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 48,
                  width: 48,
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    item.icon,
                    size: 26,
                    color: colorScheme.primary,
                  ),
                ),
                const Spacer(),
                Text(
                  item.title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  item.subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
              ],
            ),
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
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.lock_outline, size: 48),
            SizedBox(height: 16),
            Text(
              'No modules enabled yet',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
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

class _HeaderChip extends StatelessWidget {
  final String label;
  final IconData icon;

  const _HeaderChip({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label),
      labelStyle: const TextStyle(color: Colors.white),
      avatar: Icon(icon, size: 16, color: Colors.white),
      backgroundColor: Colors.white.withOpacity(0.12),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    );
  }
}
