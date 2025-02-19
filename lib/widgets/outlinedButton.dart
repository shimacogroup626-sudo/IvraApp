import 'package:flutter/material.dart';
import 'package:ivra_app/utils/color_palette.dart';

class OutlinedButtonIVRA extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  double? width;
  Widget? suffixIcon;
  Color? color;
  OutlinedButtonIVRA({required this.text, required this.onPressed, this.width, this.suffixIcon, this.color});

  double widthScreen = 0;
  @override
  Widget build(BuildContext context) {
    widthScreen = MediaQuery.of(context).size.width;
    return OutlinedButton(
      style: ButtonStyle(
        side: MaterialStateProperty.all(BorderSide(
          color: color?? ColorPalette.buttonColorOutilined,
          width: 3.0,
        )),
        shape: MaterialStateProperty.all<RoundedRectangleBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9.0), 
          ),   
        ),
                fixedSize: MaterialStateProperty.all(Size(width != null? width! : widthScreen < 600?  widthScreen/2-59:140,0),),
      ),
      onPressed: () {
        onPressed();
      },
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(
          text,
          style: TextStyle(color: color?? ColorPalette.buttonColorOutilined, fontSize: 12),
        ),
        SizedBox(child: suffixIcon,)
      ],)
    );
  }
}
