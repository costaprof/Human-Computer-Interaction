import 'package:flutter/material.dart';
import 'package:was_essen/einkaufsliste.dart';
import 'package:was_essen/home_page.dart';
import 'package:was_essen/inventory.dart';
import 'package:was_essen/kochverlauf.dart';
import 'package:was_essen/meine_rezepte.dart';
import 'bottom_nav_bar.dart';
import 'package:provider/provider.dart';
import 'package:was_essen/DatenDb/datendb.dart';
import 'item_carousel.dart';
import 'types.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => DatenDb(),
      child: const WasSollIchEssen(),
    ),
  );
  runApp(const WasSollIchEssen());
}

class WasSollIchEssen extends StatelessWidget {
  const WasSollIchEssen({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Was soll ich essen?',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'Was soll ich essen?'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _selectedIndex = 0;

  void _onIconSelected(int index) {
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
      default:
        body = const HomePage();
        break;
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: body,
      ),
      bottomNavigationBar: BottomNavBar(onItemSelected: _onIconSelected),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}
