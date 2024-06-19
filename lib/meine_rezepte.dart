import 'package:flutter/material.dart';
import 'package:was_essen/Zutat.dart';
import 'package:was_essen/Rezept.dart';


List<Map<String, dynamic>> _allusers = [

];
class MeineRezepte extends StatelessWidget {
  const MeineRezepte({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text ('Search bar'),
        centerTitle: true,
        backgroundColor: Colors.blue[600],
      ),
      body: ListView.builder(
        itemCount: 10,
        itemBuilder: (context, index) {
          return Card(
            child: ListTile(
              title: Text('Recipe $index'),
              subtitle: Text('Description of recipe $index'),
              leading: const Icon(Icons.fastfood),
              trailing: const Icon(Icons.more_vert),
              onTap: () {},
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: Colors.blue[600],
        child: const Icon(Icons.add),
      ),
    );
  }
}
