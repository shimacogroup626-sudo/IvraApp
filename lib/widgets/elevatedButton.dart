import 'package:flutter/material.dart';
import 'package:ivra_app/utils/color_palette.dart';

class ElevatedButtonIVRA extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  double? width;
  ElevatedButtonIVRA({required this.text, required this.onPressed, this.width});

  double widthScreen = 0;
  @override
  Widget build(BuildContext context) {
    widthScreen = MediaQuery.of(context).size.width;
    return ElevatedButton(
      style: ButtonStyle(
        backgroundColor: MaterialStateProperty.all(ColorPalette.primaryColor),
        shape: MaterialStateProperty.all<RoundedRectangleBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9.0), 
          ),
        ),
        fixedSize: MaterialStateProperty.all(Size(width != null? width! : widthScreen < 600?  widthScreen/2-60:140,0),),
      ),
      onPressed: () {
        onPressed();
      },
      child: Text(
        text,
        style: const TextStyle(color: ColorPalette.backgroundColor),
      ),
    );
  }
}
