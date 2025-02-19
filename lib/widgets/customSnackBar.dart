import 'package:flutter/material.dart';
import 'package:ivra_app/utils/color_palette.dart';
import 'package:ivra_app/utils/icon_library.dart';

class CustomSnackBar {
  static void showSuccessSnackBar(BuildContext context, String message) {
    final snackBar = SnackBar(
      duration: const Duration(seconds: 4),
      content: Row(children: <Widget>[
        const Icon(IconLibrary.iconCheck, color: Colors.white,),
        const SizedBox(width: 10,),
        Flexible(child: Text(message))
      ],),
      backgroundColor: ColorPalette.ok,
      behavior: SnackBarBehavior.floating,
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  static void showErrorSnackBar(BuildContext context, String message) {
    final snackBar = SnackBar(
      duration: const Duration(seconds: 4),
      content: Row(children: <Widget>[
      const Icon(IconLibrary.iconError, color: Colors.white,),
        const SizedBox(width: 10,),
        Flexible(child: Text(message))]),
      backgroundColor: ColorPalette.err,
      behavior: SnackBarBehavior.floating,
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  static void showWarningSnackBar(BuildContext context, String message) {
    final snackBar = SnackBar(
      duration: const Duration(seconds: 4),
      content:  Row(children: <Widget>[
        const Icon(IconLibrary.iconWarning, color: ColorPalette.backgroundColor,),
        const SizedBox(width: 10,),
        Flexible(child: Text(message)),
      ]),
      backgroundColor: ColorPalette.accentColor,
      behavior: SnackBarBehavior.floating,
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  static void showInfoSnackBar(BuildContext context, String message) {
    final snackBar = SnackBar(
      duration: const Duration(seconds: 4),
      content: Row(children: <Widget>[
        const Icon(IconLibrary.iconInfo, color: Colors.white,),
        const SizedBox(width: 10),
        Flexible(child: Text(message))
      ]),
      backgroundColor: ColorPalette.secondaryColor,
      behavior: SnackBarBehavior.floating,
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }
}
