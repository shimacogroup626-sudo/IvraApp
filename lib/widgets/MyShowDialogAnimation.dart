

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

Future<T?> myShowDialogAnimation<T extends Object?> (Widget widget, BuildContext context, Offset position,Size size){
  return showGeneralDialog(
  barrierColor: Colors.black.withOpacity(0.5),
  transitionBuilder: (context2, a1, a2, widget) {
    final cardPosition = position;
    final cardSize = size;
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    final initialPosition = Offset(
      cardPosition.dx +screenWidth/2,
      cardPosition.dy + 20,
    );

    final dialogWidth = screenWidth;
    final dialogHeight = screenHeight;

    final transitionPosition = Offset(
      initialPosition.dx - dialogWidth / 2,
      initialPosition.dy - dialogHeight / 2,
    );

    return Transform.translate(
      offset: Offset(
        transitionPosition.dx * (1 - a1.value),
        transitionPosition.dy * (1 - a1.value),
      ),
      child: Transform.scale(scaleY: (cardSize.width*a1.value)/cardSize.width,
        child: Opacity(
        opacity: a1.value,
        child: widget
      ),
      ));
    },
  transitionDuration: const Duration(milliseconds: 200),
  barrierDismissible: true,
  barrierLabel: '',
  context: context,
  pageBuilder: (context, animation1, animation2) {
      return widget;
    },
  );
}