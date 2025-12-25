import 'package:flutter/material.dart';

class Texts extends StatelessWidget {
  final String text;
  final double font_size;

  const Texts({
    Key? key,
    required this.text,
    required this.font_size
  }) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: font_size,
          fontFamily: 'InknutAntiqua'),
    );
  }
}
