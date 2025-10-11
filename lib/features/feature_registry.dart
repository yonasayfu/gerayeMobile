import 'package:flutter/material.dart';

import '../core/access/mobile_access_control.dart';
import '../core/router/app_router.dart';
import '../domain/entities/module_access.dart';
import 'feature_entry.dart';

class FeatureRegistry {
  static final List<FeatureEntry> _entries = [
    FeatureEntry(
      id: 'dashboards',
      title: 'Dashboards',
      subtitle: 'KPIs and operational metrics',
      icon: Icons.dashboard_customize,
      personas: {
        MobilePersona.superAdmin,
        MobilePersona.executive,
        MobilePersona.doctor,
        MobilePersona.nurse,
      },
      requiredModules: {'dashboards'},
      onTap: AppNavigation.toDashboard,
    ),
    FeatureEntry(
      id: 'patients',
      title: 'Patients',
      subtitle: 'Roster and care journeys',
      icon: Icons.personal_injury_outlined,
      personas: {
        MobilePersona.superAdmin,
        MobilePersona.executive,
        MobilePersona.doctor,
        MobilePersona.nurse,
        MobilePersona.staff,
      },
      requiredModules: {'patients'},
      onTap: AppNavigation.toPatients,
    ),
    FeatureEntry(
      id: 'visits',
      title: 'Visits',
      subtitle: 'Field services and check-ins',
      icon: Icons.local_hospital_outlined,
      personas: {
        MobilePersona.superAdmin,
        MobilePersona.executive,
        MobilePersona.doctor,
        MobilePersona.nurse,
        MobilePersona.staff,
      },
      requiredModules: {'clinical'},
      onTap: AppNavigation.toVisits,
    ),
    FeatureEntry(
      id: 'staff',
      title: 'Staff',
      subtitle: 'Team roster and schedules',
      icon: Icons.badge_outlined,
      personas: {
        MobilePersona.superAdmin,
        MobilePersona.executive,
      },
      requiredModules: {'staff-ops'},
      onTap: AppNavigation.toStaff,
    ),
    FeatureEntry(
      id: 'assignments',
      title: 'Assignments',
      subtitle: 'Task delegation and follow-up',
      icon: Icons.assignment_ind_outlined,
      personas: {
        MobilePersona.superAdmin,
        MobilePersona.executive,
        MobilePersona.doctor,
        MobilePersona.nurse,
        MobilePersona.staff,
      },
      requiredModules: {'tasking'},
      onTap: AppNavigation.toMySchedule,
    ),
    FeatureEntry(
      id: 'messages',
      title: 'Messages',
      subtitle: 'Stay connected with the care team',
      icon: Icons.message_outlined,
      personas: {
        MobilePersona.superAdmin,
        MobilePersona.executive,
        MobilePersona.doctor,
        MobilePersona.nurse,
        MobilePersona.staff,
        MobilePersona.patient,
      },
      requiredModules: {'communication'},
      onTap: AppNavigation.toMessages,
    ),
    FeatureEntry(
      id: 'notifications',
      title: 'Notifications',
      subtitle: 'Alerts and reminders',
      icon: Icons.notifications_active_outlined,
      personas: {
        MobilePersona.superAdmin,
        MobilePersona.executive,
        MobilePersona.doctor,
        MobilePersona.nurse,
        MobilePersona.staff,
        MobilePersona.patient,
      },
      requiredModules: {'communication'},
      onTap: AppNavigation.toNotifications,
    ),
    FeatureEntry(
      id: 'inventory',
      title: 'Inventory',
      subtitle: 'Supplies and logistics',
      icon: Icons.inventory_2_outlined,
      personas: {
        MobilePersona.superAdmin,
        MobilePersona.executive,
        MobilePersona.staff,
      },
      requiredModules: {'inventory'},
      onTap: AppNavigation.toInventory,
    ),
    FeatureEntry(
      id: 'financials',
      title: 'Financials',
      subtitle: 'Invoices, payouts, budgets',
      icon: Icons.payments_outlined,
      personas: {
        MobilePersona.superAdmin,
        MobilePersona.executive,
      },
      requiredModules: {'financial'},
      onTap: AppNavigation.toAnalytics,
    ),
    FeatureEntry(
      id: 'marketing',
      title: 'Marketing',
      subtitle: 'Campaigns and leads',
      icon: Icons.campaign_outlined,
      personas: {
        MobilePersona.superAdmin,
        MobilePersona.executive,
      },
      requiredModules: {'marketing'},
      onTap: AppNavigation.toMarketing,
    ),
    FeatureEntry(
      id: 'insurance',
      title: 'Insurance',
      subtitle: 'Policies and claims',
      icon: Icons.health_and_safety_outlined,
      personas: {
        MobilePersona.superAdmin,
        MobilePersona.executive,
      },
      requiredModules: {'insurance'},
      onTap: AppNavigation.toInsurance,
    ),
    FeatureEntry(
      id: 'documents',
      title: 'My Documents',
      subtitle: 'Prescriptions and medical files',
      icon: Icons.description_outlined,
      personas: {
        MobilePersona.patient,
      },
      requiredModules: {'patients'},
      onTap: AppNavigation.toDocuments,
    ),
    FeatureEntry(
      id: 'invoices',
      title: 'My Invoices',
      subtitle: 'Billing history and totals',
      icon: Icons.receipt_long_outlined,
      personas: {
        MobilePersona.patient,
      },
      requiredModules: {'financial'},
      onTap: AppNavigation.toMyInvoices,
    ),
    FeatureEntry(
      id: 'profile',
      title: 'Profile',
      subtitle: 'Manage your account',
      icon: Icons.person_outline,
      personas: {
        MobilePersona.superAdmin,
        MobilePersona.executive,
        MobilePersona.doctor,
        MobilePersona.nurse,
        MobilePersona.staff,
        MobilePersona.patient,
      },
      requiredModules: {},
      onTap: AppNavigation.toProfile,
    ),
    FeatureEntry(
      id: 'settings',
      title: 'Settings',
      subtitle: 'Personalize your experience',
      icon: Icons.settings_outlined,
      personas: {
        MobilePersona.superAdmin,
        MobilePersona.executive,
        MobilePersona.doctor,
        MobilePersona.nurse,
        MobilePersona.staff,
        MobilePersona.patient,
      },
      requiredModules: {},
      onTap: AppNavigation.toSettings,
    ),
  ];

  static List<FeatureEntry> featuresFor(
    MobilePersona persona,
    Map<String, ModuleAccess> moduleMap,
  ) {
    return _entries
        .where((entry) =>
            entry.isVisibleFor(persona) && entry.hasModuleAccess(moduleMap))
        .toList(growable: false);
  }
}
