import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/api_key.dart';
import '../../constants/theme.dart';
import './scan_results.dart';
import '../../services/gpt_service.dart';

class RefrigeratorScannerPage extends StatefulWidget {
  const RefrigeratorScannerPage({super.key});

  @override
  State<RefrigeratorScannerPage> createState() =>
      _RefrigeratorScannerPageState();
}

class _RefrigeratorScannerPageState extends State<RefrigeratorScannerPage> {
  final apiService = OpenAIService(apiKey: OPENAI_API_KEY);
  File? _selectedImage;
  String scanResults = '';
  bool scanning = false;
  bool detailsLoading = false;

  final bool useMockData = true;

  // for later use
  Future<void> _pickImage(ImageSource source) async {
    final pickedFile =
        await ImagePicker().pickImage(source: source, imageQuality: 50);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  Future<Uint8List> _loadAssetImage(String assetPath) async {
    final byteData = await rootBundle.load(assetPath);
    return byteData.buffer.asUint8List();
  }

  Future<void> _scanFoodItem() async {
    setState(() {
      scanning = true;
    });
    try {
      String scanResults;
      if (useMockData) {
        scanResults = '''
      [
        {"listID": 1, "zutatID": 101, "name": "Apple", "einheit": "pcs", "menge": 2.0, "erledigt": false},
        {"listID": 1, "zutatID": 102, "name": "Banana", "einheit": "pcs", "menge": 5.0, "erledigt": false},
        {"listID": 1, "zutatID": 103, "name": "Carrot", "einheit": "kg", "menge": 1.0, "erledigt": false},
        {"listID": 1, "zutatID": 104, "name": "Tomato", "einheit": "pcs", "menge": 3.0, "erledigt": false},
        {"listID": 1, "zutatID": 105, "name": "Broccoli", "einheit": "kg", "menge": 0.5, "erledigt": false},
        {"listID": 1, "zutatID": 106, "name": "Chicken Breast", "einheit": "kg", "menge": 2.0, "erledigt": false},
        {"listID": 1, "zutatID": 107, "name": "Milk", "einheit": "liters", "menge": 1.5, "erledigt": false},
        {"listID": 1, "zutatID": 108, "name": "Eggs", "einheit": "dozen", "menge": 1.0, "erledigt": false},
        {"listID": 1, "zutatID": 109, "name": "Cheese", "einheit": "kg", "menge": 0.3, "erledigt": false},
        {"listID": 1, "zutatID": 110, "name": "Bread", "einheit": "loaves", "menge": 2.0, "erledigt": false}
      ]
      ''';
      } else {
        Uint8List imageBytes;
        if (_selectedImage != null) {
          imageBytes = await _selectedImage!.readAsBytes();
        } else {
          imageBytes = await _loadAssetImage('assets/food_to_scan.jpg');
        }

        final response = await apiService.getChatCompletionWithImage(
          'data:image/png;base64,${base64Encode(imageBytes)}',
        );

        scanResults = response;
      }

      // Validate JSON format
      try {
        jsonDecode(scanResults);
      } catch (e) {
        throw const FormatException("Invalid JSON format");
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ScanResultsPage(
            scanResults: scanResults,
          ),
        ),
      );
    } catch (error) {
      _showErrorSnackBar(error);
    } finally {
      setState(() {
        scanning = false;
      });
    }
  }

  void _showErrorSnackBar(Object error) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(error.toString()),
      backgroundColor: Colors.red,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Refrigerator Scanner'),
      ),
      body: Column(
        children: <Widget>[
          const SizedBox(height: 30),
          _selectedImage == null
              ? SizedBox(
                  height: MediaQuery.of(context).size.height * 0.5,
                  child: Image.asset('assets/food_to_scan.jpg'),
                )
              : Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration:
                        BoxDecoration(borderRadius: BorderRadius.circular(20)),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Image.file(
                          _selectedImage!,
                          fit: BoxFit.cover,
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
          Stack(
            children: [
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.2,
                width: double.infinity,
              ),
            ],
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: themeColor,
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            onPressed: () {
              _scanFoodItem();
            },
            child: const Text(
              'SCAN',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
