
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

showMyAlertDialog (BuildContext context, Widget widget) {
  showDialog(context: context, barrierDismissible: false,
      builder:(BuildContext context){
        return StatefulBuilder(
            builder: (BuildContext context, StateSetter setState)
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