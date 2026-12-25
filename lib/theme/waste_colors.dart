import 'package:flutter/material.dart';

class WasteColors {
  static const labels = [
    'BIODEGRADABLE', 'CARDBOARD', 'GLASS', 'METAL', 'PAPER', 'PLASTIC'
  ];
  static const shortLabels = ['BIO', 'CARD', 'GLASS', 'METAL', 'PAPER', 'PLAST'];
  static const colors = <Color>[
    Color(0xFF8D6E63),
    Color(0xFFFFA000),
    Color(0xFF00ACC1),
    Color(0xFF757575),
    Color(0xFF3949AB),
    Color(0xFFE53935),
  ];
  static const icons = <IconData>[
    Icons.eco,
    Icons.inventory_2,
    Icons.wine_bar,
    Icons.hardware,
    Icons.description,
    Icons.local_drink,
  ];

  static Color of(String label) {
    final i = labels.indexOf(label);
    return i < 0 ? Colors.grey : colors[i];
  }
}