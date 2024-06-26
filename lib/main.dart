import 'package:flutter/material.dart';
import 'package:was_essen/pages/einkaufsliste/einkaufsliste.dart';
import 'package:was_essen/pages/home_page.dart';
import 'package:was_essen/pages/inventar.dart';
import 'pages/kochverlauf.dart';
import 'pages/meine_rezepte.dart';

// import 'package:was_essen/meine_rezepte.dart';
import 'widgets/bottom_nav_bar.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Was soll ich essen?',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _selectedIndex = 0;

  void _onItemSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    switch (_selectedIndex) {
      case 0:
        body = const HomePage();
        break;
      case 1:
        body = const Center(child: Einkaufsliste());
        break;
      case 2:
        body = const Center(child: Inventar());
        break;
      case 3:
        body = const Center(child: KochVerlauf());
        break;
      case 4:
        body = const Center(child: MeineRezepte());
        break;
      case 4:
        body = const Center(child: Text('MeineRezepte()'));
        break;
      default:
        body = const HomePage();
        break;
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text("Was soll ich essen?"),
      ),
      body: Center(
        child: body,
      ),
      bottomNavigationBar: BottomNavBar(onItemSelected: _onItemSelected),
    );
  }
}
