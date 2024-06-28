import 'package:flutter/material.dart';
import '../services/the_meal_db_endpoints.dart';
import '../global_decoration.dart';

class SearchBox extends StatefulWidget {
  final String hintText;
  final TextEditingController controller;
  final Function(List<dynamic> results) onSearchResults;
  final double boxWidth;

  const SearchBox({
    super.key,
    required this.hintText,
    required this.controller,
    required this.onSearchResults,
    required this.boxWidth,
  });

  @override
  State<SearchBox> createState() => _SearchBoxState();
}

class _SearchBoxState extends State<SearchBox> {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.boxWidth,
      child: Column(
        children: [
          if (widget.hintText != "")
            Column(
              children: [
                hintTextWidget(),
                const SizedBox(
                  height: 5,
                )
              ],
            ),
          searchContainer()
        ],
      ),
    );
  }

  Widget hintTextWidget() {
    return Container();
  }

  Widget searchContainer() {
    return Container(
      height: 50,
      width: widget.boxWidth,
      decoration: getBoxDeco(12, Colors.grey),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          const SizedBox(
            width: 10,
          ),
          const Padding(
            padding: EdgeInsets.only(top: 8.0),
            child: Icon(
              Icons.search_outlined,
              size: 20,
              color: Colors.black,
            ),
          ),
          searchTextField(),
        ],
      ),
    );
  }

  Widget searchTextField() {
    return Container(
      color: Colors.transparent,
      height: 50,
      width: widget.boxWidth - 110,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.only(
            left: 8.0,
          ),
          child: TextFormField(
            controller: widget.controller,
            autofocus: false,
            style: const TextStyle(color: Colors.black),
            cursorColor: Colors.grey,
            decoration: const InputDecoration(
              focusedBorder: InputBorder.none,
              enabledBorder: InputBorder.none,
              border: InputBorder.none,
              hintText: "Suche Rezept",
              hintStyle: TextStyle(color: Colors.grey),
            ),
            onChanged: (val) async {
              print('Search term: $val');
              if (val.isNotEmpty) {
                try {
                  final response = await MealApiService().searchMealByName(val);
                  if (response != null && response['meals'] != null) {
                    widget.onSearchResults(response['meals']);
                  } else {
                    widget.onSearchResults([]);
                  }
                } catch (error) {
                  print('Error: $error');
                  widget.onSearchResults([]);
                }
              }
            },
          ),
        ),
      ),
    );
  }
}
