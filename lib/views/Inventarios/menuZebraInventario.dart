/*
@autor: Esmeralda Velazquez
@contacto: velazquezesmeraldard@gmail.com
@fecha creación: 28-11-2023
*/
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ivra_app/utils/color_palette.dart';
import 'package:ivra_app/views/Inventarios/menuInventarioHistorico_screen.dart';
import 'package:ivra_app/views/Inventarios/zebraCountTwoMenu_screen.dart';
import 'package:ivra_app/views/Inventarios/zebraDiferenciasMenu_screen.dart';
import 'package:ivra_app/widgets/customLongButton.dart';
import 'package:ivra_app/views/Inventarios/zebraEscaner_Screen.dart';
import 'package:ivra_app/utils/texts.dart';
import 'package:ivra_app/utils/icon_library.dart';
import 'package:ivra_app/widgets/loadingDialog.dart';

import '../../controllers/InventarioController/almacenProvider.dart';
import '../../controllers/InventarioController/ubicacionProvider.dart';
import '../../models/InventarioModels/almacen.dart';
import '../../models/InventarioModels/ubicacion.dart';
import '../../widgets/customSnackBar.dart';
import '../../widgets/elevated_button_decoration.dart';
import '../../widgets/handleException.dart';
import 'inventoryRecord_Screen.dart';

class MenuZebraInventario extends StatefulWidget {
  const MenuZebraInventario({super.key});

  @override
  _MenuZebraInventario createState() => _MenuZebraInventario();
}

class _MenuZebraInventario extends State<MenuZebraInventario> {

  @override
  void initState() {
    super.initState();
  }
  List<Almacen> almacenesWS = [];
  List<Ubicacion> ubicacionesWS = [];
  List<String> sugerenciasFiltradas = [];
  final connectionExceptionHandler = ConnectionExceptionHandler();
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    print(size);
    if(size.width < 370 && size.height < 600 || size.height < 370 && size.width < 600){
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitDown,
        DeviceOrientation.portraitUp,
      ]);
      return bodyPortrait();
    }else{
      return OrientationBuilder(
        builder: (context, orientation) {
          SystemChrome.setPreferredOrientations([
            DeviceOrientation.landscapeLeft,
            DeviceOrientation.landscapeRight,
          ]);
          return bodyLandscape();
        },
      );
    }
  }
  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }
  Widget bodyLandscape(){
    return Scaffold(body: Container(
      color: ColorPalette.backgroundSecondaryColor,
      child: Row(
        children: [
          Container(
              padding: const EdgeInsets.only(top: 35),
              decoration: const BoxDecoration(
                  color: ColorPalette.primaryColor,
                  borderRadius: BorderRadius.horizontal(right: Radius.circular(20))
              ),
              width:MediaQuery.of(context).size.width/2, height:MediaQuery.of(context).size.height,
              child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                Padding(padding: const EdgeInsets.all(10), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                  GestureDetector(onTap: (){Navigator.of(context).pop();},child: const Icon(IconLibrary.arrowBack, color: ColorPalette.backgroundColor, size: 25,),),
                  const Text(Texts.inventoryScan, style: TextStyle(color: ColorPalette.backgroundColor),),
                  const SizedBox()
                ],),),
                Container(
                  margin: const EdgeInsets.only(bottom: 20.0),
                  child: Image.asset(
                    'assets/InventarioMenu.png',
                    scale: 1000/MediaQuery.of(context).size.height,
                  ),
                ),
                const SizedBox()
              ],)),
          Container(
              padding: const EdgeInsets.only(top: 35),
              color: ColorPalette.backgroundSecondaryColor,
              width:MediaQuery.of(context).size.width/2, height:MediaQuery.of(context).size.height,
              child: Column(mainAxisAlignment: MainAxisAlignment.center,children: [
                Padding(padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: MyElevatedButtonIcon(
                    text: Texts.inventoryRegistry, colorText: ColorPalette.backgroundColor,
                    colorBackground: ColorPalette.primaryColor, colorForeground: ColorPalette.textColor,
                    size: 80,
                    iconL: Image.asset("assets/inventario.png", scale: 3,),
                    iconR: const Icon(IconLibrary.iconNext, color: ColorPalette.backgroundColor),
                    onPre: () async {
                      LoadingDialog.showLoadingDialog(context, Texts.loadingData);
                      await getAlmacenes();
                      if(ubicacionesWS.isNotEmpty && almacenesWS.isNotEmpty && sugerenciasFiltradas.isNotEmpty){
                        LoadingDialog.hideLoadingDialog(context);
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>  InventoryRecords(almacenesWS: almacenesWS, sugerenciasFiltradas: sugerenciasFiltradas, ubicacionesWS: ubicacionesWS,)),
                        );
                        almacenesWS = [];
                        ubicacionesWS = [];
                        sugerenciasFiltradas = [];
                      }else{
                        CustomSnackBar.showErrorSnackBar(context, Texts.errorGettingData);
                      }
                    },
                  ),
                ),
                const SizedBox(height: 30,),
                Padding(padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: MyElevatedButtonIcon(
                    text: Texts.processInventories,
                    colorText: ColorPalette.backgroundColor,
                    colorBackground: ColorPalette.primaryColor,
                    colorForeground: ColorPalette.textColor,
                    size: 80,
                    iconL: Image.asset("assets/inventarioProceso.png", scale: 3,),
                    iconR: const Icon(IconLibrary.iconNext, color: ColorPalette.backgroundColor),
                    onPre: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>  ZebraCountTwoMenuScreen()),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 30,),
                Padding(padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: MyElevatedButtonIcon(
                    text: Texts.differenceResolution,
                    colorText: ColorPalette.backgroundColor,
                    colorBackground: ColorPalette.primaryColor,
                    colorForeground: ColorPalette.textColor,
                    size: 80,
                    iconL: Image.asset("assets/formas.png", scale: 3,),
                    iconR: const Icon(IconLibrary.iconNext, color: ColorPalette.backgroundColor),
                    onPre: (){
                      Navigator.push(context, MaterialPageRoute(
                          builder: (context) => const ZebraDiferenciasMenuScreen())
                      );
                    },
                  ),
                ),
                const SizedBox(height: 30,),
                Padding(padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: MyElevatedButtonIcon(
                    text: Texts.inventoryHistory,
                    colorText: ColorPalette.backgroundColor,
                    colorBackground: ColorPalette.primaryColor,
                    colorForeground: ColorPalette.textColor,
                    size: 80,
                    iconL: Image.asset("assets/inventarioHistorico.png", scale: 3,),
                    iconR: const Icon(IconLibrary.iconNext, color: ColorPalette.backgroundColor),
                    onPre: (){
                      Navigator.push(context, MaterialPageRoute(
                          builder: (context) => const MenuInventarioHistoricoScreen())
                      );
                    },
                  ),
                ),
              ],)),
        ],
      ),
    ),);
  }
  Widget bodyPortrait(){
    return Scaffold(body: Container(
      color: ColorPalette.backgroundSecondaryColor,
      child: Column(
        children: [
          Container(
              padding: const EdgeInsets.only(top: 35),
              decoration: const BoxDecoration(
                  color: ColorPalette.primaryColor,
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(20))
              ),
              width:MediaQuery.of(context).size.width, height:MediaQuery.of(context).size.height/2,
              child: Column(children: [
                Padding(padding: const EdgeInsets.all(10), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                  GestureDetector(onTap: (){Navigator.of(context).pop();},child: const Icon(IconLibrary.arrowBack, color: ColorPalette.backgroundColor, size: 25,),),
                  const Text(Texts.inventoryScan, style: TextStyle(color: ColorPalette.backgroundColor),),
                  const SizedBox()
                ],),),
                Container(
                  margin: const EdgeInsets.only(bottom: 20.0),
                  child: Image.asset(
                    'assets/InventarioMenu.png',
                    scale: 1000/MediaQuery.of(context).size.height,
                  ),
                ),
              ],)),
          Container(
              padding: const EdgeInsets.only(top: 35),
              color: ColorPalette.backgroundSecondaryColor,
              width:MediaQuery.of(context).size.width, height:MediaQuery.of(context).size.height/2,
              child: Column(mainAxisAlignment: MainAxisAlignment.spaceEvenly,children: [
                CustomLongButton(
                  onPressed: () async {
                    LoadingDialog.showLoadingDialog(context, Texts.loadingData);
                    await getAlmacenes();
                    LoadingDialog.hideLoadingDialog(context);
                    if(ubicacionesWS.isNotEmpty && almacenesWS.isNotEmpty && sugerenciasFiltradas.isNotEmpty){
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>  ZebraScannerProducts(almacenesWS: almacenesWS, sugerenciasFiltradas: sugerenciasFiltradas,
                              ubicacionesWS: ubicacionesWS,)),
                      );
                      almacenesWS = [];
                      ubicacionesWS = [];
                      sugerenciasFiltradas = [];
                    }else{
                      CustomSnackBar.showErrorSnackBar(context, Texts.errorGettingData);
                    }
                  },
                  text: Texts.initCountOne,
                  icon: Icons.looks_one_sharp,
                ),
                CustomLongButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) =>  ZebraCountTwoMenuScreen()),
                    );
                  },
                  text: Texts.initCountTwo,
                  icon: Icons.looks_two_sharp,
                ),
              ],)),
        ],
      ),
    ),);
  }
  ///traer informacion web service
  Future<void> getAlmacenes() async {
    try {
      final almacenProvider = AlmacenProvider();
      almacenesWS = await almacenProvider.getAlmacenes();
      if (almacenProvider.almacenes.isNotEmpty) {
        setState(() {});
        await getUbicaciones("EC3A0FE5-17B4-4005-9FAB-77C595AA690D");
      }else{
        CustomSnackBar.showInfoSnackBar(context, Texts.notUploadStores);
      }
    } catch (e) {
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
    }
  }
  Future<void> getUbicaciones(String almacenID) async {
    try {
      final ubicacionProvider = UbicacionProvider(almacenID);
      ubicacionesWS = await ubicacionProvider.getUbicaciones();
      if (ubicacionesWS.isNotEmpty) {
        setState(() {
          ubicacionesWS = ubicacionProvider.ubicaciones;
          sugerenciasFiltradas.clear();
          sugerenciasFiltradas =
              ubicacionesWS.map((ubicacion) => ubicacion.nombre).toList();
        });
      } else {
        setState(() {
        });
        CustomSnackBar.showInfoSnackBar(
            context, Texts.notLocationsInStore);
      }
    } catch (e) {
      connectionExceptionHandler.handleConnectionException(context, e);
    }
  }

}

