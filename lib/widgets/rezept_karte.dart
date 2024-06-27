import 'package:flutter/material.dart';
import 'package:styled_widget/styled_widget.dart';
import '../DatenDb/model/rezept.dart'; // Update the path accordingly
import 'dart:typed_data';

class RezeptKarte extends StatelessWidget {
  final Rezept rezept;

  const RezeptKarte({super.key, required this.rezept});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
      ),
      elevation: 8.0,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: rezept.image is Uint8List
                  ? Image.memory(
                      rezept.image,
                      height: 200,
                      fit: BoxFit.cover,
                    ).center()
                  : Image.network(
                      rezept.image,
                      height: 200,
                      fit: BoxFit.cover,
                    ).center(),
            ),
            const SizedBox(height: 16.0),
            Text(
              rezept.name,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ).padding(bottom: 8),
            Text(
              'Bewertung: ${rezept.bewertung}',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ).padding(bottom: 4),
            Text(
              'Notizen: ${rezept.notizen}',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ).padding(bottom: 8),
            const Text(
              'Zubereitung:',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ).padding(bottom: 4),
            Text(
              rezept.zubereitung,
              style: const TextStyle(fontSize: 16),
            ).padding(bottom: 8),
          ],
        ),
      ),
    );
  }
}
