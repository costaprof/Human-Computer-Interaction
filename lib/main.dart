import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import './models/types.dart';
import './pages/einkaufsliste/einkaufsliste.dart';
import 'pages/home_page.dart';
import './pages/inventar.dart';
import './pages/kochverlauf.dart';
import './pages/meine_rezepte.dart';
import './widgets/bottom_nav_bar.dart';
import './DatenDb/datendb.dart';
import 'search_reciep.dart';
import 'global_vars.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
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
      isSearchReciepPressed.value = false;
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
          title: isHomePage() ? titleAndSearchBtn(title.data!) : title),
      body: Center(
        child: body,
      ),
      bottomNavigationBar: BottomNavBar(onItemSelected: _onIconSelected),

    );
  }

  //-- Widget that has title of Page  + Search Icon
  Widget titleAndSearchBtn(String title) {
    return ValueListenableBuilder(
        valueListenable: isSearchReciepPressed,
        builder: (context, value, _) {
          return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title),
                GestureDetector(
                    onTap: () {
                      //set search value
                      setState(() {
                        isSearchReciepPressed.value =
                            !isSearchReciepPressed.value;
                      });
                    },
                    child: Icon(
                        isSearchReciepPressed.value
                            ? Icons.close
                            : Icons.search,
                        color: Colors.black))
              ]);
        });
  }

  bool isHomePage() {
    return _selectedIndex == 0;
  }
}
