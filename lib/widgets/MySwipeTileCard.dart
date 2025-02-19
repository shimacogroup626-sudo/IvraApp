import 'package:flutter/material.dart';
import 'package:ivra_app/utils/color_palette.dart';
import 'package:swipeable_tile/swipeable_tile.dart';

class MySwipeTileCard extends StatelessWidget {
  final Color? colorBasico;
  final Color? colorLR;
  final Color? colorRL;
  final Color? colorFondo;
  final Function onTapLR;
  final Function onTapRL;
  final Widget containerB;
  final Widget containerLR;
  final Widget containerRL;

  final double? radius;
  final double? horizontalPadding;
  final double? verticalPadding;

  final double? opacity;
  final double? blur;
  final double? offset;
  const MySwipeTileCard({
    super.key,
    this.colorBasico,
    this.colorLR,
    this.colorRL,
    this.colorFondo,
    required this.containerB,
    required this.onTapLR,
    required this.onTapRL,
    required this.containerRL,
    required this.containerLR,
    this.radius,
    this.horizontalPadding,
    this.verticalPadding,
    this.blur,
    this.opacity,
    this.offset
  });
  @override
  Widget build(BuildContext context){
    return SwipeableTile.swipeToTriggerCard(
      color: colorBasico != null? colorBasico! : ColorPalette.backgroundColor,
      borderRadius: radius!= null? radius! : 0,
      shadow: BoxShadow(
        color: Colors.black.withOpacity(opacity != null? opacity! : 0.35),
        blurRadius: blur != null? blur! : 0,
        offset: Offset(offset != null? offset! : 0, offset != null? offset! : 0),
      ),
      horizontalPadding: horizontalPadding!= null? horizontalPadding! : 0,
      verticalPadding: verticalPadding!= null? verticalPadding! : 0,
      direction: SwipeDirection.horizontal,
      onSwiped: (direction) {
        if (direction == SwipeDirection.endToStart) {
          print("RL");
          onTapRL();
        } else if (direction == SwipeDirection.startToEnd) {
          print("LR");
          onTapLR();
        }
        // Here call setState to update state
      },
      swipeThreshold: 0.25,
      backgroundBuilder: (context, direction, progress) {
        return AnimatedBuilder(
          animation: progress,
          builder: (context, child) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              color: progress.value > 0.2
                  ? direction == SwipeDirection.endToStart? (colorRL != null? colorRL! : ColorPalette.redColor) :
              (colorLR != null? colorLR! : ColorPalette.yellowColor)
                  : colorFondo ?? ColorPalette.backgroundColor,
              child: Padding(padding:const EdgeInsets.symmetric(horizontal: 5),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                  containerLR, containerRL
                ],
              ),
              )
            );
          },
        );/*
        // You can animate background using the progress
        if (direction == SwipeDirection.endToStart) {
          return AnimatedBuilder(
            animation: progress,
            builder: (context, child) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                color: progress.value > 0.4
                    ? colorRL
                    : colorFondo,
                child: containerRL,
              );
            },
          );
        } else if (direction == SwipeDirection.startToEnd) {
          return AnimatedBuilder(
            animation: progress,
            builder: (context, child) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                color: progress.value > 0.4
                    ? colorLR
                    : colorFondo,
                child: containerLR,
              );
            },
          );
        }
        return Container();*/
      },
      key: UniqueKey(),
      child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: containerB,// Here Tile which will be shown at the top
      ),
    );
  }
}