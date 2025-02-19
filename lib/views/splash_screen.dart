/*
@author: Esmeralda Velazquez
@contact: velazquezesmeraldard@gmail.com
 */
import 'package:flutter/material.dart';
import 'package:ivra_app/views/login_screen.dart';
import 'package:another_flutter_splash_screen/another_flutter_splash_screen.dart';

class SplashScreenWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FlutterSplashScreen.fadeIn(
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color.fromRGBO(25, 58, 99, 1), Color.fromRGBO(25, 58, 99, 1)],
      ),
      childWidget: SizedBox(
        height: 250,
        width: 250,
        child: Image.asset("assets/iconoCarga2.gif"),
      ),
      nextScreen: LoginScreen(),
    );
  }
}
