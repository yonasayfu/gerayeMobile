import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';

class MarketingPage extends ConsumerStatefulWidget {
  const MarketingPage({super.key});

  @override
  ConsumerState<MarketingPage> createState() => _MarketingPageState();
}

class _MarketingPageState extends ConsumerState<MarketingPage>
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
        title: const Text('Marketing'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showAddDialog,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Leads'),
            Tab(text: 'Campaigns'),
            Tab(text: 'Analytics'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildLeadsTab(),
          _buildCampaignsTab(),
          _buildAnalyticsTab(),
        ],
      ),
    );
  }

  Widget _buildLeadsTab() {
    final leads = _getMockLeads();
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: leads.length,
      itemBuilder: (context, index) {
        final lead = leads[index];
        return _buildLeadCard(lead);
      },
    );
  }

  Widget _buildCampaignsTab() {
    final campaigns = _getMockCampaigns();
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: campaigns.length,
      itemBuilder: (context, index) {
        final campaign = campaigns[index];
        return _buildCampaignCard(campaign);
      },
    );
  }

  Widget _buildAnalyticsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildAnalyticsCards(),
          const SizedBox(height: 24),
          _buildConversionFunnel(),
          const SizedBox(height: 24),
          _buildSourceAnalytics(),
        ],
      ),
    );
  }

  Widget _buildLeadCard(Map<String, dynamic> lead) {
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
                CircleAvatar(
                  backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                  child: Text(
                    lead['name'][0].toUpperCase(),
                    style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lead['name'],
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        lead['source'],
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                ),
                _buildStatusChip(lead['status']),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Phone', lead['phone']),
            _buildInfoRow('Email', lead['email']),
            _buildInfoRow('Interest', lead['interest']),
            _buildInfoRow('Date', lead['date']),
            if (lead['notes'] != null) ...[
              const SizedBox(height: 8),
              Text(
                'Notes: ${lead['notes']}',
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
                    onPressed: () => _contactLead(lead),
                    icon: const Icon(Icons.phone, size: 16),
                    label: const Text('Contact'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _convertLead(lead),
                    icon: const Icon(Icons.person_add, size: 16),
                    label: const Text('Convert'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCampaignCard(Map<String, dynamic> campaign) {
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
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _getCampaignTypeColor(campaign['type']).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getCampaignTypeIcon(campaign['type']),
                    color: _getCampaignTypeColor(campaign['type']),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        campaign['name'],
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        campaign['type'],
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                ),
                _buildStatusChip(campaign['status']),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard('Leads', campaign['leads'].toString()),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMetricCard('Conversions', campaign['conversions'].toString()),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMetricCard('Rate', '${campaign['conversionRate']}%'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Budget', '\$${campaign['budget']}'),
            _buildInfoRow('Spent', '\$${campaign['spent']}'),
            _buildInfoRow('Period', '${campaign['startDate']} - ${campaign['endDate']}'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _viewCampaignDetails(campaign),
                    icon: const Icon(Icons.visibility, size: 16),
                    label: const Text('View'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _editCampaign(campaign),
                    icon: const Icon(Icons.edit, size: 16),
                    label: const Text('Edit'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(String label, String value) {
    final theme = Theme.of(context);
    
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsCards() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _buildAnalyticsCard('Total Leads', '156', '+12%', Colors.blue),
        _buildAnalyticsCard('Conversions', '23', '+8%', Colors.green),
        _buildAnalyticsCard('Conversion Rate', '14.7%', '+2.1%', Colors.orange),
        _buildAnalyticsCard('Cost per Lead', '\$45', '-5%', Colors.purple),
      ],
    );
  }

  Widget _buildAnalyticsCard(String title, String value, String change, Color color) {
    final theme = Theme.of(context);
    final isPositive = change.startsWith('+');
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  isPositive ? Icons.trending_up : Icons.trending_down,
                  size: 16,
                  color: isPositive ? Colors.green : Colors.red,
                ),
                const SizedBox(width: 4),
                Text(
                  change,
                  style: TextStyle(
                    color: isPositive ? Colors.green : Colors.red,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConversionFunnel() {
    final theme = Theme.of(context);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Conversion Funnel',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildFunnelStep('Leads Generated', 156, 100),
            _buildFunnelStep('Contacted', 89, 57),
            _buildFunnelStep('Interested', 45, 29),
            _buildFunnelStep('Converted', 23, 15),
          ],
        ),
      ),
    );
  }

  Widget _buildFunnelStep(String label, int count, int percentage) {
    final theme = Theme.of(context);
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(label),
          ),
          Expanded(
            child: LinearProgressIndicator(
              value: percentage / 100,
              backgroundColor: theme.colorScheme.surfaceVariant,
              valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
            ),
          ),
          const SizedBox(width: 12),
          Text('$count ($percentage%)'),
        ],
      ),
    );
  }

  Widget _buildSourceAnalytics() {
    final theme = Theme.of(context);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Lead Sources',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildSourceItem('Google Ads', 45, Colors.blue),
            _buildSourceItem('Facebook', 32, Colors.indigo),
            _buildSourceItem('Website', 28, Colors.green),
            _buildSourceItem('Referrals', 25, Colors.orange),
            _buildSourceItem('Other', 26, Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildSourceItem(String source, int count, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(source)),
          Text(
            count.toString(),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'new':
        color = Colors.blue;
        break;
      case 'contacted':
        color = Colors.orange;
        break;
      case 'interested':
        color = Colors.purple;
        break;
      case 'converted':
        color = Colors.green;
        break;
      case 'active':
        color = Colors.green;
        break;
      case 'paused':
        color = Colors.orange;
        break;
      case 'completed':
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
            width: 80,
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

  Color _getCampaignTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'google ads':
        return Colors.blue;
      case 'facebook':
        return Colors.indigo;
      case 'email':
        return Colors.green;
      case 'sms':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _getCampaignTypeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'google ads':
        return Icons.search;
      case 'facebook':
        return Icons.facebook;
      case 'email':
        return Icons.email;
      case 'sms':
        return Icons.sms;
      default:
        return Icons.campaign;
    }
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.person_add),
              title: const Text('Add Lead'),
              onTap: () {
                Navigator.pop(context);
                _addLead();
              },
            ),
            ListTile(
              leading: const Icon(Icons.campaign),
              title: const Text('Create Campaign'),
              onTap: () {
                Navigator.pop(context);
                _createCampaign();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _addLead() {
    // Implement add lead functionality
  }

  void _createCampaign() {
    // Implement create campaign functionality
  }

  void _contactLead(Map<String, dynamic> lead) {
    // Implement contact lead functionality
  }

  void _convertLead(Map<String, dynamic> lead) {
    // Implement convert lead functionality
  }

  void _viewCampaignDetails(Map<String, dynamic> campaign) {
    // Implement view campaign details
  }

  void _editCampaign(Map<String, dynamic> campaign) {
    // Implement edit campaign functionality
  }

  List<Map<String, dynamic>> _getMockLeads() {
    return [
      {
        'id': 1,
        'name': 'Alice Johnson',
        'phone': '+1234567890',
        'email': 'alice@email.com',
        'source': 'Google Ads',
        'interest': 'General Consultation',
        'status': 'new',
        'date': '2024-01-15',
        'notes': 'Interested in family healthcare plans',
      },
      {
        'id': 2,
        'name': 'Bob Smith',
        'phone': '+1234567891',
        'email': 'bob@email.com',
        'source': 'Facebook',
        'interest': 'Dental Care',
        'status': 'contacted',
        'date': '2024-01-14',
        'notes': null,
      },
    ];
  }

  List<Map<String, dynamic>> _getMockCampaigns() {
    return [
      {
        'id': 1,
        'name': 'New Year Health Checkup',
        'type': 'Google Ads',
        'status': 'active',
        'budget': '5000',
        'spent': '3200',
        'leads': 45,
        'conversions': 8,
        'conversionRate': 17.8,
        'startDate': '2024-01-01',
        'endDate': '2024-01-31',
      },
      {
        'id': 2,
        'name': 'Family Healthcare Plans',
        'type': 'Facebook',
        'status': 'paused',
        'budget': '3000',
        'spent': '2100',
        'leads': 32,
        'conversions': 5,
        'conversionRate': 15.6,
        'startDate': '2024-01-15',
        'endDate': '2024-02-15',
      },
    ];
  }
}
