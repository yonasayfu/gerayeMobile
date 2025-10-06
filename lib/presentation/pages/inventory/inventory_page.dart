import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../providers/inventory_provider.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/error_widget.dart';
import '../../../data/models/inventory_item_model.dart';
import '../../../data/models/inventory_request_model.dart';
import '../../../core/constants/app_constants.dart';

class InventoryPage extends ConsumerStatefulWidget {
  const InventoryPage({super.key});

  @override
  ConsumerState<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends ConsumerState<InventoryPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _searchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final inventoryState = ref.watch(inventoryListProvider);
    final lowStockItems = ref.watch(lowStockItemsProvider);
    final requestsAsync = ref.watch(inventoryRequestsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        actions: [
          IconButton(
            icon: _isExporting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.download),
            tooltip: 'Export inventory',
            onPressed: _isExporting ? null : _exportInventory,
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showAddItemDialog,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'All Items'),
            Tab(text: 'Low Stock'),
            Tab(text: 'Requests'),
          ],
        ),
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildAllItemsTab(inventoryState),
                _buildLowStockTab(inventoryState, lowStockItems),
                _buildRequestsTab(requestsAsync),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search inventory...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    ref.read(inventoryListProvider.notifier).updateSearch(null);
                  },
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: theme.colorScheme.surfaceVariant.withOpacity(0.5),
        ),
        onChanged: (value) =>
            ref.read(inventoryListProvider.notifier).updateSearch(value),
      ),
    );
  }

  Widget _buildAllItemsTab(InventoryListState state) {
    if (state.isInitialLoad) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null && state.items.isEmpty) {
      return CustomErrorWidget(
        message: state.error!,
        onRetry: () =>
            ref.read(inventoryListProvider.notifier).load(refresh: true),
      );
    }

    if (state.showEmpty) {
      return _buildEmptyState(
        'No inventory items found',
        Icons.inventory_2_outlined,
      );
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(inventoryListProvider.notifier).refresh(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: state.items.length,
        itemBuilder: (context, index) {
          final item = state.items[index];
          return _buildInventoryCard(item, isLowStock: item.isLowStock);
        },
      ),
    );
  }

  Widget _buildLowStockTab(
    InventoryListState state,
    List<InventoryItemModel> lowStockItems,
  ) {
    if (state.isInitialLoad) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null && state.items.isEmpty) {
      return CustomErrorWidget(
        message: state.error!,
        onRetry: () =>
            ref.read(inventoryListProvider.notifier).load(refresh: true),
      );
    }

    if (lowStockItems.isEmpty) {
      return _buildEmptyState('No low stock items', Icons.check_circle_outline);
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(inventoryListProvider.notifier).refresh(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: lowStockItems.length,
        itemBuilder: (context, index) {
          final item = lowStockItems[index];
          return _buildInventoryCard(item, isLowStock: true);
        },
      ),
    );
  }

  Widget _buildRequestsTab(
    AsyncValue<List<InventoryRequestModel>> requestsAsync,
  ) {
    return requestsAsync.when(
      data: (requests) {
        if (requests.isEmpty) {
          return _buildEmptyState(
            'No inventory requests',
            Icons.inbox_outlined,
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(inventoryRequestsProvider);
            await ref.read(inventoryRequestsProvider.future);
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final request = requests[index];
              return _buildRequestCard(request);
            },
          ),
        );
      },
      loading: () => const LoadingWidget(message: 'Loading requests...'),
      error: (error, _) => CustomErrorWidget(
        message: error.toString(),
        onRetry: () => ref.refresh(inventoryRequestsProvider),
      ),
    );
  }

  Widget _buildInventoryCard(
    InventoryItemModel item, {
    bool isLowStock = false,
  }) {
    final theme = Theme.of(context);
    final category = item.category ?? 'General';
    final categoryColor = _getCategoryColor(category);
    final maxValue = item.reorderLevel > 0
        ? (item.reorderLevel * 2).toDouble()
        : (item.quantityOnHand == 0 ? 1 : item.quantityOnHand.toDouble());
    final stockRatio = (item.quantityOnHand / maxValue).clamp(0.0, 1.0);
    final stockPercentage = (stockRatio * 100).clamp(0, 100);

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
                    color: categoryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(_getCategoryIcon(category), color: categoryColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (item.category != null)
                        Text(
                          item.category!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface.withOpacity(0.6),
                          ),
                        ),
                    ],
                  ),
                ),
                if (isLowStock)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'LOW STOCK',
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildInfoTile(
                    title: 'Current Stock',
                    value: '${item.quantityOnHand}',
                    highlight: isLowStock,
                  ),
                ),
                Expanded(
                  child: _buildInfoTile(
                    title: 'Reorder Level',
                    value: '${item.reorderLevel}',
                  ),
                ),
                Expanded(
                  child: _buildInfoTile(title: 'Status', value: item.status),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: stockRatio,
              backgroundColor: theme.colorScheme.surfaceVariant,
              valueColor: AlwaysStoppedAnimation<Color>(
                stockPercentage < 20
                    ? Colors.red
                    : stockPercentage < 50
                    ? Colors.orange
                    : Colors.green,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${stockPercentage.toStringAsFixed(0)}% of optimal capacity',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
            if (item.supplier != null || item.notes != null) ...[
              const SizedBox(height: 12),
              if (item.supplier != null)
                Row(
                  children: [
                    const Icon(Icons.storefront, size: 16),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        item.supplier!.name,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              if (item.notes != null && item.notes!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  item.notes!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
              ],
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _adjustStock(item),
                    icon: const Icon(Icons.edit, size: 16),
                    label: const Text('Adjust'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _requestStock(item),
                    icon: const Icon(Icons.add_shopping_cart, size: 16),
                    label: const Text('Request'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTile({
    required String title,
    required String value,
    bool highlight = false,
  }) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.6),
          ),
        ),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: highlight ? Colors.red : null,
          ),
        ),
      ],
    );
  }

  Widget _buildRequestCard(InventoryRequestModel request) {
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
                        request.item?.name ?? 'Unknown Item',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        request.requester?.fullName ?? 'Requester unavailable',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                ),
                _buildStatusChip(request.status),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildInfoTile(
                    title: 'Quantity Requested',
                    value: '${request.quantityRequested}',
                  ),
                ),
                Expanded(
                  child: _buildInfoTile(
                    title: 'Priority',
                    value: request.priority,
                  ),
                ),
              ],
            ),
            if (request.reason != null && request.reason!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(request.reason!, style: theme.textTheme.bodySmall),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _approveRequest(request),
                    icon: const Icon(Icons.check, size: 16),
                    label: const Text('Approve'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _rejectRequest(request),
                    icon: const Icon(Icons.clear, size: 16),
                    label: const Text('Reject'),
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
      case 'pending':
        color = Colors.orange;
        break;
      case 'approved':
      case 'fulfilled':
      case 'completed':
        color = Colors.green;
        break;
      case 'rejected':
        color = Colors.red;
        break;
      default:
        color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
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

  Widget _buildEmptyState(String message, IconData icon) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 64,
            color: theme.colorScheme.onSurface.withOpacity(0.4),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }

  Color _getCategoryColor(String? category) {
    switch (category?.toLowerCase() ?? '') {
      case 'medical supplies':
        return Colors.blue;
      case 'medications':
        return Colors.green;
      case 'equipment':
        return Colors.purple;
      case 'consumables':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _getCategoryIcon(String? category) {
    switch (category?.toLowerCase() ?? '') {
      case 'medical supplies':
        return Icons.medical_services;
      case 'medications':
        return Icons.medication;
      case 'equipment':
        return Icons.precision_manufacturing;
      case 'consumables':
        return Icons.inventory;
      default:
        return Icons.category;
    }
  }

  void _showAddItemDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Item'),
        content: const Text(
          'Add new item functionality would be implemented here',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _adjustStock(InventoryItemModel item) async {
    final formKey = GlobalKey<FormState>();
    final quantityController = TextEditingController();
    final reasonController = TextEditingController();
    final referenceController = TextEditingController();
    final notesController = TextEditingController();
    String adjustmentType = 'increase';
    bool submitting = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text('Adjust Stock – ${item.name}'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<String>(
                        value: adjustmentType,
                        decoration: const InputDecoration(
                          labelText: 'Adjustment Type',
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'increase',
                            child: Text('Increase'),
                          ),
                          DropdownMenuItem(
                            value: 'decrease',
                            child: Text('Decrease'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => adjustmentType = value);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: quantityController,
                        decoration: const InputDecoration(
                          labelText: 'Quantity',
                          hintText: 'Enter adjustment quantity',
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          final parsed = int.tryParse(value ?? '');
                          if (parsed == null || parsed <= 0) {
                            return 'Enter a positive quantity';
                          }
                          if (adjustmentType == 'decrease' &&
                              parsed > item.quantityOnHand) {
                            return 'Cannot remove more than current stock';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: reasonController,
                        decoration: const InputDecoration(
                          labelText: 'Reason',
                          hintText: 'Why is this adjustment required?',
                        ),
                        maxLines: 2,
                        validator: (value) =>
                            (value == null || value.trim().isEmpty)
                            ? 'Reason is required'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: referenceController,
                        decoration: const InputDecoration(
                          labelText: 'Reference (optional)',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: notesController,
                        decoration: const InputDecoration(
                          labelText: 'Additional notes (optional)',
                        ),
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: submitting
                      ? null
                      : () => Navigator.of(dialogContext).pop(),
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
                          final notifier = ref.read(
                            inventoryListProvider.notifier,
                          );

                          try {
                            final updatedItem = await notifier.adjustStock(
                              item: item,
                              adjustmentType: adjustmentType,
                              quantity: int.parse(
                                quantityController.text.trim(),
                              ),
                              reason: reasonController.text.trim(),
                              referenceNumber:
                                  referenceController.text.trim().isEmpty
                                  ? null
                                  : referenceController.text.trim(),
                              notes: notesController.text.trim().isEmpty
                                  ? null
                                  : notesController.text.trim(),
                            );

                            if (!mounted) return;
                            Navigator.of(dialogContext).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Stock ${adjustmentType == 'increase' ? 'increased' : 'decreased'}: ${updatedItem.quantityOnHand} on hand',
                                ),
                                backgroundColor: Colors.green,
                              ),
                            );
                          } catch (error) {
                            if (!mounted) return;
                            setState(() => submitting = false);
                            ScaffoldMessenger.of(context).showSnackBar(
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

    quantityController.dispose();
    reasonController.dispose();
    referenceController.dispose();
    notesController.dispose();
  }

  Future<void> _requestStock(InventoryItemModel item) async {
    final formKey = GlobalKey<FormState>();
    final quantityController = TextEditingController();
    final purposeController = TextEditingController(
      text: 'Restock ${item.name}',
    );
    final requestNotesController = TextEditingController();
    final internalNotesController = TextEditingController();
    bool submitting = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Request Stock'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: purposeController,
                        decoration: const InputDecoration(labelText: 'Purpose'),
                        validator: (value) =>
                            (value == null || value.trim().isEmpty)
                            ? 'Purpose is required'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: quantityController,
                        decoration: const InputDecoration(
                          labelText: 'Quantity Needed',
                          hintText: 'Enter quantity to request',
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          final parsed = int.tryParse(value ?? '');
                          if (parsed == null || parsed <= 0) {
                            return 'Enter a positive quantity';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: requestNotesController,
                        decoration: const InputDecoration(
                          labelText: 'Request Notes (visible to approver)',
                        ),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: internalNotesController,
                        decoration: const InputDecoration(
                          labelText: 'Internal Notes (optional)',
                        ),
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: submitting
                      ? null
                      : () => Navigator.of(dialogContext).pop(),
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
                          final notifier = ref.read(
                            inventoryListProvider.notifier,
                          );

                          try {
                            await notifier.createRequest(
                              itemId: item.id,
                              quantity: int.parse(
                                quantityController.text.trim(),
                              ),
                              purpose: purposeController.text.trim(),
                              notes: internalNotesController.text.trim().isEmpty
                                  ? null
                                  : internalNotesController.text.trim(),
                              itemNotes:
                                  requestNotesController.text.trim().isEmpty
                                  ? null
                                  : requestNotesController.text.trim(),
                            );

                            if (!mounted) return;
                            Navigator.of(dialogContext).pop();
                            ref.invalidate(inventoryRequestsProvider);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Request submitted for ${item.name}',
                                ),
                                backgroundColor: Colors.green,
                              ),
                            );
                          } catch (error) {
                            if (!mounted) return;
                            setState(() => submitting = false);
                            ScaffoldMessenger.of(context).showSnackBar(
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
                      : const Text('Submit'),
                ),
              ],
            );
          },
        );
      },
    );

    quantityController.dispose();
    purposeController.dispose();
    requestNotesController.dispose();
    internalNotesController.dispose();
  }

  void _approveRequest(InventoryRequestModel request) {
    if (!request.isPending) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Only pending requests can be approved.')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Approve request via web admin – mobile endpoint not yet available.',
        ),
      ),
    );
  }

  void _rejectRequest(InventoryRequestModel request) {
    if (!request.isPending) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Only pending requests can be rejected.')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Reject request via web admin – mobile endpoint not yet available.',
        ),
      ),
    );
  }

  Future<void> _exportInventory() async {
    if (_isExporting) return;

    setState(() => _isExporting = true);

    try {
      final result = await ref
          .read(inventoryListProvider.notifier)
          .exportInventory(format: 'json');

      await result.fold(
        (failure) async {
          if (!mounted) return;
          final message = failure.message ?? 'Failed to export inventory';
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(message)));
        },
        (payload) async {
          final directory = await getApplicationDocumentsDirectory();
          final timestamp = DateTime.now()
              .toIso8601String()
              .replaceAll(':', '-')
              .replaceAll('T', '_')
              .split('.')
              .first;
          final file = File(
            '${directory.path}/inventory_export_$timestamp.json',
          );
          const encoder = JsonEncoder.withIndent('  ');
          await file.writeAsString(encoder.convert(payload));

          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Inventory exported to ${file.path}')),
          );
        },
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to export inventory: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }
}
