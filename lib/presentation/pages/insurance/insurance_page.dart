import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';

class InsurancePage extends ConsumerStatefulWidget {
  const InsurancePage({super.key});

  @override
  ConsumerState<InsurancePage> createState() => _InsurancePageState();
}

class _InsurancePageState extends ConsumerState<InsurancePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Insurance'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Policies'),
            Tab(text: 'Claims'),
            Tab(text: 'Companies'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildPoliciesTab(),
          _buildClaimsTab(),
          _buildCompaniesTab(),
        ],
      ),
    );
  }

  Widget _buildPoliciesTab() {
    final policies = _getMockPolicies();
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: policies.length,
      itemBuilder: (context, index) {
        final policy = policies[index];
        return _buildPolicyCard(policy);
      },
    );
  }

  Widget _buildClaimsTab() {
    final claims = _getMockClaims();
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: claims.length,
      itemBuilder: (context, index) {
        final claim = claims[index];
        return _buildClaimCard(claim);
      },
    );
  }

  Widget _buildCompaniesTab() {
    final companies = _getMockCompanies();
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: companies.length,
      itemBuilder: (context, index) {
        final company = companies[index];
        return _buildCompanyCard(company);
      },
    );
  }

  Widget _buildPolicyCard(Map<String, dynamic> policy) {
    final theme = Theme.of(context);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        policy['patientName'],
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        policy['companyName'],
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
                _buildStatusChip(policy['status']),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Policy Number', policy['policyNumber']),
            _buildInfoRow('Coverage', '\$${policy['coverage']}'),
            _buildInfoRow('Deductible', '\$${policy['deductible']}'),
            _buildInfoRow('Expires', policy['expiryDate']),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _viewPolicyDetails(policy),
                    icon: const Icon(Icons.visibility, size: 16),
                    label: const Text('View'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _createClaim(policy),
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('New Claim'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClaimCard(Map<String, dynamic> claim) {
    final theme = Theme.of(context);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Claim #${claim['claimNumber']}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        claim['patientName'],
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
                _buildStatusChip(claim['status']),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Service Date', claim['serviceDate']),
            _buildInfoRow('Amount', '\$${claim['amount']}'),
            _buildInfoRow('Approved', '\$${claim['approvedAmount'] ?? 'Pending'}'),
            _buildInfoRow('Company', claim['companyName']),
            if (claim['notes'] != null) ...[
              const SizedBox(height: 8),
              Text(
                'Notes: ${claim['notes']}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _viewClaimDetails(claim),
                    icon: const Icon(Icons.visibility, size: 16),
                    label: const Text('View'),
                  ),
                ),
                if (claim['status'] == 'pending') ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _processClaim(claim),
                      icon: const Icon(Icons.check, size: 16),
                      label: const Text('Process'),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompanyCard(Map<String, dynamic> company) {
    final theme = Theme.of(context);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.business,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        company['name'],
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${company['activePolicies']} active policies',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
                _buildStatusChip(company['status']),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Contact', company['contactPerson']),
            _buildInfoRow('Phone', company['phone']),
            _buildInfoRow('Email', company['email']),
            _buildInfoRow('Processing Time', '${company['processingDays']} days'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _viewCompanyDetails(company),
                    icon: const Icon(Icons.visibility, size: 16),
                    label: const Text('View'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _contactCompany(company),
                    icon: const Icon(Icons.phone, size: 16),
                    label: const Text('Contact'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'active':
        color = Colors.green;
        break;
      case 'pending':
        color = Colors.orange;
        break;
      case 'approved':
        color = Colors.green;
        break;
      case 'rejected':
        color = Colors.red;
        break;
      case 'expired':
        color = Colors.grey;
        break;
      default:
        color = Colors.grey;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    final theme = Theme.of(context);
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  void _viewPolicyDetails(Map<String, dynamic> policy) {
    // Implement policy details view
  }

  void _createClaim(Map<String, dynamic> policy) {
    // Implement claim creation
  }

  void _viewClaimDetails(Map<String, dynamic> claim) {
    // Implement claim details view
  }

  void _processClaim(Map<String, dynamic> claim) {
    // Implement claim processing
  }

  void _viewCompanyDetails(Map<String, dynamic> company) {
    // Implement company details view
  }

  void _contactCompany(Map<String, dynamic> company) {
    // Implement company contact
  }

  List<Map<String, dynamic>> _getMockPolicies() {
    return [
      {
        'id': 1,
        'patientName': 'John Doe',
        'companyName': 'Blue Cross Blue Shield',
        'policyNumber': 'BC123456789',
        'coverage': '50000',
        'deductible': '1000',
        'expiryDate': '2024-12-31',
        'status': 'active',
      },
      {
        'id': 2,
        'patientName': 'Jane Smith',
        'companyName': 'Aetna Health',
        'policyNumber': 'AE987654321',
        'coverage': '75000',
        'deductible': '500',
        'expiryDate': '2024-06-30',
        'status': 'active',
      },
    ];
  }

  List<Map<String, dynamic>> _getMockClaims() {
    return [
      {
        'id': 1,
        'claimNumber': '2024001',
        'patientName': 'John Doe',
        'serviceDate': '2024-01-15',
        'amount': '250',
        'approvedAmount': null,
        'companyName': 'Blue Cross Blue Shield',
        'status': 'pending',
        'notes': 'General consultation claim',
      },
      {
        'id': 2,
        'claimNumber': '2024002',
        'patientName': 'Jane Smith',
        'serviceDate': '2024-01-10',
        'amount': '180',
        'approvedAmount': '150',
        'companyName': 'Aetna Health',
        'status': 'approved',
        'notes': null,
      },
    ];
  }

  List<Map<String, dynamic>> _getMockCompanies() {
    return [
      {
        'id': 1,
        'name': 'Blue Cross Blue Shield',
        'activePolicies': 45,
        'contactPerson': 'Sarah Johnson',
        'phone': '+1-800-555-0123',
        'email': 'claims@bcbs.com',
        'processingDays': 7,
        'status': 'active',
      },
      {
        'id': 2,
        'name': 'Aetna Health',
        'activePolicies': 32,
        'contactPerson': 'Michael Brown',
        'phone': '+1-800-555-0456',
        'email': 'support@aetna.com',
        'processingDays': 5,
        'status': 'active',
      },
    ];
  }
}
