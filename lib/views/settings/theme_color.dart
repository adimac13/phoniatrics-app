import 'package:flutter/material.dart';

enum ThemeColor{
  red (
    color: Color.fromARGB(255, 223, 108, 127),
    labelPL: 'Czerwony',
    labelENG: 'Red',
  ),
  blue(
    color: Colors.blue,
    labelPL: 'Niebieski',
    labelENG: 'Blue',
  ),
  green(
    color: Colors.green,
    labelPL: 'Zielony',
    labelENG: 'Green',
  ),
  yellow(
    color: Colors.yellow,
    labelPL: 'Żółty',
    labelENG: 'Yellow',
  ),
  white(
    color: Colors.white,
    labelPL: 'Biały',
    labelENG: 'White',
  ),
  purple(
    color: Colors.purple,
    labelPL: 'Fioletowy',
    labelENG: 'Purple',
  );

  final Color color;
  final String labelPL;
  final String labelENG;

  const ThemeColor({
    required this.color,
    required this.labelPL,
    required this.labelENG,
  });

  DropdownMenuEntry toDropdownMenuEntry(bool isPolish) {
    return DropdownMenuEntry(
      value: color,
      label: isPolish ? labelPL : labelENG,
      leadingIcon: Icon(Icons.circle, color: color),
    );
  }
}