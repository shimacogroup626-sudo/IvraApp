import 'package:flutter/material.dart';
import '../utils/color_palette.dart';

PreferredSizeWidget myAppBar(String title,Widget? suffixWidget, BuildContext context){
  return AppBar(
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(10))
    ),
    automaticallyImplyLeading: false,
    backgroundColor: ColorPalette.primaryColor,
    title: Text(title),
    actions: [
      suffixWidget ?? const SizedBox()
    ],
    centerTitle: true,
    leading: IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () async {
        Navigator.pop(context);
      },
    ),
  );
}