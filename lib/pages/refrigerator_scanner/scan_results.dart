import 'package:flutter/material.dart';
import 'dart:convert';

class ScanResultsPage extends StatelessWidget {
  final String scanResults;

  const ScanResultsPage({super.key, required this.scanResults});

  @override
  Widget build(BuildContext context) {
    final List<dynamic> items = jsonDecode(scanResults);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Food Item Details'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView.builder(
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 8.0),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      item['name'],
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '${item['menge']} ${item['einheit']}',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
