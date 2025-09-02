import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/router/app_router.dart';

class EmergencyPage extends ConsumerStatefulWidget {
  const EmergencyPage({super.key});

  @override
  ConsumerState<EmergencyPage> createState() => _EmergencyPageState();
}

class _EmergencyPageState extends ConsumerState<EmergencyPage> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency'),
        backgroundColor: const Color(AppConstants.emergencyColorValue),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: _viewEmergencyHistory,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildEmergencyAlert(),
            const SizedBox(height: 24),
            _buildQuickActions(),
            const SizedBox(height: 24),
            _buildEmergencyContacts(),
            const SizedBox(height: 24),
            _buildActiveEmergencies(),
            const SizedBox(height: 24),
            _buildEmergencyProtocols(),
          ],
        ),
      ),
    );
  }

  Widget _buildEmergencyAlert() {
    final theme = Theme.of(context);
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(AppConstants.emergencyColorValue).withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(AppConstants.emergencyColorValue),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.emergency,
            size: 48,
            color: const Color(AppConstants.emergencyColorValue),
          ),
          const SizedBox(height: 16),
          Text(
            'Emergency Response Center',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: const Color(AppConstants.emergencyColorValue),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'For immediate medical emergencies, call 911 or use the emergency button below',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _triggerEmergency,
              icon: const Icon(Icons.emergency, size: 24),
              label: const Text('EMERGENCY ALERT'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(AppConstants.emergencyColorValue),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    final theme = Theme.of(context);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.2,
          children: [
            _buildActionCard(
              'Call 911',
              Icons.phone,
              Colors.red,
              () => _call911(),
            ),
            _buildActionCard(
              'Poison Control',
              Icons.warning,
              Colors.orange,
              () => _callPoisonControl(),
            ),
            _buildActionCard(
              'Emergency Visit',
              Icons.local_hospital,
              Colors.blue,
              () => _scheduleEmergencyVisit(),
            ),
            _buildActionCard(
              'Staff Alert',
              Icons.notifications_active,
              Colors.purple,
              () => _alertStaff(),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    final theme = Theme.of(context);
    
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withOpacity(0.1),
                color.withOpacity(0.05),
              ],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 32,
                color: color,
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmergencyContacts() {
    final theme = Theme.of(context);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Emergency Contacts',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              _buildContactItem('Emergency Services', '911', Icons.local_hospital),
              _buildContactItem('Poison Control', '1-800-222-1222', Icons.warning),
              _buildContactItem('Hospital Main', '+1-555-0123', Icons.local_hospital),
              _buildContactItem('On-Call Doctor', '+1-555-0456', Icons.medical_services),
              _buildContactItem('Security', '+1-555-0789', Icons.security),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildContactItem(String name, String number, IconData icon) {
    final theme = Theme.of(context);
    
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
        child: Icon(
          icon,
          color: theme.colorScheme.primary,
        ),
      ),
      title: Text(name),
      subtitle: Text(number),
      trailing: IconButton(
        icon: const Icon(Icons.phone),
        onPressed: () => _callNumber(number),
      ),
    );
  }

  Widget _buildActiveEmergencies() {
    final theme = Theme.of(context);
    final emergencies = _getMockActiveEmergencies();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Active Emergencies',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        if (emergencies.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(
                    Icons.check_circle,
                    size: 48,
                    color: Colors.green,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No Active Emergencies',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.green,
                    ),
                  ),
                  Text(
                    'All systems normal',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          ...emergencies.map((emergency) => _buildEmergencyCard(emergency)),
      ],
    );
  }

  Widget _buildEmergencyCard(Map<String, dynamic> emergency) {
    final theme = Theme.of(context);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(AppConstants.emergencyColorValue),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.emergency,
                  color: const Color(AppConstants.emergencyColorValue),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    emergency['type'],
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: const Color(AppConstants.emergencyColorValue),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(AppConstants.emergencyColorValue).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    emergency['severity'].toUpperCase(),
                    style: const TextStyle(
                      color: Color(AppConstants.emergencyColorValue),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(emergency['description']),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.access_time,
                  size: 16,
                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                ),
                const SizedBox(width: 4),
                Text(
                  'Reported: ${emergency['time']}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
                const SizedBox(width: 16),
                Icon(
                  Icons.person,
                  size: 16,
                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                ),
                const SizedBox(width: 4),
                Text(
                  emergency['reportedBy'],
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _viewEmergencyDetails(emergency),
                    icon: const Icon(Icons.visibility, size: 16),
                    label: const Text('View'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _resolveEmergency(emergency),
                    icon: const Icon(Icons.check, size: 16),
                    label: const Text('Resolve'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmergencyProtocols() {
    final theme = Theme.of(context);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Emergency Protocols',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              _buildProtocolItem('Fire Emergency', 'Evacuate immediately, call 911'),
              _buildProtocolItem('Medical Emergency', 'Assess patient, call emergency services'),
              _buildProtocolItem('Security Threat', 'Lockdown procedures, alert security'),
              _buildProtocolItem('Power Outage', 'Switch to backup power, secure equipment'),
              _buildProtocolItem('Natural Disaster', 'Follow disaster response plan'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProtocolItem(String title, String description) {
    return ExpansionTile(
      leading: const Icon(Icons.info_outline),
      title: Text(title),
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(description),
        ),
      ],
    );
  }

  void _triggerEmergency() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Emergency Alert'),
        content: const Text('This will trigger an emergency alert to all staff and emergency services. Continue?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _sendEmergencyAlert();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(AppConstants.emergencyColorValue),
              foregroundColor: Colors.white,
            ),
            child: const Text('TRIGGER ALERT'),
          ),
        ],
      ),
    );
  }

  void _sendEmergencyAlert() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Emergency alert sent to all staff and emergency services'),
        backgroundColor: Color(AppConstants.emergencyColorValue),
      ),
    );
  }

  void _call911() {
    // Implement 911 call functionality
  }

  void _callPoisonControl() {
    // Implement poison control call
  }

  void _scheduleEmergencyVisit() {
    AppNavigation.toVisitCreate(context);
  }

  void _alertStaff() {
    // Implement staff alert functionality
  }

  void _callNumber(String number) {
    // Implement call functionality
  }

  void _viewEmergencyHistory() {
    // Implement emergency history view
  }

  void _viewEmergencyDetails(Map<String, dynamic> emergency) {
    // Implement emergency details view
  }

  void _resolveEmergency(Map<String, dynamic> emergency) {
    // Implement emergency resolution
  }

  List<Map<String, dynamic>> _getMockActiveEmergencies() {
    // Return empty list for demo - no active emergencies
    return [];
    
    // Uncomment below for demo with active emergencies
    /*
    return [
      {
        'id': 1,
        'type': 'Medical Emergency',
        'severity': 'high',
        'description': 'Patient experiencing chest pain in Room 101',
        'time': '14:30',
        'reportedBy': 'Nurse Williams',
      },
    ];
    */
  }
}
