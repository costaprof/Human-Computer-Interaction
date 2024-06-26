import 'package:flutter/material.dart';

BoxDecoration getBoxDeco(double radius, Color color) {
  return BoxDecoration(
      border: Border.all(color: color),
      borderRadius: BorderRadius.circular(radius),
      color: color);
}