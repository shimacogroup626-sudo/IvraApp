import 'package:flutter/material.dart';

import '../utils/color_palette.dart';
import '../utils/icon_library.dart';

class HeaderDecoration extends StatelessWidget {
  final double width;
  final String title;
  Widget? suffixWidget;
  double? top;

  HeaderDecoration({
    super.key,
    required this.width,
    required this.title,
    this.suffixWidget,
    this.top
  });

  @override
  Widget build(BuildContext context) {
    return Container(
        width: width,
        padding: EdgeInsets.only(top: top!=null? top! : 35),
        decoration: const BoxDecoration(
            color: ColorPalette.primaryColor,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(10))
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
          Padding(padding: const EdgeInsets.symmetric(horizontal: 20,vertical: 10),child:
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
            GestureDetector(onTap: (){Navigator.of(context).pop();},child: const Icon(IconLibrary.iconBack, color: ColorPalette.backgroundColor),),
            Text(title, style: const TextStyle(color: ColorPalette.backgroundColor, fontSize: 20),),
            suffixWidget != null? suffixWidget! : const SizedBox()
          ],),
          ),
        ],)// Color del recuadro superior
    );
  }
}

