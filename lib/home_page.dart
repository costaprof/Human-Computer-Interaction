import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:was_essen/DatenDb/datendb.dart';
import 'package:was_essen/DatenDb/model/rezept.dart';
import 'package:photo_view/photo_view.dart';

import 'item_carousel.dart';
import 'types.dart';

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

// final Image image = Image.asset('../../assets/all-american-burger.webp');
// String imgString = Utility.base64String(
//     File('/mnt/Windoof/Users/alexa/Downloads/all-american-burger.webp').readAsBytesSync());
/*Future<Uint8List> readFile() async{
  ByteData byteData = await rootBundle.load('assets/all-american-burger.webp');
  return byteData.buffer.asUint8List();
}*/

void _onItemClicked(String itemName) {
  print('Item clicked: $itemName');
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Future<List<Rezept>>? futureTodos;
  // final datendb = DatenDb();
  // List<Rezept> rezepte = [];
  // String imgString = "";
  // Uint8List? bytes;

  @override
  void initState() {
    super.initState();
    // fetchTodos();
  }

  // fetchTodos() async {
  //   final ByteData data1 =
  //       await rootBundle.load('assets/all-american-burger.webp');
  //   Uint8List bytes = data1.buffer.asUint8List();
  //   datendb.addRezept(name: 'name', image: bytes);
  //   await datendb.fetchAll();
  //   setState(() {});
  // }

  // _getBytes() async {
  //   final ByteData data =
  //       await rootBundle.load('assets/all-american-burger.webp');
  //   Uint8List bytes = data.buffer.asUint8List();
  //   datendb.addRezept(name: 'name', image: bytes);
  //   // imgString = Utility.base64String(_bytes);
  //   // bytes = _bytes;
  // }

  @override
  Widget build(BuildContext context) {
    // if(rezepte.isNotEmpty){
    //   Image image2 = Image.memory(
    //       Uint8List.fromList(rezepte[0].image));
    // }
    // Image image1 = rezept.image;
    return SingleChildScrollView(
      child: Column(
        children: [
          ItemCarousel<Recipe>(
            title: 'Klassiker',
            items: _recipes,
            onItemClicked: _onItemClicked,
          ),
          ItemCarousel<Recipe>(
            title: 'Vegane Woche',
            items: _recipes,
            onItemClicked: _onItemClicked,
          ),
          ItemCarousel<Recipe>(
            title: 'Dessert',
            items: _recipes,
            onItemClicked: _onItemClicked,
          ),
        ],
      ),
    );
  }
}
