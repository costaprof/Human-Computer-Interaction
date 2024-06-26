import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:photo_view/photo_view.dart';
import 'package:flutter/services.dart';
import '../DatenDb/datendb.dart';
import '../DatenDb/model/rezept.dart';

class MeineRezepte extends StatefulWidget {
  const MeineRezepte({super.key});

  @override
  State<MeineRezepte> createState() => _MeineRezepteState();
}

class _MeineRezepteState extends State<MeineRezepte> {
  List<Rezept> rezepte = [];
  @override
  void initState() {
    super.initState();
    refreshOnStart();
  }

  refreshOnStart() async {
    rezepte = await DatenDb().fetchAll();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    var datendb = context.watch<DatenDb>();
    // setState(() {});
    // refreshOnStart();
    Image image1 = Image.memory(
      Uint8List.fromList(rezepte.first.image),
      gaplessPlayback: true,
    );
    if (rezepte.isEmpty) {
      return const SingleChildScrollView(child: Text("meine rezepte!"));
    } else {
      return SizedBox(
          height: 100,
          width: 100,
          child: PhotoView(
            imageProvider: image1.image,
            // imageProvider: image2.image,
          ));
    }
  }
}
