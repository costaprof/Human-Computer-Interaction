import 'package:flutter/material.dart';

class MarktSucheScreen extends StatelessWidget {
  const MarktSucheScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Marktverfügbarkeit'),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            Navigator.pop(context, true);
          },
          child: const Image(
            image: AssetImage('./assets/marktsuche.jpg'),
          ),
        ),
      ),
    );
  }
}
