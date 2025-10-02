import 'package:flutter/material.dart';

void main() {
  runApp(const GerayeMinimalApp());
}

class GerayeMinimalApp extends StatelessWidget {
  const GerayeMinimalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Geraye Healthcare (Minimal)',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E7D32)),
        useMaterial3: true,
      ),
      home: const _Home(),
    );
  }
}

class _Home extends StatelessWidget {
  const _Home();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Geraye Healthcare')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Minimal desktop test build'),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => showDialog(
                context: context,
                builder: (c) => const AlertDialog(
                  title: Text('Hello'),
                  content: Text('Flutter desktop is working!'),
                ),
              ),
              child: const Text('Test Dialog'),
            )
          ],
        ),
      ),
    );
  }
}

