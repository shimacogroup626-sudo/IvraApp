/*
@autor: Maria Fernanda Pastrano de la Cruz
@contacto: fernandadelacruz1002@gmail.com
@fecha creación: 09-11-2023
 */

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ivra_app/utils/color_palette.dart';
import 'package:ivra_app/views/RecepcionMateriales/captura_materiales_screen.dart';
import 'package:ivra_app/views/RecepcionMateriales/display_screen_temp.dart';
import 'package:ivra_app/widgets/customLongButton.dart';
import 'package:ivra_app/utils/texts.dart';
import 'package:ivra_app/utils/icon_library.dart';

import '../Inventarios/inventoryRecord_Screen.dart';
import 'calidad_screen/status_contenedor.dart';
import 'calidad_screen/table_page.dart';
import 'history_screen/history_page.dart';

class MenuMaterialsReception extends StatefulWidget {
  final List<dynamic> usuarioPermisos;

  const MenuMaterialsReception({super.key,required this.usuarioPermisos});
  @override
  _MenuMaterialsReception createState() => _MenuMaterialsReception();
}

class _MenuMaterialsReception extends State<MenuMaterialsReception>{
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
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight
    ]);
  }
  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: Container(
        color: ColorPalette.backgroundSecondaryColor,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.only(top: 35),
              width:MediaQuery.of(context).size.width/2,
              height:MediaQuery.of(context).size.height,
              decoration: const BoxDecoration(
                color: ColorPalette.primaryColor,
                borderRadius: BorderRadius.horizontal(right: Radius.circular(20)),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [

                  Padding(padding: const EdgeInsets.symmetric(horizontal: 20,vertical: 10),child:
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                    GestureDetector(onTap: (){
                      Navigator.pop(context);
                    },child: const Icon(IconLibrary.iconBack, color: ColorPalette.backgroundColor),),
                    const Text('Recepción de Materiales', style: TextStyle(color: Colors.white, fontSize: 25.0,),),
                    const SizedBox(width: 1,)
                  ],),
                  ),
                  Container(
                    height: MediaQuery.of(context).size.width/2-140,
                    width: MediaQuery.of(context).size.width/2-140,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(365),
                      color: ColorPalette.backgroundColor,),
                    child: Padding(
                      padding: const EdgeInsets.all(10),child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(365),
                        color: ColorPalette.backgroundSecondaryColor,),
                      child: Image.asset("assets/cajas.png",
                        scale: 1200/MediaQuery.of(context).size.width,),),),),
                  const SizedBox()
                ],
              ),
            ),
            Container(
              width:MediaQuery.of(context).size.width/2,
              height:MediaQuery.of(context).size.height,
              color: ColorPalette.backgroundSecondaryColor,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Divider(
                    thickness: 2,
                  ),
                  CustomLongButton(
                    text: 'Por Capturar',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => CapturaMaterial()),
                        //MaterialPageRoute(builder: (context) => InventoryRecords()),
                      );
                    },
                    icon: IconLibrary.iconAddCapture,
                  ),
                  const SizedBox(height: 10),
                  CustomLongButton(
                    text: 'En Proceso',
                    onPressed: () async {
                      SystemChrome.setPreferredOrientations([
                        DeviceOrientation.landscapeLeft,
                        DeviceOrientation.landscapeRight,
                        DeviceOrientation.portraitDown,
                        DeviceOrientation.portraitUp,
                      ]);
                      await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => DisplayPictureScreen()),
                        //MaterialPageRoute(builder: (context) => InventoryRecords()),
                      );
                      SystemChrome.setPreferredOrientations([
                        DeviceOrientation.landscapeLeft,
                        DeviceOrientation.landscapeRight
                      ]);
                    },
                    icon: IconLibrary.iconListInProgres,
                  ),
                  const SizedBox(height: 10),
                  CustomLongButton(
                    text: 'Historico',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const HistoryPage()),
                       // MaterialPageRoute(builder: (context) ()=> InventoryRecords()),
                      );
                    },
                    icon: IconLibrary.iconClock,
                  ),
                  Divider(
                    thickness: 2,
                  ),
                  _calidadMenu(),
                  _usuarioAdministrasdor(),
                ],

              ),

            ),
          ],
        ),
      ),
    );
  }
  Widget _calidadMenu(){
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Divider(
          thickness: 2,
        ),
        Text('Usuario de calidad'),
        SizedBox(height: 10,),

       /* CustomLongButton(
          text: 'Por Capturar',
          onPressed: () {},
          icon: IconLibrary.iconAddCapture,
        ),
        const SizedBox(height: 10),*/

        CustomLongButton(
          text: 'En Proceso',
          onPressed: () async {
            SystemChrome.setPreferredOrientations([
              DeviceOrientation.landscapeLeft,
              DeviceOrientation.landscapeRight,
              DeviceOrientation.portraitDown,
              DeviceOrientation.portraitUp,
            ]);

            Navigator.push(context, MaterialPageRoute(builder: (_) => ProcesoCalidad()));

            SystemChrome.setPreferredOrientations([
              DeviceOrientation.landscapeLeft,
              DeviceOrientation.landscapeRight
            ]);
          },
          icon: IconLibrary.iconListInProgres,
        ),
        const SizedBox(height: 10),
        CustomLongButton(
          text: 'Historico',
          onPressed: () {

          },
          icon: IconLibrary.iconClock,
        ),
        Divider(
          thickness: 2,
        ),
      ],
    );
  } _usuarioAdministrasdor(){
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Divider(
          thickness: 2,
        ),
        Text('Usuario de Administrador'),
        SizedBox(height: 10,),
        /* CustomLongButton(
          text: 'Por Capturar',
          onPressed: () {},
          icon: IconLibrary.iconAddCapture,
        ),
        const SizedBox(height: 10),*/
        CustomLongButton(
          text: 'En Proceso',
          onPressed: () async {
            SystemChrome.setPreferredOrientations([
              DeviceOrientation.landscapeLeft,
              DeviceOrientation.landscapeRight,
              DeviceOrientation.portraitDown,
              DeviceOrientation.portraitUp,
            ]);
            SystemChrome.setPreferredOrientations([
              DeviceOrientation.landscapeLeft,
              DeviceOrientation.landscapeRight
            ]);

          },
          icon: IconLibrary.iconListInProgres,
        ),
        const SizedBox(height: 10),
        CustomLongButton(
          text: 'Historico',
          onPressed: () {

          },
          icon: IconLibrary.iconClock,
        ),
        Divider(
          thickness: 2,
        ),
      ],
    );
  }

}
