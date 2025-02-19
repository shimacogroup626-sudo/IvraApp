import 'package:flutter/material.dart';

class CustomAlertDialog extends StatelessWidget {
  final String title;
  final Widget? content;
  final List<Widget> actions;

  CustomAlertDialog(  { required this.title, required this.content,required this.actions});// modificado para que no requiera el titulo y poder

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      //insetPadding: const EdgeInsets.symmetric(horizontal: 15),
      scrollable: true,
      content: content,
      title: Text(title),
      actions: actions,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0), 
      ),
    );
  }
}

