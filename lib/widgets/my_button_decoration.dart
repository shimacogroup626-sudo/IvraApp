import 'package:flutter/material.dart';

class MyButton extends StatelessWidget{
  final Function()? onTap;
  final String text;
  final double padding;
  final double margin;
  final double borderRadius;
  final Color colorText;
  final Color colorButton;
  final Widget? prefixIcon;
  final Widget? suffixIcon;

  const MyButton({
    super.key,
    required this.onTap,
    required this.text,
    required this.padding,
    required this.margin,
    required this.borderRadius,
    required this.colorText,
    required this.colorButton,
    required this.suffixIcon,
    required this.prefixIcon
  });

  @override
  Widget build(BuildContext context){
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(padding),
        margin: EdgeInsets.symmetric(horizontal: margin),
        decoration: BoxDecoration(
            color: colorButton,
            borderRadius: BorderRadius.circular(borderRadius)
        ),
        child: Center(
          child: Row(children: [
            SizedBox(child: prefixIcon,),
            Text(
              text,
              style: TextStyle(
                color: colorText,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            SizedBox(child: suffixIcon,)
          ],
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
          ),
        ),
      ),
    );
  }
}