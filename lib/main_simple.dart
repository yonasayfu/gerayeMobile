import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_constants.dart';
import 'presentation/pages/auth/login_page.dart';
import 'presentation/pages/home/home_page.dart';
import 'presentation/pages/dashboard/dashboard_page.dart';
import 'presentation/pages/patients/patients_page.dart';
import 'presentation/pages/visits/visits_page.dart';
import 'presentation/pages/staff/staff_page.dart';
import 'presentation/pages/analytics/analytics_page.dart';
import 'presentation/pages/inventory/inventory_page.dart';
import 'presentation/pages/insurance/insurance_page.dart';
import 'presentation/pages/marketing/marketing_page.dart';
import 'presentation/pages/emergency/emergency_page.dart';
import 'presentation/pages/settings/settings_page.dart';

void main() {
  runApp(const ProviderScope(child: GerayeHealthcareApp()));
}

class GerayeHealthcareApp extends StatelessWidget {
  const GerayeHealthcareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Geraye Healthcare',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(AppConstants.primaryColorValue),
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(AppConstants.primaryColorValue),
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      debugShowCheckedModeBanner: false,
      home: const MainNavigationWrapper(),
      routes: {
        '/login': (context) => const LoginPage(),
        '/home': (context) => const HomePage(),
        '/dashboard': (context) => const DashboardPage(),
        '/patients': (context) => const PatientsPage(),
        '/visits': (context) => const VisitsPage(),
        '/staff': (context) => const StaffPage(),
        '/analytics': (context) => const AnalyticsPage(),
        '/inventory': (context) => const InventoryPage(),
        '/insurance': (context) => const InsurancePage(),
        '/marketing': (context) => const MarketingPage(),
        '/emergency': (context) => const EmergencyPage(),
        '/settings': (context) => const SettingsPage(),
      },
    );
  }
}

class MainNavigationWrapper extends StatefulWidget {
  const MainNavigationWrapper({super.key});

  @override
  State<MainNavigationWrapper> createState() => _MainNavigationWrapperState();
}

class _MainNavigationWrapperState extends State<MainNavigationWrapper> {
  int _currentIndex = 0;
  bool _isAuthenticated = true; // Simplified for demo

  final List<Widget> _pages = [
    const HomePage(),
    const DashboardPage(),
    const PatientsPage(),
    const VisitsPage(),
    const StaffPage(),
    const AnalyticsPage(),
    const InventoryPage(),
    const InsurancePage(),
    const MarketingPage(),
    const EmergencyPage(),
    const SettingsPage(),
  ];

  final List<BottomNavigationBarItem> _navItems = [
    const BottomNavigationBarItem(
      icon: Icon(Icons.home),
      label: 'Home',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.dashboard),
      label: 'Dashboard',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.people),
      label: 'Patients',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.medical_services),
      label: 'Visits',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.group),
      label: 'Staff',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.analytics),
      label: 'Analytics',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.inventory),
      label: 'Inventory',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.health_and_safety),
      label: 'Insurance',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.campaign),
      label: 'Marketing',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.emergency),
      label: 'Emergency',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.settings),
      label: 'Settings',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    if (!_isAuthenticated) {
      return const LoginPage();
    }

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  Widget _buildBottomNavigation() {
    final theme = Theme.of(context);
    
    // For web/desktop, show all items in a scrollable bottom nav
    if (MediaQuery.of(context).size.width > 600) {
      return Container(
        height: 80,
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.shadow.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _navItems.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final isSelected = index == _currentIndex;
              
              return InkWell(
                onTap: () => setState(() => _currentIndex = index),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        item.icon is Icon ? (item.icon as Icon).icon : Icons.help,
                        color: isSelected 
                            ? theme.colorScheme.primary 
                            : theme.colorScheme.onSurface.withOpacity(0.6),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.label ?? '',
                        style: TextStyle(
                          fontSize: 12,
                          color: isSelected 
                              ? theme.colorScheme.primary 
                              : theme.colorScheme.onSurface.withOpacity(0.6),
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      );
    }
    
    // For mobile, show only the first 5 items
    final mobileItems = _navItems.take(5).toList();
    
    return BottomNavigationBar(
      currentIndex: _currentIndex.clamp(0, 4),
      onTap: (index) => setState(() => _currentIndex = index),
      type: BottomNavigationBarType.fixed,
      selectedItemColor: theme.colorScheme.primary,
      unselectedItemColor: theme.colorScheme.onSurface.withOpacity(0.6),
      items: mobileItems,
    );
  }
}
