import 'package:flutter/material.dart';
import 'bottom_nav_bar.dart';
import 'item_carousel.dart';
import 'types.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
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

  final List<Recipe> _recipes = [
    Recipe(
        name: 'Burger',
        imageUrl:
            'https://img.chefkoch-cdn.de/rezepte/452791137770019/bilder/1519646/crop-642x428/all-american-burger.jpg'),
    Recipe(
        name: 'Recipe 2',
        imageUrl:
            'https://img.chefkoch-cdn.de/rezepte/1124231218724962/bilder/529207/crop-642x428/snickers-salat.jpg'),
    Recipe(
        name: 'Recipe 3',
        imageUrl:
            'https://img.chefkoch-cdn.de/rezepte/289591107806145/bilder/936384/crop-642x428/blaetterteigschnecken.jpg'),
    Recipe(
        name: 'recipe 4',
        imageUrl:
            'https://img.chefkoch-cdn.de/rezepte/820791186571522/bilder/1462382/crop-642x428/blaetterteig-tomaten-quadrate.jpg'),
    Recipe(
        name: 'recipe 5',
        imageUrl:
            'https://img.chefkoch-cdn.de/rezepte/1367341241598798/bilder/967472/crop-642x428/mini-party-quiches.jpg'),
    Recipe(
        name: 'Burger',
        imageUrl:
            'https://img.chefkoch-cdn.de/rezepte/452791137770019/bilder/1519646/crop-642x428/all-american-burger.jpg'),
    Recipe(
        name: 'Recipe 2',
        imageUrl:
            'https://img.chefkoch-cdn.de/rezepte/1124231218724962/bilder/529207/crop-642x428/snickers-salat.jpg'),
    Recipe(
        name: 'Recipe 3',
        imageUrl:
            'https://img.chefkoch-cdn.de/rezepte/289591107806145/bilder/936384/crop-642x428/blaetterteigschnecken.jpg'),
    Recipe(
        name: 'recipe 4',
        imageUrl:
            'https://img.chefkoch-cdn.de/rezepte/820791186571522/bilder/1462382/crop-642x428/blaetterteig-tomaten-quadrate.jpg'),
    Recipe(
        name: 'recipe 5',
        imageUrl:
            'https://img.chefkoch-cdn.de/rezepte/1367341241598798/bilder/967472/crop-642x428/mini-party-quiches.jpg')
  ];

  void _onItemClicked(String itemName) {
    print('Item clicked: $itemName');
  }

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
        body = ItemCarousel<Recipe>(
          title: 'Klassiker',
          items: _recipes,
          onItemClicked: _onItemClicked,
        );
        break;
      case 1:
        body = const Center(child: Text('Shopping List'));
        break;
      case 2:
        body = const Center(child: Text('Plan'));
        break;
      case 3:
        body = const Center(child: Text('My Kitchen'));
        break;
      default:
        body = ItemCarousel<Recipe>(
          title: 'Klassiker',
          items: _recipes,
          onItemClicked: _onItemClicked,
        );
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
      bottomNavigationBar: BottomNavBar(onItemSelected: _onItemSelected),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}
