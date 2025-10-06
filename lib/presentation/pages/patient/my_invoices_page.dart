import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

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
              final number = (inv['invoice_number'] ?? inv['id'] ?? '')
                  .toString();
              final status = (inv['status'] ?? '').toString();
              final total =
                  inv['total']?.toString() ?? inv['amount']?.toString() ?? '';
              return ListTile(
                leading: const Icon(Icons.receipt_long),
                title: Text(number.isEmpty ? 'Invoice' : 'Invoice $number'),
                subtitle: Text(
                  [status, total].where((s) => s.isNotEmpty).join(' • '),
                ),
                trailing: const Icon(Icons.open_in_new_rounded),
                onTap: () => _openInvoice(context, inv),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _openInvoice(
    BuildContext context,
    Map<String, dynamic> invoice,
  ) async {
    final rawUrl =
        invoice['download_url'] ??
        invoice['pdf_url'] ??
        invoice['url'] ??
        invoice['link'];
    if (rawUrl is! String || rawUrl.isEmpty) {
      _showUnavailableMessage(context);
      return;
    }

    final uri = Uri.tryParse(rawUrl);
    if (uri == null) {
      _showUnavailableMessage(context);
      return;
    }

    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched) {
      _showUnavailableMessage(context);
    }
  }

  void _showUnavailableMessage(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Invoice download link unavailable.')),
    );
  }
}
