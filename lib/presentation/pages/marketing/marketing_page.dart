import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/marketing_provider.dart';
import '../../widgets/common/error_widget.dart';
import '../../../data/models/marketing_lead_model.dart';
import '../../../data/models/marketing_campaign_model.dart';
import '../../../data/models/marketing_analytics_model.dart';

class MarketingPage extends ConsumerStatefulWidget {
  const MarketingPage({super.key});

  @override
  ConsumerState<MarketingPage> createState() => _MarketingPageState();
}

class _MarketingPageState extends ConsumerState<MarketingPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _leadSearchController = TextEditingController();
  final TextEditingController _campaignSearchController =
      TextEditingController();

  static const Map<String, String> _leadStatuses = {
    'all': 'All Leads',
    'new': 'New',
    'contacted': 'Contacted',
    'qualified': 'Qualified',
    'converted': 'Converted',
    'lost': 'Lost',
  };

  static const Map<String, String> _campaignStatuses = {
    'all': 'All Campaigns',
    'active': 'Active',
    'paused': 'Paused',
    'completed': 'Completed',
    'draft': 'Draft',
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
    _leadSearchController.addListener(() => setState(() {}));
    _campaignSearchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    _leadSearchController.dispose();
    _campaignSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final leadState = ref.watch(marketingLeadsProvider);
    final campaignState = ref.watch(marketingCampaignsProvider);
    final analyticsAsync = ref.watch(marketingAnalyticsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Marketing'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        actions: _buildActions(leadState, campaignState),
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
          _buildLeadsTab(leadState),
          _buildCampaignsTab(campaignState),
          _buildAnalyticsTab(analyticsAsync),
        ],
      ),
    );
  }

  List<Widget> _buildActions(
    MarketingLeadListState leadState,
    MarketingCampaignListState campaignState,
  ) {
    switch (_tabController.index) {
      case 0:
        return [
          IconButton(
            icon: leadState.isCreatingLead
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.person_add_alt_1),
            onPressed: leadState.isCreatingLead
                ? null
                : () => _showCreateLeadDialog(campaignState),
            tooltip: 'Create lead',
          ),
        ];
      case 1:
        return [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: null,
            tooltip: 'Campaign creation not yet available',
          ),
        ];
      default:
        return [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () async {
              ref.invalidate(marketingAnalyticsProvider);
              await ref.read(marketingAnalyticsProvider.future);
            },
          ),
        ];
    }
  }

  Widget _buildLeadsTab(MarketingLeadListState state) {
    final notifier = ref.read(marketingLeadsProvider.notifier);

    return Column(
      children: [
        _buildLeadFilters(state, notifier),
        Expanded(child: _buildLeadList(state, notifier)),
      ],
    );
  }

  Widget _buildLeadFilters(
    MarketingLeadListState state,
    MarketingLeadListNotifier notifier,
  ) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withOpacity(0.05),
            offset: const Offset(0, 2),
            blurRadius: 6,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _leadSearchController,
            decoration: InputDecoration(
              hintText: 'Search leads by name, email, or code... ',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _leadSearchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _leadSearchController.clear();
                        notifier.updateSearch(null);
                      },
                    )
                  : IconButton(
                      icon: const Icon(Icons.arrow_forward),
                      onPressed: () =>
                          notifier.updateSearch(_leadSearchController.text),
                    ),
            ),
            onSubmitted: notifier.updateSearch,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: state.status,
                  decoration: const InputDecoration(
                    labelText: 'Lead status',
                    border: OutlineInputBorder(),
                  ),
                  items: _leadStatuses.entries
                      .map(
                        (entry) => DropdownMenuItem(
                          value: entry.key,
                          child: Text(entry.value),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      notifier.updateStatus(value);
                    }
                  },
                ),
              ),
              const SizedBox(width: 16),
              Row(
                children: [
                  Switch(
                    value: state.showConvertedOnly,
                    onChanged: notifier.toggleConvertedOnly,
                  ),
                  const SizedBox(width: 4),
                  const Text('Converted only'),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLeadList(
    MarketingLeadListState state,
    MarketingLeadListNotifier notifier,
  ) {
    if (state.isInitialLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null && state.leads.isEmpty) {
      return CustomErrorWidget(
        message: state.error!,
        onRetry: () => notifier.load(refresh: true),
      );
    }

    if (state.showEmpty) {
      return _buildEmptyState('No marketing leads found', Icons.person_outline);
    }

    return RefreshIndicator(
      onRefresh: notifier.refresh,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: state.leads.length + (state.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= state.leads.length) {
            if (!state.isLoadingMore) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                notifier.loadMore();
              });
            }
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            );
          }

          final lead = state.leads[index];
          final isConverting = state.convertingLeadIds.contains(lead.id);
          return _buildLeadCard(lead, isConverting);
        },
      ),
    );
  }

  Widget _buildLeadCard(MarketingLeadModel lead, bool isConverting) {
    final theme = Theme.of(context);
    final statusColor = _statusColor(lead.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor: statusColor.withOpacity(0.12),
                  child: Text(
                    lead.displayName.isNotEmpty
                        ? lead.displayName[0].toUpperCase()
                        : '?',
                    style: TextStyle(
                      color: statusColor,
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
                        lead.displayName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        lead.source ?? 'Unknown source',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                ),
                Chip(
                  label: Text(lead.status),
                  backgroundColor: statusColor.withOpacity(0.12),
                  labelStyle: theme.textTheme.bodySmall?.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Email', lead.email ?? 'Not provided'),
            _buildInfoRow('Phone', lead.phone ?? 'Not provided'),
            _buildInfoRow('Campaign', lead.sourceCampaign?.campaignName ?? '—'),
            _buildInfoRow('Lead Code', lead.leadCode ?? '—'),
            if (!lead.isConverted)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: isConverting
                            ? null
                            : () => _confirmConvertLead(lead),
                        icon: isConverting
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.person_add_alt_1, size: 18),
                        label: Text(
                          isConverting ? 'Converting...' : 'Convert to patient',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (lead.isConverted)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    Icon(
                      Icons.verified,
                      color: theme.colorScheme.secondary,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Converted ${lead.convertedAt ?? ''}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.secondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmConvertLead(MarketingLeadModel lead) async {
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Convert lead'),
            content: Text('Convert ${lead.displayName} into a patient record?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Convert'),
              ),
            ],
          ),
        ) ??
        false;

    if (!confirmed) {
      return;
    }

    await _convertLead(lead);
  }

  Future<void> _convertLead(MarketingLeadModel lead) async {
    try {
      final patient = await ref
          .read(marketingLeadsProvider.notifier)
          .convertLead(lead.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Converted ${lead.displayName} to patient ${patient.fullName}',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  Widget _buildCampaignsTab(MarketingCampaignListState state) {
    final notifier = ref.read(marketingCampaignsProvider.notifier);

    return Column(
      children: [
        _buildCampaignFilters(state, notifier),
        Expanded(child: _buildCampaignList(state, notifier)),
      ],
    );
  }

  Widget _buildCampaignFilters(
    MarketingCampaignListState state,
    MarketingCampaignListNotifier notifier,
  ) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withOpacity(0.05),
            offset: const Offset(0, 2),
            blurRadius: 6,
          ),
        ],
      ),
      child: Column(
        children: [
          TextField(
            controller: _campaignSearchController,
            decoration: InputDecoration(
              hintText: 'Search campaigns by name or code... ',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _campaignSearchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _campaignSearchController.clear();
                        notifier.updateSearch(null);
                      },
                    )
                  : IconButton(
                      icon: const Icon(Icons.arrow_forward),
                      onPressed: () =>
                          notifier.updateSearch(_campaignSearchController.text),
                    ),
            ),
            onSubmitted: notifier.updateSearch,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: state.status,
            decoration: const InputDecoration(
              labelText: 'Campaign status',
              border: OutlineInputBorder(),
            ),
            items: _campaignStatuses.entries
                .map(
                  (entry) => DropdownMenuItem(
                    value: entry.key,
                    child: Text(entry.value),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) {
                notifier.updateStatus(value);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCampaignList(
    MarketingCampaignListState state,
    MarketingCampaignListNotifier notifier,
  ) {
    if (state.isInitialLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null && state.campaigns.isEmpty) {
      return CustomErrorWidget(
        message: state.error!,
        onRetry: () => notifier.load(refresh: true),
      );
    }

    if (state.showEmpty) {
      return _buildEmptyState(
        'No marketing campaigns found',
        Icons.campaign_outlined,
      );
    }

    return RefreshIndicator(
      onRefresh: notifier.refresh,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: state.campaigns.length + (state.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= state.campaigns.length) {
            if (!state.isLoadingMore) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                notifier.loadMore();
              });
            }
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            );
          }

          final campaign = state.campaigns[index];
          return _buildCampaignCard(campaign);
        },
      ),
    );
  }

  Widget _buildCampaignCard(MarketingCampaignModel campaign) {
    final theme = Theme.of(context);
    final statusColor = _statusColor(campaign.status ?? '');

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
                        campaign.campaignName ?? 'Untitled campaign',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        campaign.campaignCode ?? 'No code assigned',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                ),
                Chip(
                  label: Text(campaign.status ?? 'Unknown'),
                  backgroundColor: statusColor.withOpacity(0.12),
                  labelStyle: theme.textTheme.bodySmall?.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _buildMetricChip(
                  'Leads',
                  campaign.leadsCount.toString(),
                  theme,
                ),
                _buildMetricChip(
                  'Conversions',
                  campaign.convertedLeadsCount.toString(),
                  theme,
                ),
                _buildMetricChip(
                  'Conv. Rate',
                  '${campaign.conversionRate.toStringAsFixed(1)}%',
                  theme,
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Platform', campaign.platform?.name ?? '—'),
            _buildInfoRow(
              'Owner',
              campaign.assignedStaff?.displayName ?? 'Unassigned',
            ),
            _buildInfoRow(
              'Period',
              _formatPeriod(campaign.startDate, campaign.endDate),
            ),
            if (campaign.budgetAllocated != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Budget: \$${campaign.budgetAllocated?.toStringAsFixed(2) ?? '0.00'} • Spent: \$${campaign.budgetSpent?.toStringAsFixed(2) ?? '0.00'}',
                  style: theme.textTheme.bodySmall,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyticsTab(
    AsyncValue<MarketingAnalyticsModel> analyticsAsync,
  ) {
    return analyticsAsync.when(
      data: (analytics) => RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(marketingAnalyticsProvider);
          await ref.read(marketingAnalyticsProvider.future);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildAnalyticsHeader('Campaign Performance'),
            _buildAnalyticsGrid([
              _AnalyticsTile(
                title: 'Active Campaigns',
                value: analytics.campaigns.active.toString(),
              ),
              _AnalyticsTile(
                title: 'Paused',
                value: analytics.campaigns.paused.toString(),
              ),
              _AnalyticsTile(
                title: 'Completed',
                value: analytics.campaigns.completed.toString(),
              ),
              _AnalyticsTile(
                title: 'Total',
                value: analytics.campaigns.total.toString(),
              ),
            ]),
            const SizedBox(height: 24),
            _buildAnalyticsHeader('Lead Funnel'),
            _buildAnalyticsGrid([
              _AnalyticsTile(
                title: 'Leads',
                value: analytics.leads.total.toString(),
              ),
              _AnalyticsTile(
                title: 'New',
                value: analytics.leads.newLeads.toString(),
              ),
              _AnalyticsTile(
                title: 'Converted',
                value: analytics.leads.converted.toString(),
              ),
              _AnalyticsTile(
                title: 'Conversion Rate',
                value: '${analytics.leads.conversionRate.toStringAsFixed(1)}%',
              ),
            ]),
            if (analytics.leads.statusBreakdown.isNotEmpty) ...[
              const SizedBox(height: 24),
              _buildAnalyticsHeader('Status Breakdown'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: analytics.leads.statusBreakdown
                    .map(
                      (item) =>
                          Chip(label: Text('${item.status}: ${item.count}')),
                    )
                    .toList(),
              ),
            ],
            if (analytics.topCampaigns.isNotEmpty) ...[
              const SizedBox(height: 24),
              _buildAnalyticsHeader('Top Campaigns'),
              ...analytics.topCampaigns.map(_buildTopCampaignTile),
            ],
            if (analytics.leadSources.isNotEmpty) ...[
              const SizedBox(height: 24),
              _buildAnalyticsHeader('Lead Sources'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: analytics.leadSources
                    .map(
                      (source) => Chip(
                        avatar: const Icon(Icons.campaign_outlined, size: 16),
                        label: Text('${source.source}: ${source.count}'),
                      ),
                    )
                    .toList(),
              ),
            ],
            if (analytics.monthlyTrends.isNotEmpty) ...[
              const SizedBox(height: 24),
              _buildAnalyticsHeader('Monthly Trends'),
              ...analytics.monthlyTrends.map(_buildTrendTile),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => CustomErrorWidget(
        message: error.toString(),
        onRetry: () async {
          ref.invalidate(marketingAnalyticsProvider);
          await ref.read(marketingAnalyticsProvider.future);
        },
      ),
    );
  }

  Widget _buildAnalyticsHeader(String title) {
    final theme = Theme.of(context);
    return Text(
      title,
      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
    );
  }

  Widget _buildAnalyticsGrid(List<_AnalyticsTile> tiles) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 2.2,
      children: tiles
          .map(
            (tile) => Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tile.title,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      tile.value,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildTopCampaignTile(MarketingCampaignSummary summary) {
    final theme = Theme.of(context);
    final statusColor = _statusColor(summary.status ?? '');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(summary.campaignName ?? 'Unnamed campaign'),
        subtitle: Text('Code: ${summary.campaignCode ?? 'n/a'}'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${summary.conversionRate.toStringAsFixed(1)}%',
              style: theme.textTheme.titleMedium?.copyWith(
                color: statusColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text('${summary.convertedLeadsCount}/${summary.leadsCount}'),
          ],
        ),
      ),
    );
  }

  Widget _buildTrendTile(MarketingMonthlyTrend trend) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: const Icon(Icons.calendar_today, size: 20),
        title: Text(trend.month),
        subtitle: Text('Leads: ${trend.leadsCount}'),
        trailing: Text(
          'Conversions: ${trend.conversionsCount}',
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          Expanded(child: Text(value, style: theme.textTheme.bodySmall)),
        ],
      ),
    );
  }

  Widget _buildMetricChip(String label, String value, ThemeData theme) {
    return Chip(
      labelPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      label: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message, IconData icon) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 48,
            color: theme.colorScheme.primary.withOpacity(0.7),
          ),
          const SizedBox(height: 12),
          Text(
            message,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
      case 'new':
        return Colors.green;
      case 'paused':
      case 'contacted':
        return Colors.orange;
      case 'completed':
      case 'converted':
        return Colors.blue;
      case 'lost':
      case 'draft':
        return Colors.grey;
      default:
        return Colors.teal;
    }
  }

  String _formatPeriod(String? start, String? end) {
    if (start == null && end == null) {
      return 'No schedule defined';
    }
    if (start != null && end != null) {
      return '$start → $end';
    }
    return start ?? end ?? '—';
  }

  Future<void> _showCreateLeadDialog(
    MarketingCampaignListState campaignState,
  ) async {
    final formKey = GlobalKey<FormState>();
    final firstNameController = TextEditingController();
    final lastNameController = TextEditingController();
    final emailController = TextEditingController();
    final phoneController = TextEditingController();
    final sourceController = TextEditingController();
    final notesController = TextEditingController();
    String statusKey = 'new';
    MarketingCampaignModel? selectedCampaign;
    bool submitting = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Create lead'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: firstNameController,
                        decoration: const InputDecoration(
                          labelText: 'First name',
                        ),
                        textInputAction: TextInputAction.next,
                        validator: (value) =>
                            (value == null || value.trim().isEmpty)
                            ? 'First name is required'
                            : null,
                      ),
                      TextFormField(
                        controller: lastNameController,
                        decoration: const InputDecoration(
                          labelText: 'Last name',
                        ),
                        textInputAction: TextInputAction.next,
                        validator: (value) =>
                            (value == null || value.trim().isEmpty)
                            ? 'Last name is required'
                            : null,
                      ),
                      TextFormField(
                        controller: emailController,
                        decoration: const InputDecoration(
                          labelText: 'Email (optional)',
                        ),
                        keyboardType: TextInputType.emailAddress,
                      ),
                      TextFormField(
                        controller: phoneController,
                        decoration: const InputDecoration(
                          labelText: 'Phone (optional)',
                        ),
                        keyboardType: TextInputType.phone,
                      ),
                      DropdownButtonFormField<String>(
                        value: statusKey,
                        items: _leadStatuses.entries
                            .map(
                              (entry) => DropdownMenuItem(
                                value: entry.key,
                                child: Text(entry.value),
                              ),
                            )
                            .toList(),
                        decoration: const InputDecoration(labelText: 'Status'),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => statusKey = value);
                          }
                        },
                      ),
                      DropdownButtonFormField<MarketingCampaignModel?>(
                        value: selectedCampaign,
                        items: [
                          const DropdownMenuItem<MarketingCampaignModel?>(
                            value: null,
                            child: Text('No campaign'),
                          ),
                          ...campaignState.campaigns.map(
                            (campaign) =>
                                DropdownMenuItem<MarketingCampaignModel?>(
                                  value: campaign,
                                  child: Text(
                                    campaign.campaignName ??
                                        campaign.campaignCode ??
                                        'Campaign',
                                  ),
                                ),
                          ),
                        ],
                        onChanged: (value) =>
                            setState(() => selectedCampaign = value),
                        decoration: const InputDecoration(
                          labelText: 'Campaign',
                        ),
                      ),
                      TextFormField(
                        controller: sourceController,
                        decoration: const InputDecoration(
                          labelText: 'Source (optional)',
                        ),
                      ),
                      TextFormField(
                        controller: notesController,
                        decoration: const InputDecoration(
                          labelText: 'Notes (optional)',
                        ),
                        minLines: 2,
                        maxLines: 4,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: submitting
                      ? null
                      : () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: submitting
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) {
                            return;
                          }

                          setState(() => submitting = true);

                          final payload = <String, dynamic>{
                            'first_name': firstNameController.text.trim(),
                            'last_name': lastNameController.text.trim(),
                            'email': emailController.text.trim().isEmpty
                                ? null
                                : emailController.text.trim(),
                            'phone': phoneController.text.trim().isEmpty
                                ? null
                                : phoneController.text.trim(),
                            'utm_source': sourceController.text.trim().isEmpty
                                ? null
                                : sourceController.text.trim(),
                            'status': _leadStatuses[statusKey] ?? 'New',
                            'notes': notesController.text.trim().isEmpty
                                ? null
                                : notesController.text.trim(),
                          };

                          if (selectedCampaign != null) {
                            payload['source_campaign_id'] =
                                selectedCampaign!.id;
                            payload['utm_campaign'] =
                                selectedCampaign!.campaignName;
                          }

                          payload.removeWhere((key, value) => value == null);

                          try {
                            await ref
                                .read(marketingLeadsProvider.notifier)
                                .createLead(payload);
                            if (!mounted) return;
                            Navigator.of(context).pop();
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Lead ${payload['first_name']} created',
                                ),
                              ),
                            );
                          } catch (error) {
                            if (!mounted) return;
                            setState(() => submitting = false);
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              SnackBar(content: Text(error.toString())),
                            );
                          }
                        },
                  child: submitting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    sourceController.dispose();
    notesController.dispose();
  }
}

class _AnalyticsTile {
  final String title;
  final String value;

  const _AnalyticsTile({required this.title, required this.value});
}
