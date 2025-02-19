/*
@autor: Esmeralda Velazquez
@contacto: sistemas02@shimaco.com.mx
@fecha creación: 18-10-2023
 */
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:ivra_app/models/InventarioModels/listProductoCodigo.dart';
import 'package:ivra_app/models/InventarioModels/materialDetalles.dart';
import 'package:ivra_app/utils/color_palette.dart';
import 'package:ivra_app/utils/texts.dart';
import 'package:ivra_app/utils/icon_library.dart';
import 'package:ivra_app/widgets/ElevatedButton.dart';
import 'package:ivra_app/widgets/MySwipeTileCard.dart';
import 'package:ivra_app/widgets/customAlertDialog.dart';
import 'package:ivra_app/widgets/outlinedButton.dart';
import 'package:ivra_app/widgets/customSnackBar.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';
import 'package:ivra_app/widgets/QEScanScreen.dart';
import 'package:ivra_app/widgets/my_textfieldicon.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';

import '../../controllers/InventarioController/codigoProductoProvider.dart';
import '../../controllers/InventarioController/materialProvider.dart';
import '../../controllers/InventarioController/movilReporteController.dart';
import '../../controllers/InventarioController/ubicacionProvider.dart';
import '../../models/InventarioModels/MovilReporte.dart';
import '../../models/InventarioModels/P_Movil_reporte2.dart';
import '../../models/InventarioModels/almacen.dart';
import '../../models/InventarioModels/ubicacion.dart';
import '../../widgets/MyShowDialog.dart';
import '../../widgets/appBar_decoration.dart';
import '../../widgets/autocomplete_decoration.dart';
import '../../widgets/dropdown_decoration.dart';
import '../../widgets/handleException.dart';
import '../../widgets/loadingDialog.dart';

class InventoryRecords extends StatefulWidget {
  List<Almacen> almacenesWS = [];
  List<Ubicacion> ubicacionesWS = [];
  List<String> sugerenciasFiltradas = [];
  InventoryRecords({super.key, required this.almacenesWS, required this.ubicacionesWS, required this.sugerenciasFiltradas});
  @override
  _InventoryRecordsState createState() => _InventoryRecordsState();
}

class _InventoryRecordsState extends State<InventoryRecords> {
  final connectionExceptionHandler = ConnectionExceptionHandler();
  TextEditingController inputController = TextEditingController(),
      inputCodeManualyPrimary = TextEditingController(), inputQuantityManualyPrimary = TextEditingController(),
      inputUbicacion = TextEditingController(), inputIncidencia = TextEditingController(),
      inputLenghtManualyPrimary = TextEditingController();
  QRViewController? controller;
  String? selectedMaterial, selectedAlmacen = "NULL";
  String codeScan = "", almacenID = '', material = "", disponible = "", longitud = "", productoID = "",
      horaInicial = "", horaFinal = "", fechaActual = "", medida = "",locationID = "",ubicacionSelected = "";
  double cantidad = 0, width = 0, height = 0; int initialSizeList=0;
  late double fontSize;
  bool almacenEnabled = true, buscarButtonEnabled = false, ubicacionEnabled = false,
      codeMaterialEnabled = true, showLenght = false;
  Ubicacion? ubicacionEncontrada;
  List<MaterialDetalles> materialInfo = [];List<Almacen> almacenesWS = [];
  List<Ubicacion> ubicacionesWS = [];List<String> sugerenciasFiltradas = [];
  List<ProductoEscaneado> productosEscaneados = [];List<MovilReporte> listMovilReporte = [];
  TextStyle textStyleEncabezado = const TextStyle(
    fontSize: 16,
    decoration: TextDecoration.none,
    color: ColorPalette.primaryColor,
    fontWeight: FontWeight.bold,
  );
  TextStyle textStyleNormal = const TextStyle(
    fontSize: 15,
    decoration: TextDecoration.none,
    color: ColorPalette.secondaryColor,
    fontWeight: FontWeight.bold,
  );
  @override
  void initState() {
    super.initState();
    getAlmacenes();
    setUbicaciones();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      addMaterialAlert();
    });
  }
  @override
  Widget build(BuildContext context) {
    width = MediaQuery.of(context).size.width;
    height = MediaQuery.of(context).size.height;
    fontSize = 11*(width/920);
    return Scaffold(
      appBar: myAppBar("Registro de inventarios", null, context),
      body: SingleChildScrollView(child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            encabezados(),
            const SizedBox(height: 20,),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SizedBox(height: 20),
                SizedBox(
                    width: width/4*3,
                    child: tabla("Total de registros: ${productosEscaneados.length}", productosEscaneados, width/4*3)
                ),
                SizedBox(
                  width: width/4-50,
                  child: Column(
                    children: [
                      buttonNewRecord(),
                      //buttonDeleteRecord(),
                      buttonSaveRecord(),
                    ],
                  ),
                ),
              ],
            )
          ],
        ),
      ),)
    );
  }
  void addMaterialAlert() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context1) {
        return StatefulBuilder(
          builder: (BuildContext context1, StateSetter setState) {
            return ScaffoldMessenger(
              child: Builder(
                builder: (context1) => Scaffold(
                  backgroundColor: Colors.transparent,
                  body: CustomAlertDialog(
                    title: Texts.chooseMaterial,
                    content: SingleChildScrollView(
                      child: Column(
                        children: [
                          Row(children: [
                            SizedBox(width: MediaQuery.of(context).size.width/4,child:
                            MyTextfieldIcon(
                              enabled: true,
                              labelText: Texts.code.toUpperCase(),toUpperCase: false,
                              textController: inputController, keyboardType: TextInputType.number,
                              suffixIcon: const Icon(IconLibrary.iconQrCode, color: ColorPalette.primaryColor,),
                            ),),
                            const SizedBox(width: 10,),
                            Container(decoration: const BoxDecoration(borderRadius: BorderRadius.all(Radius.circular(10)),
                                color: ColorPalette.primaryColor),
                              child: GestureDetector(onTap: () async {
                                await Navigator.push(context,
                                    MaterialPageRoute(builder: (context) => QRScanScreen(title: Texts.scanCode,)))
                                    .then((code) async {
                                  if(code!= null){
                                    if (code.isNotEmpty) {
                                      setState(() {
                                        print(code);
                                      });
                                      inputController.text = code;
                                    }
                                  }
                                });
                              },
                                child: const Padding(padding: EdgeInsets.all(5),
                                  child: Icon(IconLibrary.iconQR, color: ColorPalette.backgroundColor,),),),)
                          ],),
                          selectStore(setState, context1),
                          //selectWarehouse(),
                        ],
                      ),
                    ),
                    actions: <Widget>[
                      OutlinedButtonIVRA(
                        onPressed: () {
                          Navigator.of(context1).pop();
                          Navigator.pop(context);
                        },
                        text: Texts.cancel,
                      ),
                      ElevatedButtonIVRA(
                        onPressed: () {
                          if (inputController.text != "" && selectedAlmacen != "") {
                            getMaterialInfo(inputController.text, selectedAlmacen!, context1);
                            if(material != ""){
                              CustomSnackBar.showInfoSnackBar(
                                context1,
                                Texts.fillFields,
                              );

                              setState((){});
                            }
                          } else {
                            CustomSnackBar.showWarningSnackBar(
                              context1,
                              Texts.fillFields,
                            );
                          }
                        },
                        text: Texts.accept,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
  Future<void> getUbicaciones(String almacenID, BuildContext context) async {
    try {
      final ubicacionProvider = UbicacionProvider(almacenID);
      ubicacionesWS = await ubicacionProvider.getUbicaciones();
      if (ubicacionesWS.isNotEmpty) {
        setState(() {
          //ubicacionesWS = ubicacionProvider.ubicaciones;
          sugerenciasFiltradas.clear();
          sugerenciasFiltradas =
              ubicacionesWS.map((ubicacion) => ubicacion.nombre).toList();
          //myAutocompleteCapitalKey = UniqueKey();
          ubicacionEnabled = true;
          buscarButtonEnabled = sugerenciasFiltradas.isNotEmpty;
        });
      } else {
        setState(() {
          ubicacionEnabled = false;
          buscarButtonEnabled = false;
        });
        CustomSnackBar.showInfoSnackBar(
            context, Texts.notLocationsInStore);
      }
    } catch (e) {
      connectionExceptionHandler.handleConnectionException(context, e);
    }
  }
  Future<void> setUbicaciones() async {
    try {
      ubicacionesWS = widget.ubicacionesWS;
      if (ubicacionesWS.isNotEmpty) {
        setState(() {
          //sugerenciasFiltradas.clear();
          sugerenciasFiltradas = widget.sugerenciasFiltradas;
          //myAutocompleteCapitalKey = UniqueKey();
          //ubicacionEnabled = true;
          //buscarButtonEnabled = sugerenciasFiltradas.isNotEmpty;
        });
      } else {
        setState(() {
          //ubicacionEnabled = false;
          //buscarButtonEnabled = false;
        });
        CustomSnackBar.showInfoSnackBar(
            context, 'No contiene ubicaciones el almacen');
      }
    } catch (e) {
      connectionExceptionHandler.handleConnectionException(context, e);
    }
  }
  Widget selectStore(StateSetter setState, BuildContext context) {
    // selecciona el almacen
    return MyDropdown(
      dropdownItems:
      almacenesWS.map((almacen) => almacen.nombre).toList(),
      textStyle: const TextStyle(
        fontSize: 15,
        color: ColorPalette.primaryColor,
      ),
      suffixIcon: const Icon(IconLibrary.arrowDawn,
          color: ColorPalette.primaryColor),
      selectedItem: selectedAlmacen ?? "",
      onPressed: almacenEnabled
          ? (selectedNombre) {
        if (selectedNombre != null && selectedNombre.isNotEmpty) {
          final almacen = almacenesWS.firstWhere(
                  (almacen) => almacen.nombre == selectedNombre);
          almacenID = almacen.almacenID;
          selectedAlmacen = selectedNombre;
          getUbicaciones(almacenID, context);
          setState(() {});
        } else {
          CustomSnackBar.showWarningSnackBar(
              context, Texts.selectStore);
        }
      }
          : null,
      enabled: almacenEnabled,
    );
  }
  Widget tabla(String title, List<ProductoEscaneado> listMovil, double width){
    return SizedBox(child: Column(children: [
      Container(width: width, padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: const BoxDecoration(borderRadius: BorderRadius.vertical(top: Radius.circular(10)), color: ColorPalette.primaryColor,),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              textTablaEncabezado(Texts.amount, width/5-20),
              textTablaEncabezado(Texts.length.toUpperCase(), width/5-20),
              textTablaEncabezado(Texts.totalContent, width/5-20),
              textTablaEncabezado(Texts.location.toUpperCase(), width/5-20),
              textTablaEncabezado(Texts.status, width/5-20),
            ],
          ),
      ),
      Container(width: width,
          decoration: const BoxDecoration(borderRadius: BorderRadius.vertical(bottom: Radius.circular(10)), color: ColorPalette.backgroundSecondaryColor,),
          child: Column(children: [
            SizedBox(height: height-250,
              child: ListView.builder(itemCount: listMovil.length,
                itemBuilder: (BuildContext context, int index){
                  return myCard(listMovil[index], width);
                },),)
          ],
          ),)
    ],)
    );
  }
  Widget textTablaEncabezado(String text, double width){
    return  SizedBox(width: width,child: Text(text, style: const TextStyle(color: ColorPalette.backgroundColor),
      textAlign: TextAlign.center,));
  }
  Widget textTablaContenido(String text, double width){
    return SizedBox(width: width,child: Text(text, textAlign: TextAlign.center,),);
  }
  Widget myCard(ProductoEscaneado productoEscaneado, double width){
    return MySwipeTileCard(colorBasico: ColorPalette.backgroundSecondaryColor, colorFondo: ColorPalette.backgroundSecondaryColor,containerRL: const Row(
      children: [
        Icon(IconLibrary.iconDelete, color: ColorPalette.textColor,)
      ],
    ),
        containerLR: const Row(
          children: [
            Icon(
              IconLibrary.iconEdit,
              color: ColorPalette.textColor,
            )
          ],
        ), onTapLR: (){
          inputQuantityManualyPrimary.text = productoEscaneado.cantidad.toString();
          inputIncidencia.text = productoEscaneado.detalles;
          handleAutocompleteValueChanged(productoEscaneado.ubicacion);
          editCodeManually(productoEscaneado);
        }, onTapRL: (){
          myShowDialog(alertDialogConfirmar(Texts.confirmTitle, (){
            productosEscaneados.remove(productoEscaneado);

            calculateAmount();
            setState(() {});
            Navigator.pop(context);
          }), context);
        },
        containerB: Padding(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
          textTablaContenido(productoEscaneado.cantidad.toString(),width/5-20),
          textTablaContenido(productoEscaneado.longitud.toString(),width/5-20),
          textTablaContenido((productoEscaneado.cantidad * productoEscaneado.longitud).toString(),width/5-20),
          textTablaContenido(productoEscaneado.ubicacion.toString(),width/5-20),
          SizedBox(width: width/5-20,
            child: Icon(
              productoEscaneado.detalles == ''
                  ? IconLibrary.iconCheck
                  : IconLibrary.iconWarning,
              color: productoEscaneado.detalles == ''
                  ? ColorPalette.ok
                  : ColorPalette.accentColor,
            ),
          ),
        ],),));
  }
  Widget alertDialogConfirmar(String title,Function() onPressed) {
    return CustomAlertDialog(
      title: title,
      content: const Text(Texts.wannaContinue),
      actions: <Widget>[
        OutlinedButtonIVRA(
          text: Texts.cancel,
          onPressed: () {
            // Cerrar el diálogo sin realizar la acción de confirmación
            Navigator.of(context).pop(); // Cierra el diálogo
          },
        ),
        ElevatedButtonIVRA(
          text: Texts.accept,
          onPressed:onPressed, // Botón de Aceptar
        ),
      ],
    );
  }
  Widget encabezados(){
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [

      Column(children: [
        Text(Texts.store.toUpperCase(), style: textStyleEncabezado,),
        Text(selectedAlmacen.toString(), style: textStyleNormal,),
      ],),

      Column(children: [
        Text(Texts.material, style: textStyleEncabezado,),
        Text(material, style: textStyleNormal,),
      ],),
      Column(children: [
        Text(Texts.amount, style: textStyleEncabezado,),
        Text(cantidad.toStringAsFixed(2), style: textStyleNormal,),
      ],),
      Column(children: [
        Text(Texts.records.toUpperCase(), style: textStyleEncabezado,),
        Text(productosEscaneados.length.toString(), style: textStyleNormal,),
      ],),
      Column(children: [
        Text(Texts.available, style: textStyleEncabezado,),
        Text(disponible, style: textStyleNormal,),
      ],),

    ],);
  }
  void editCodeManually(ProductoEscaneado productoEscaneado) {
    if(productoEscaneado.codigo == "0000"){
      inputLenghtManualyPrimary.text = productoEscaneado.longitud.toString();
    }
    showDialog(context: context, barrierDismissible: false,
        builder:(BuildContext context1){
          return StatefulBuilder(
              builder: (BuildContext context1, StateSetter setState1)
              {
                return ScaffoldMessenger(child: Builder(
                  builder: (context1) => Scaffold(
                    backgroundColor: Colors.transparent,
                    body: CustomAlertDialog(
                      title: Texts.editMaterial,
                      content: Column(
                        children: [
                          MyAutocomplete(toUppercase: true,labelText: Texts.location.toUpperCase(), dropdownItems: sugerenciasFiltradas,
                            suffixIcon: const Icon(IconLibrary.location, color: ColorPalette.primaryColor),
                            onValueChanged: (String? value){
                              handleAutocompleteValueChanged(value);
                            }, onValueChange: (String? value){
                              handleAutocompleteValueChanged(value);
                            }, textController: inputUbicacion, text: productoEscaneado.ubicacion,),
                          MyTextfieldIcon(
                            labelText: Texts.amount, textController: inputQuantityManualyPrimary,
                            keyboardType: TextInputType.number,
                            toUpperCase: true, suffixIcon: const Icon(IconLibrary.iconAddList, color: ColorPalette.primaryColor,),
                          ),
                          if(productoEscaneado.codigo == "0000")...[
                            MyTextfieldIcon(colorLine: ColorPalette.primaryColor,
                              labelText: 'LONGITUD', textController: inputLenghtManualyPrimary,
                              keyboardType: TextInputType.number, toUpperCase: true,
                              labelStyle: const TextStyle(color: ColorPalette.primaryColor,),
                              textStyle: const TextStyle(fontSize: 15,
                                color: ColorPalette.primaryColor,
                              ),
                            ),
                          ],
                          MyTextfieldIcon(colorLine: ColorPalette.primaryColor,
                            labelText: 'OBSERVACIONES', textController: inputIncidencia,
                            toUpperCase: true, labelStyle: const TextStyle(color: ColorPalette.primaryColor,),
                            textStyle: const TextStyle(fontSize: 15, color: ColorPalette.primaryColor,
                            ),
                          ),
                        ],
                      ),
                      actions: [
                        SizedBox(
                          width: 120,
                          child: OutlinedButtonIVRA(
                            text: Texts.cancel,
                            onPressed: () {
                              inputCodeManualyPrimary.text = "";
                              inputQuantityManualyPrimary.text = "";
                              inputLenghtManualyPrimary.text = "";
                              inputIncidencia.text = "";
                              Navigator.of(context1).pop();
                            },
                          ),
                        ),
                        SizedBox(
                          width: 120,
                          child: ElevatedButtonIVRA(
                            text: Texts.accept,
                            onPressed: () async {
                              if(productoEscaneado.codigo == "0000") {
                                if (inputQuantityManualyPrimary.text.isEmpty ||
                                    ubicacionSelected.isEmpty || inputLenghtManualyPrimary.text.isEmpty) {
                                  CustomSnackBar.showInfoSnackBar(context1, Texts.completeError);
                                } else {
                                  // Guardar incidencia
                                  if(sugerenciasFiltradas.contains(ubicacionSelected)){
                                    productoEscaneado.cantidad = double.parse(inputQuantityManualyPrimary.text).toInt();
                                    productoEscaneado.ubicacion = ubicacionSelected;
                                    productoEscaneado.longitud = double.parse(inputLenghtManualyPrimary.text);
                                    productoEscaneado.detalles = inputIncidencia.text.trim();
                                    inputCodeManualyPrimary.text = "";
                                    inputQuantityManualyPrimary.text = "";
                                    inputLenghtManualyPrimary.text = "";
                                    inputIncidencia.text = "";
                                    setState((){});
                                    calculateAmount();
                                    Navigator.of(context).pop();
                                  }else{
                                    CustomSnackBar.showWarningSnackBar(context1, Texts.barSelectUbicacion);
                                  }
                                }
                              }else{
                                if (inputQuantityManualyPrimary.text.isEmpty ||
                                    ubicacionSelected.isEmpty) {
                                  CustomSnackBar.showInfoSnackBar(context1, Texts.completeError);
                                } else {
                                  // Guardar incidencia
                                  if(sugerenciasFiltradas.contains(ubicacionSelected)){
                                    productoEscaneado.cantidad = double.parse(inputQuantityManualyPrimary.text).toInt();
                                    productoEscaneado.ubicacion = ubicacionSelected;
                                    productoEscaneado.detalles = inputIncidencia.text.trim();

                                    inputCodeManualyPrimary.text = "";
                                    inputQuantityManualyPrimary.text = "";
                                    inputLenghtManualyPrimary.text = "";
                                    inputIncidencia.text = "";
                                    setState((){});
                                    calculateAmount();
                                    Navigator.of(context).pop();
                                  }else{
                                    CustomSnackBar.showWarningSnackBar(context1, Texts.barSelectUbicacion);
                                  }
                                }
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                );
              }
          );
        });
  }
  void alertCodeManually() {
    showDialog(context: context, barrierDismissible: false,
        builder:(BuildContext context1){
          return StatefulBuilder(
              builder: (BuildContext context, StateSetter setState)
              {
                return ScaffoldMessenger(child: Builder(
                  builder: (context) => Scaffold(
                    backgroundColor: Colors.transparent,
                    body: CustomAlertDialog(
                      title: Texts.manualInsertMaterial,
                      content: Column(
                        children: [
                          MyAutocomplete(toUppercase: true,labelText: Texts.location.toUpperCase(), dropdownItems: sugerenciasFiltradas,  suffixIcon: const Icon(IconLibrary.location,
                              color: ColorPalette.primaryColor), onValueChanged: (String? value){
                            handleAutocompleteValueChanged(value);
                          }, onValueChange: (String? value){
                            handleAutocompleteValueChanged(value);
                          },),
                        if(!showLenght)...[
                          Row(children: [
                            SizedBox(width: MediaQuery.of(context).size.width/3,child:
                            MyTextfieldIcon(
                              enabled: true,
                              labelText: Texts.code.toUpperCase(),
                              textController: inputCodeManualyPrimary,
                              keyboardType: TextInputType.number,
                              toUpperCase: false,suffixIcon: const Icon(IconLibrary.iconQrCode,
                              color: ColorPalette.primaryColor,),
                              onChanged: (text) {
                                setState(() {
                                  if (text.isEmpty && inputQuantityManualyPrimary.text.isNotEmpty
                                      && showLenght == false) {
                                    showLenght = true;
                                  }else{
                                    if(showLenght == true){
                                      showLenght = false;
                                    }
                                  }
                                });
                              },
                            ),),
                            const SizedBox(width: 10,),
                            Container(decoration: const BoxDecoration(borderRadius: BorderRadius.all(Radius.circular(10)),
                                color: ColorPalette.primaryColor),
                              child: GestureDetector(onTap: () async {
                                await Navigator.push(context,
                                    MaterialPageRoute(builder: (context) => QRScanScreen(title: Texts.scanCode,)))
                                    .then((code) async {
                                  if(code!= null){
                                    if (code.isNotEmpty) {
                                      setState(() {
                                        print(code);
                                      });
                                      inputCodeManualyPrimary.text = code;
                                    }
                                  }
                                });
                              },
                                child: const Padding(padding: EdgeInsets.all(5),
                                  child: Icon(IconLibrary.iconQR, color: ColorPalette.backgroundColor,),),),)
                          ],),
                        ],
                          MyTextfieldIcon(
                            enabled: true,
                            labelText: Texts.amount,
                            textController: inputQuantityManualyPrimary,
                            keyboardType: TextInputType.number,
                            toUpperCase: true, suffixIcon: const Icon(IconLibrary.iconAddList,
                            color: ColorPalette.primaryColor,),
                              onChanged: (text) {
                                setState(() {
                                  if (text.isNotEmpty && inputCodeManualyPrimary.text.isEmpty
                                      && showLenght == false) {
                                    showLenght = true;
                                  }else{
                                    if(showLenght == true && text.isEmpty){
                                      showLenght = false;
                                    }
                                  }
                                });
                              }
                          ),
                          if(showLenght)...[
                            MyTextfieldIcon(colorLine: ColorPalette.primaryColor,
                              labelText: 'LONGITUD', textController: inputLenghtManualyPrimary,
                              keyboardType: TextInputType.number, toUpperCase: true,
                              labelStyle: const TextStyle(color: ColorPalette.primaryColor,),
                              textStyle: const TextStyle(fontSize: 15,
                                color: ColorPalette.primaryColor,
                              ),
                            ),
                          ],
                          MyTextfieldIcon(colorLine: ColorPalette.primaryColor,
                            labelText: 'OBSERVACIONES', textController: inputIncidencia,
                            toUpperCase: true, labelStyle: const TextStyle(color: ColorPalette.primaryColor,),
                            textStyle: const TextStyle(fontSize: 15, color: ColorPalette.primaryColor,
                            ),
                          ),
                        ],
                      ),
                      actions: [
                        SizedBox(
                          width: 120,
                          child: OutlinedButtonIVRA(
                            text: Texts.cancel,
                            onPressed: () {
                              inputCodeManualyPrimary.text = "";
                              inputQuantityManualyPrimary.text = "";
                              inputLenghtManualyPrimary.text = "";
                              inputIncidencia.text = "";
                              showLenght = false;
                              Navigator.of(context1).pop();
                            },
                          ),
                        ),
                        SizedBox(
                          width: 120,
                          child: ElevatedButtonIVRA(
                            text: Texts.accept,
                            onPressed: () async {
                              if (inputCodeManualyPrimary.text.isNotEmpty) {
                                if(inputQuantityManualyPrimary.text.isNotEmpty) {
                                  await addCodeManually2(
                                      context,
                                      inputCodeManualyPrimary.text,
                                      inputQuantityManualyPrimary.text);
                                }else{
                                  CustomSnackBar.showInfoSnackBar(context, 'Ingrese información para continuar');
                                }
                              } else {
                                if(inputQuantityManualyPrimary.text.isNotEmpty && inputLenghtManualyPrimary.text.isNotEmpty) {
                                  await addProduct2(inputLenghtManualyPrimary.text, inputQuantityManualyPrimary.text);
                                  inputCodeManualyPrimary.text = "";
                                  inputQuantityManualyPrimary.text = "";
                                  inputLenghtManualyPrimary.text = "";
                                  showLenght = false;
                                  Navigator.of(context).pop();
                                }else{
                                  CustomSnackBar.showInfoSnackBar(context, 'Ingrese información para continuar');
                                }
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                );
              }
          );
        });
  }
  void calculateAmount() {
    setState(() {
      cantidad = productosEscaneados.fold(
        0.0, (sum, product) => sum + (product.cantidad * product.longitud),
      );
    });
  }
  Future<void> addCodeManually2(BuildContext context, String code, String cantidadAlerta) async {
    int index = 0;
    bool existeRegistro = false;
    if (ubicacionSelected == "") {
      CustomSnackBar.showWarningSnackBar(context, Texts.barSelectUbicacion);
    }else if(sugerenciasFiltradas.contains(ubicacionSelected)){
      LoadingDialog.showLoadingDialog(context, Texts.loadingData);
      for(ProductoEscaneado x in productosEscaneados){
        await getCodigoProducto2(code, productoID);
        if(x.ubicacion == ubicacionSelected && x.cantidad == double.parse(longitud).toInt()){
          existeRegistro = true;
          break;
        }
        index ++;
      }
      setState(() {
        cantidadAlerta = inputQuantityManualyPrimary.text;
      });
      String ubicacionID = await encontrarUbicacionID(ubicacionSelected);
      print(ubicacionID);
      if (existeRegistro) {
        productosEscaneados[index].codigo = (double.parse(productosEscaneados[index].codigo) + double.parse(cantidadAlerta).toInt()).toString();
        setState(() {});
        LoadingDialog.hideLoadingDialog(context);
        Navigator.of(context).pop();
      } else {
        if (productosEscaneados.isEmpty) {

          await getCodigoProducto2(code, productoID);
          await addProduct(code, longitud, cantidadAlerta,ubicacionID);

          LoadingDialog.hideLoadingDialog(context);
          Navigator.of(context).pop();
          setState(() {});
        } else {
          LoadingDialog.hideLoadingDialog(context);
          Navigator.of(context).pop();
          await alertConfirmCambioProducto(context, code, productoID, cantidadAlerta, ubicacionID);
        }
      }
      inputCodeManualyPrimary.text = "";
      inputQuantityManualyPrimary.text = "";
      inputLenghtManualyPrimary.text = "";
      showLenght = false;
    }else{
      CustomSnackBar.showWarningSnackBar(context, Texts.barSelectUbicacion);
    }
  }
  Future<void> alertConfirmCambioProducto(BuildContext context1, String code, String productoID, String _cantidadAlerta, String ubicacionID) async {
    showDialog(
      context: context1,
      builder: (BuildContext context1) {
        return StatefulBuilder(
          builder: (BuildContext context1, StateSetter setState) {
            return WillPopScope(
              onWillPop: () async {
                return true;
              },
              child:  CustomAlertDialog(
                title: Texts.titleCareful,
                content: const Text(Texts.changeCode),
                actions: <Widget>[
                  SizedBox(
                    width: 120,
                    child: OutlinedButtonIVRA(
                      text: Texts.cancel,
                      onPressed: () {
                        Navigator.of(context1).pop();
                      },
                    ),
                  ),
                  SizedBox(
                    width: 120,
                    child:
                    ElevatedButtonIVRA(
                      text: Texts.accept,
                      onPressed: () async {
                        await getCodigoProducto2(code, productoID);
                        await addProduct(code, longitud, _cantidadAlerta, ubicacionID);

                        Navigator.of(context1).pop();
                      },
                    ),
                  )
                ],
              ),);
          },
        );
      },
    );
  }
  Future<void> addProduct(String codeProduct, String lengthProduct, String cantidadAlerta, String ubicacionID) async{
    double lengthProductDouble = double.parse(lengthProduct);
    double cantidadAlertaDouble = double.parse(cantidadAlerta);
    productosEscaneados.add(ProductoEscaneado(codigo: codeProduct, cantidad: cantidadAlertaDouble.toInt(),
        longitud: lengthProductDouble, ubicacion: ubicacionSelected, estatus: "OK", detalles: inputIncidencia.text,
        ubicacionID: ubicacionID));

    calculateAmount();
  }

  Future<void> addProduct2(String lengthProduct, String cantidadAlerta) async {
    double lengthProductDouble = double.parse(lengthProduct);
    double cantidadAlertaDouble = double.parse(cantidadAlerta);
    if(productosEscaneados.any((product) => product.codigo == "0000"
        && product.ubicacion == ubicacionSelected
        && product.longitud == lengthProductDouble)
    ) {
      // Encuentra el producto existente y suma la cantidad
      ProductoEscaneado productoExistente = productosEscaneados.firstWhere((product) =>
      product.codigo == "0000" &&
          product.ubicacion == ubicacionSelected &&
          product.longitud == lengthProductDouble
      );
      productoExistente.cantidad += cantidadAlertaDouble.toInt();
      setState(() {});
    }else{
      productosEscaneados.add(ProductoEscaneado(codigo: "0000", cantidad: cantidadAlertaDouble.toInt(),
          longitud: lengthProductDouble, ubicacion: ubicacionSelected, estatus: 'OK',
          detalles: inputIncidencia.text, ubicacionID: locationID));
      setState(() {});
    }

    calculateAmount();
  }
  Future<String> encontrarUbicacionID(String? ubicacion) async {
    String ubicacionID = "";
    for(int i =0;i<ubicacionesWS.length;i++){
      if(ubicacionesWS[i].nombre == ubicacion){
        ubicacionID=ubicacionesWS[i].ubicacionID;
        break;
      }
    }
    return ubicacionID;
  }
  Future<void> getCodigoProducto2(String code, String productoID) async {
    try {
      final codigoProductoProvider = CodigoProductoProvider(code, productoID);
      await codigoProductoProvider.getCodigoProducto();
      if (codigoProductoProvider.codigoEncontrado.isNotEmpty) {
        longitud=codigoProductoProvider.codigoEncontrado.first.longitud.toString();
        setState(() {});
      } else {
        CustomSnackBar.showInfoSnackBar(context, Texts.noExistMaterial);
      }
    } catch (e) {
      connectionExceptionHandler.handleConnectionException(context, e);
    }
  }
  void handleAutocompleteValueChanged(String? value) {
    setState(() {
      ubicacionSelected = value ?? "";
      if (ubicacionesWS.any((ubicacion) => ubicacion.nombre == value)) {
        ubicacionEncontrada = ubicacionesWS.firstWhere((ubicacion) => ubicacion.nombre == value);
        locationID = ubicacionEncontrada!.ubicacionID;
        print(ubicacionEncontrada?.nombre);
        print('La ubicación existe en la lista. ${ubicacionEncontrada?.nombre}');
      } else {
        print('La ubicación no existe en la lista.');
      }
    });
  }
  ElevatedButton buttonNewRecord() {
    return ElevatedButton(
      onPressed: () {
        inputCodeManualyPrimary.text = inputController.text;
        alertCodeManually();
        inputController.text = "";
      },
      style: ButtonStyle(
        backgroundColor: MaterialStateProperty.all(ColorPalette.primaryColor),
      ),
      child: const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(Icons.add, color: ColorPalette.backgroundColor),
          Text(Texts.newRecord,
              style: TextStyle(color: ColorPalette.backgroundColor)),
          SizedBox()
        ],
      ),
    );
  }
  ElevatedButton buttonSaveRecord() {
    return ElevatedButton(
      onPressed: () async {
        await alertConfirmSend();
      },
      style: ButtonStyle(
        backgroundColor: MaterialStateProperty.all(ColorPalette.greenMenuColor),
      ),
      child: const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(Icons.check, color: ColorPalette.backgroundColor),
          Text(Texts.completed,
              style: TextStyle(color: ColorPalette.backgroundColor)),
          SizedBox()
        ],
      ),
    );
  }
  Future<void> alertConfirmSend() {
    return showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState1) {
            return CustomAlertDialog(
              title: Texts.save,
              content:const Text(Texts.saveInfoQuestion),
              actions: <Widget>[
                SizedBox(
                  width: 120,
                  child:
                  OutlinedButtonIVRA(
                    text: Texts.cancel,
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ),
                SizedBox(
                  width: 120,
                  child: ElevatedButtonIVRA(
                    text: Texts.accept,
                    onPressed: () {
                      Navigator.of(context).pop();
                      agregarRegistrosDesdeLista();
                    },
                  ),
                ),

              ],
            );
          },
        );
      },
    );
  }
  Future<void> agregarRegistrosDesdeLista() async {
    List<ProductoEscaneado> productosNoEnviados = [];
    if(productosEscaneados.isNotEmpty){
      String total_registrado="";
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String nombreCompleto = preferences.getString("nombreCompleto") ?? "Usuario";
      initialSizeList = productosEscaneados.length;

      final random = Random.secure();
      final bytes = List<int>.generate(16, (index) => random.nextInt(256));
      final folio = bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join('');
      String fechaActual = getCurrentDate();
      int lenghtList = productosEscaneados.length;
      DateTime now = DateTime.now();

      horaFinal='${_addLeadingZero(now.hour)}:${_addLeadingZero(now.minute)}:${_addLeadingZero(now.second)}.${_padMicroseconds(now.microsecond)}';
      LoadingDialog.showLoadingDialog(context, Texts.savingData);
      for (int i = 0; i < lenghtList; i++) {
        final product = productosEscaneados[i];
        final random = Random.secure();
        final bytes = List<int>.generate(16, (index) => random.nextInt(256));
        final idRegistro = bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join('');
        total_registrado = (productosEscaneados[i].cantidad * productosEscaneados[i].longitud).toString();

        P_Movil_Reporte2 miReporte = P_Movil_Reporte2(
          cantidad: productosEscaneados[i].cantidad.toString(),// CANTIDAD POR REGISTRO ESCANEADOS
          contenido: productosEscaneados[i].longitud.toString(),//LONGITUD
          total_registrado: total_registrado,//MULTIPLICAR REGISTROS ESCANEADOS POR LONGITUD
          ubicacion: productosEscaneados[i].ubicacion,
          estado: productosEscaneados[i].estatus, // si es 0 o 1
          usuario: nombreCompleto,
          folio: folio,
          material:material,
          fecha: fechaActual,
          stocktotal: disponible,
          almacen: selectedAlmacen ?? "",
          observaciones:  productosEscaneados[i].detalles,
          id_registro: idRegistro,
          horainicio: horaInicial,
          horafin: horaFinal,
          productoId: productoID,
          ubicacionId: productosEscaneados[i].ubicacionID,
          statusConteo: '1',
        );
        try{
          P_Movil_ReporteController reporteController = P_Movil_ReporteController();
          int resultado = await reporteController.postReport(miReporte);

          if (resultado == 200 || resultado ==204) {
            print('El reporte se envió con éxito.');
          } else {
            productosNoEnviados.add(product);
            print('Error al enviar el reporte.$resultado');
          }
        }catch(e){
          connectionExceptionHandler.handleConnectionException(context, e);
          productosNoEnviados.add(product);
        }
      }
      setState(() {
        productosEscaneados.removeWhere((item) => !productosNoEnviados.contains(item));
      });
      //Se subio correctamente
      LoadingDialog.hideLoadingDialog(context);
      if(productosEscaneados.isEmpty){
        CustomSnackBar.showSuccessSnackBar(context, Texts.successfully);
        Navigator.of(context).popUntil((route) => route.isFirst);
        Vibration.vibrate(duration: 500);
      }
      //incompletos
      else if(productosEscaneados.length==initialSizeList){
        CustomSnackBar.showInfoSnackBar(context, Texts.errorSuccessfully);
      }
      //ninguno se subio
      else if(productosEscaneados.length<initialSizeList){
        Vibration.vibrate(duration: 500);
        Navigator.of(context).popUntil((route) => route.isFirst);
        CustomSnackBar.showWarningSnackBar(context, Texts.errorFullRecords);
      }
    }else{
      CustomSnackBar.showInfoSnackBar(context, Texts.addRecords);
    }
  }
  Future<void> getAlmacenes() async {
    try {
      almacenesWS = widget.almacenesWS;
      if (almacenesWS.isNotEmpty) {
        setState(() {
          selectedAlmacen = almacenesWS[0].nombre;
          almacenID = almacenesWS[0].almacenID;
        });
      }else{
        CustomSnackBar.showInfoSnackBar(
            context, Texts.notUploadStores);
      }
    } catch (e) {
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
    }
  }
  Future<void> getMaterialInfo(String code, String almacen, BuildContext context) async {
    DateTime now = DateTime.now();
    try {
      final materialProvider = MaterialProvider();
      materialInfo = await materialProvider.getMaterialesDetalles(code, almacen);
      if (materialInfo.isNotEmpty) {

        setState(() {
          buscarButtonEnabled = false;
          codeMaterialEnabled = false;
          almacenEnabled = false;
          material = materialInfo.first.producto;
          disponible = materialInfo.first.disponible.toString();
          medida = materialInfo.first.unidad;
          //foundMaterial = true;
          longitud = materialInfo.first.longitud.toString();
          productoID = materialInfo.first.productoId;
          print('ESTE ES EL ID PRODUCTO: $productoID');
          fechaActual = getCurrentDate();
          horaInicial = '${_addLeadingZero(now.hour)}:${_addLeadingZero(now.minute)}:${_addLeadingZero(now.second)}.${_padMicroseconds(now.microsecond)}';

          Navigator.pop(context);
        });
      } else {
        CustomSnackBar.showInfoSnackBar(
            context, Texts.notFindMaterial);
      }
    } catch (e) {
      connectionExceptionHandler.handleConnectionException(context, e);
    }
  }
  String _addLeadingZero(int number) {
    return number.toString().padLeft(2, '0');
  }
  String _padMicroseconds(int microseconds) {
    String microsString = microseconds.toString();
    return microsString.padRight(7, '0');
  }
  String getCurrentDate() {
    final now = DateTime.now();
    final year = now.year.toString();
    final month = _addLeadingZero(now.month);
    final day = _addLeadingZero(now.day);

    return '$year-$month-$day';
  }
}
