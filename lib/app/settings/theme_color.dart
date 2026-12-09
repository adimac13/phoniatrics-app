/// Predefined theme color options with labels and IDs.
library;

import 'package:flutter/material.dart';

/// Selectable theme colors used for app gradients and primary swatch blending.
enum ThemeColor {
  red(
    color: Color.fromARGB(255, 223, 108, 127),
    labelPL: 'Czerwony',
    labelENG: 'Red',
    id: 1,
  ),
  blue(
    color: Color.fromARGB(255, 107, 172, 225),
    labelPL: 'Niebieski',
    labelENG: 'Blue',
    id: 2,
  ),
  green(
    color: Color.fromARGB(255, 133, 220, 136),
    labelPL: 'Zielony',
    labelENG: 'Green',
    id: 3,
  ),
  yellow(
    color: Color.fromARGB(255, 237, 226, 129),
    labelPL: 'Żółty',
    labelENG: 'Yellow',
    id: 4,
  ),
  white(color: Colors.white, labelPL: 'Biały', labelENG: 'White', id: 5),
  purple(
    color: Color.fromARGB(255, 212, 138, 225),
    labelPL: 'Fioletowy',
    labelENG: 'Purple',
    id: 6,
  );

  final Color color;
  final String labelPL;
  final String labelENG;
  final int id;

  /// Defines a theme color with its [color], Polish/English labels and [id].
  const ThemeColor({
    required this.color,
    required this.labelPL,
    required this.labelENG,
    required this.id,
  });

  /// Builds a [DropdownMenuEntry] displaying color's icon and label based on [isPolish].
  DropdownMenuEntry toDropdownMenuEntry(bool isPolish) {
    return DropdownMenuEntry(
      value: this,
      label: isPolish ? labelPL : labelENG,
      leadingIcon: Icon(Icons.circle, color: color),
    );
  }
}
