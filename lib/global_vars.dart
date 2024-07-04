import 'package:flutter/material.dart';
import 'models/types.dart';

//Control if Search Btn Clicked on Home Page
var isSearchReciepPressed = ValueNotifier(false);

List<String> units = [
  'teaspoon',
  'tablespoon',
  'cup',
  'ounce',
  'pound',
  'piece',
  'pinch',
  'dash',
  'milliliter',
  'liter',
  'gram',
  'kilogram'
];
