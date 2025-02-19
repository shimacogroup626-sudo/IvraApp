/*
@autor: Fabrizio Moreno Mejía
@contacto: fabriziomm2001@gmail.com
@fecha creación: 17-01-2023
 */
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ivra_app/views/Recepcion/encuesta_satisfaccion_screen.dart';
import 'package:ivra_app/views/Recepcion/recepcion_screen.dart';

import '../../utils/color_palette.dart';
import '../../utils/icon_library.dart';
import '../../widgets/elevated_button_decoration.dart';

class MenuRecepcionScreen extends StatefulWidget{
  MenuRecepcionScreen({Key? key}) : super(key:key);
  @override
  _MenuRecepcionScreen createState() => _MenuRecepcionScreen();
}

class _MenuRecepcionScreen extends State<MenuRecepcionScreen>{

  @override
  void initState(){
    super.initState();
  }
  @override
  void dispose() {
    // Restaura las preferencias de orientación cuando se destruye la pantalla
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }
  @override
  Widget build(BuildContext context){
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    return Scaffold(
        body:
        SingleChildScrollView(
          child: Container(
              color: ColorPalette.backgroundSecondaryColor,
              child: Row(
                children: [
                  Container(
                      width:MediaQuery.of(context).size.width/2,
                      height:MediaQuery.of(context).size.height,
                      padding: const EdgeInsets.only(top: 35),
                      decoration: const BoxDecoration(
                        color: ColorPalette.primaryColor,
                        borderRadius: BorderRadius.horizontal(right: Radius.circular(20))
                      ),
                      child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                        Padding(padding: const EdgeInsets.symmetric(horizontal: 20,vertical: 10),child:
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                          GestureDetector(onTap: irAtras,child: const Icon(IconLibrary.iconBack, color: ColorPalette.backgroundColor),),
                          const Text("Recepción", style: TextStyle(color: ColorPalette.backgroundColor, fontSize: 20),),
                          const SizedBox(width: 1,)
                        ],),
                        ),
                        Container(height: MediaQuery.of(context).size.width/2-140, width: MediaQuery.of(context).size.width/2-140,
                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(365), color: ColorPalette.backgroundColor,),
                          child: Padding(padding: const EdgeInsets.all(10),child: Container(
                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(365), color: ColorPalette.backgroundSecondaryColor,),
                            child: Image.asset("assets/recepcion (2).png",scale: 1200/MediaQuery.of(context).size.width,),),),),
                        const SizedBox(width: 1,)
                      ],)// Color del recuadro superior
                  ),
                  Container(
                      width:MediaQuery.of(context).size.width/2,
                      height:MediaQuery.of(context).size.height,
                      color: ColorPalette.backgroundSecondaryColor,
                      child: Column( mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 35,),
                          Padding(padding: const EdgeInsets.symmetric(horizontal: 40),
                            child: MyElevatedButtonIcon(
                              text: "  Pantalla de recepción",
                              colorText: ColorPalette.backgroundColor,
                              colorBackground: ColorPalette.primaryColor,
                              colorForeground: ColorPalette.textColor,
                              size: 80,
                              iconL: Image.asset("assets/pantalla.png", width: MediaQuery.of(context).size.height/18,),
                              iconR: const Icon(IconLibrary.iconNext, color: ColorPalette.backgroundColor,),
                              onPre: () async {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const EstadoPedidoScreen()),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 30,),
                          Padding(padding: const EdgeInsets.symmetric(horizontal: 40),
                            child: MyElevatedButtonIcon(
                              text: "  Encuesta de satisfacción",
                              colorText: ColorPalette.backgroundColor,
                              colorBackground: ColorPalette.primaryColor,
                              colorForeground: ColorPalette.textColor,
                              size: 80,
                              iconL: Image.asset("assets/satisfaccion.png", width: MediaQuery.of(context).size.height/18,),
                              iconR: const Icon(IconLibrary.iconNext, color: ColorPalette.backgroundColor),
                              onPre: () async {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => EncuestaSatisfaccionScreen()),
                                );
                              },
                            ),
                          ),
                        ],
                      )// Color del recuadro inferior
                  )
                ],
              )
          ),
        )
    );
  }
  void irAtras(){
    Navigator.pop(context);
  }
}

