import 'package:flutter/material.dart';
import 'package:ivra_app/utils/color_palette.dart';

ElevatedButton elevatedButtonWithIcon(
  IconData icon,
  String title,
  String description,
  VoidCallback onPressed,
  Color iconColor,
) {
  return ElevatedButton.icon(
    onPressed: onPressed,
    style: ButtonStyle(
      padding: MaterialStateProperty.all<EdgeInsetsGeometry>(
        const EdgeInsets.fromLTRB(8, 8, 8, 0),
      ),
      shape: MaterialStateProperty.all<RoundedRectangleBorder>(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.0),
        ),
      ),
      minimumSize: MaterialStateProperty.all<Size>(
        const Size(double.infinity, 80),
        
      ),
      backgroundColor: MaterialStateProperty.all<Color>(
        ColorPalette.backgroundColor,
      ),
      elevation: MaterialStateProperty.all<double>(5),
    ),
    icon: Icon(
      icon,
      color: iconColor,
    ),
    label: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: iconColor,
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            description,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
        ),
      ],
    ),
  );
}
