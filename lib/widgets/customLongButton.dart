import 'package:flutter/material.dart';
import 'package:ivra_app/utils/color_palette.dart';

class CustomLongButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final IconData icon;
  Color? color;

  CustomLongButton({required this.text, required this.onPressed, required this.icon, this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          primary: color == null ? ColorPalette.primaryColor : color,
          onPrimary: ColorPalette.backgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          minimumSize: Size(200, 50),
          elevation: 6,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon),
            SizedBox(width: 8),
            Text(text),
          ],
        ),
      ),
    );
  }
}
