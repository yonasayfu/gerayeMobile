import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/di/injection.dart';

class MyDocumentsPage extends ConsumerWidget {
  const MyDocumentsPage({super.key});

  Future<List<Map<String, dynamic>>> _fetchDocuments() async {
    final dio = getIt<DioClient>();
    final response = await dio.get('/documents/my');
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
      appBar: AppBar(title: const Text('My Documents')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _fetchDocuments(),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data ?? const [];
          if (items.isEmpty) {
            return const Center(child: Text('No documents found.'));
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final doc = items[index];
              final title = (doc['title'] ?? 'Document').toString();
              final type = (doc['document_type'] ?? '').toString();
              final date = (doc['document_date'] ?? '').toString();
              return ListTile(
                leading: const Icon(Icons.description_outlined),
                title: Text(title),
                subtitle: Text([type, date].where((s) => s.isNotEmpty).join(' • ')),
                onTap: () {},
              );
            },
          );
        },
      ),
    );
  }
}

