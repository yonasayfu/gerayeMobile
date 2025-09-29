import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/di/injection.dart';

class MyInvoicesPage extends ConsumerWidget {
  const MyInvoicesPage({super.key});

  Future<List<Map<String, dynamic>>> _fetchInvoices() async {
    final dio = getIt<DioClient>();
    final response = await dio.get('/invoices/my');
    final data = response.data;
    if (data is Map && data['data'] is List) {
      return List<Map<String, dynamic>>.from(data['data']);
    }
    if (response.data is List) {
      return List<Map<String, dynamic>>.from(response.data);
    }
    return const [];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Invoices')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _fetchInvoices(),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data ?? const [];
          if (items.isEmpty) {
            return const Center(child: Text('No invoices found.'));
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final inv = items[index];
              final number = (inv['invoice_number'] ?? inv['id'] ?? '').toString();
              final status = (inv['status'] ?? '').toString();
              final total = inv['total']?.toString() ?? inv['amount']?.toString() ?? '';
              return ListTile(
                leading: const Icon(Icons.receipt_long),
                title: Text(number.isEmpty ? 'Invoice' : 'Invoice $number'),
                subtitle: Text([status, total].where((s) => s.isNotEmpty).join(' • ')),
              );
            },
          );
        },
      ),
    );
  }
}

