import 'package:flutter/material.dart';
import 'package:ivra_app/utils/color_palette.dart';
import 'package:ivra_app/utils/texts.dart';
import 'package:ivra_app/utils/icon_library.dart';

class NoDataWidget extends StatelessWidget {
  //final double height;
  String? text;

  NoDataWidget({
    super.key,
    this.text
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height, width: MediaQuery.of(context).size.width,
      color: ColorPalette.thirdColor,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              IconLibrary.iconInfo,
              size: 96,
              color: ColorPalette.primaryColor,
            ),
          const SizedBox(height: 16),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child:
                Text(text != null? text! : Texts.noInfo,
                    style: const TextStyle(fontSize: 20), textAlign: TextAlign.center,)
            ),
          ],
        ),
      ),
    );
  }
}
