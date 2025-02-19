import 'package:flutter/material.dart';

class MyElevatedButtonIcon extends StatelessWidget{
  final String text;
  final Widget iconL;
  final Widget iconR;
  final Function()? onPre;
  final Color colorText;
  final Color colorBackground;
  final Color colorForeground;
  final double size;
  const MyElevatedButtonIcon({
    super.key,
    required this.text,
    required this.iconL,
    required this.iconR,
    required this.onPre,
    required this.colorText,
    required this.colorBackground,
    required this.colorForeground,
    required this.size
  });
  @override
  Widget build(BuildContext context){
    return ElevatedButton.icon(
      onPressed: onPre,
      label:
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(text, style: TextStyle(color: colorText),),
          iconR
        ],
      ),
      icon: iconL,
      style: ElevatedButton.styleFrom(
        backgroundColor: colorBackground,
        foregroundColor: Colors.black,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.0),
          side: const BorderSide(color: Colors.black),
        ),
        fixedSize: Size(double.infinity, size),
      ),
    );
  }
}