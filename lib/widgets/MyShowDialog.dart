
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

Future<T?> myShowDialog<T extends Object?> (Widget widget, BuildContext context){
  return showDialog(context: context, barrierDismissible: false,
      builder:(BuildContext context){
        return StatefulBuilder(
            builder: (BuildContext context, StateSetter setState1)
            {
              return ScaffoldMessenger(child: Builder(
                builder: (context) => Scaffold(
                    backgroundColor: Colors.transparent,
                    body: widget
                ),
              )
              );
            }
        );
      });
}