/*
@autor: Fabrizio Moreno
@contacto: fabriziomm2001@gmail.com
@fecha creación: 06-02-2023
*/
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:ivra_app/controllers/InventarioController/cambiarHistoricosController.dart';
import 'package:ivra_app/controllers/InventarioController/movilReporteController.dart';
import 'package:ivra_app/controllers/InventarioController/ubicacionProductoController.dart';
import 'dart:async';
import 'package:ivra_app/models/InventarioModels/almacen.dart';
import 'package:ivra_app/models/InventarioModels/cambiarHistoricosConteo3.dart';
import 'package:ivra_app/models/InventarioModels/inventariosProceso.dart';
import 'package:ivra_app/models/InventarioModels/ubicacionProducto.dart';
import 'package:ivra_app/utils/color_palette.dart';
import 'package:ivra_app/widgets/ElevatedButton.dart';
import 'package:ivra_app/widgets/MyShowDialog.dart';
import 'package:ivra_app/widgets/MySwipeTileCard.dart';
import 'package:ivra_app/widgets/autocomplete_decoration.dart';
import 'package:ivra_app/widgets/customAlertDialog.dart';
import 'package:ivra_app/widgets/handleException.dart';
import 'package:ivra_app/utils/texts.dart';
import 'package:ivra_app/models/InventarioModels/ubicacion.dart';
import 'package:ivra_app/widgets/customSnackBar.dart';
import 'package:ivra_app/widgets/outlinedButton.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';
import '../../controllers/InventarioController/codigoProductoProvider.dart';
import '../../models/InventarioModels/MovilReporte.dart';
import '../../models/InventarioModels/P_Movil_reporte2.dart';
import '../../utils/icon_library.dart';
import '../../widgets/QEScanScreen.dart';
import '../../widgets/appBar_decoration.dart';
import '../../widgets/loadingDialog.dart';
import '../../widgets/my_textfieldicon.dart';

class ZebraDiferenciasResolucion extends StatefulWidget {
  Almacen almacen;
  List<Ubicacion> ubicacionesWS = [];
  List<String> sugerenciasFiltradas = [];
  InventariosProceso inventariosProceso;
  List<MovilReporte> listConteoUno;
  List<MovilReporte> listConteoDos;
  ZebraDiferenciasResolucion({super.key, required this.almacen, required this.ubicacionesWS, required this.sugerenciasFiltradas, required this.inventariosProceso,
    required this.listConteoUno, required this.listConteoDos});

  @override
  _ZebraDiferenciasResolucion createState() => _ZebraDiferenciasResolucion();
}

class _ZebraDiferenciasResolucion extends State<ZebraDiferenciasResolucion> {

  final connectionExceptionHandler = ConnectionExceptionHandler();
  DateTime now = DateTime.now();
  TextEditingController inputCodeManualyPrimary = TextEditingController();
  TextEditingController inputQuantityManualyPrimary = TextEditingController();
  TextEditingController inputCodePrimary = TextEditingController();
  TextEditingController inputUbicacion = TextEditingController();
  TextEditingController textEditingController = TextEditingController();
  TextEditingController inputLenghtManualyPrimary = TextEditingController();
  TextEditingController inputIncidencia = TextEditingController();
  bool showLenght = false;
  List<String> sugerenciasFiltradas = [];
  List<Ubicacion> ubicacionesWS = [];
  List<MovilReporte> listConteoUno = [];
  List<MovilReporte> listConteoDos = [];
  List<MovilReporte> tempListConteoUno = [];
  List<MovilReporte> tempListConteoDos = [];
  List<MovilReporte> listDiferencias = [];
  List<UbicacionProducto> _listUbicacionProducto = [];
  List<bool> listDepuracionBool = [];
  String material = "", almacenNombre = "",longitud = "", fecha = "",productoID = "",locationID = "",
      almacenID = '', selectedUbicacion = "", usuario = "", folio = "";
  late double  stockTotal;
  late double width;
  late double fontSize;
  late InventariosProceso _inventariosProceso;
  late Almacen almacen;
  Ubicacion? ubicacionEncontrada;
  late bool ubicacionesDepuradas;
  @override
  void initState() {
    fecha = getCurrentDate();
    almacen = widget.almacen;
    almacenID = almacen.almacenID;
    almacenNombre = almacen.nombre!;
    listConteoUno = widget.listConteoUno;
    listConteoDos = widget.listConteoDos;
    _inventariosProceso = widget.inventariosProceso;
    stockTotal = _inventariosProceso.stockTotal;
    material = _inventariosProceso.material;
    productoID = _inventariosProceso.productoID;
    usuario = _inventariosProceso.usuario;
    folio = _inventariosProceso.folio;
    tempListConteoUno = List.from(listConteoUno);
    tempListConteoDos = List.from(listConteoDos);
    setUbicaciones();
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    width = MediaQuery.of(context).size.width;
    fontSize = 11*(width/920);
    return WillPopScope(
      onWillPop: () async{
        return await alertConfirmExit();
      },
      child:  Scaffold(
        appBar: myAppBar(Texts.differences, GestureDetector(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Container(decoration: const BoxDecoration(color: ColorPalette.backgroundColor, borderRadius: BorderRadius.all(Radius.circular(10))),child:
        const Padding(padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5
        ),
        child: Column(children: [
          Row(children: [
            Text("Guardar ", style: TextStyle(color: ColorPalette.primaryColor),),
            Icon(IconLibrary.iconSave, color: ColorPalette.primaryColor,)
          ],),
        ],)),),),onTap: (){
          if(listDiferencias.isNotEmpty){
            myShowDialog(alertDialogConfirmar(Texts.saveFinishDifferences, () async {
              bool guardarConteo = await guardarConteo3();
              //bool guardarConteo = true;
              Navigator.pop(context);
              if(guardarConteo){
                CustomSnackBar.showSuccessSnackBar(context, Texts.addSuccess);
                bool depuracionRealizada = await realizarDepuraciones();
                if(depuracionRealizada){
                  Navigator.of(context).popUntil((route) => route.isFirst);
                  CustomSnackBar.showSuccessSnackBar(context, Texts.successDifferences);
                  Vibration.vibrate(duration: 500);
                }else{
                  CustomSnackBar.showErrorSnackBar(context, Texts.errorSavingRoute);
                }
              }else{
                CustomSnackBar.showErrorSnackBar(context, Texts.errorSavingRoute);
              }
            }), context);
          }else{
            CustomSnackBar.showInfoSnackBar(context, Texts.completeError);
          }
        },), context),
        body: SingleChildScrollView(
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                //texto de información material
                Padding(padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 20),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                  buildTextWithStyle(Texts.material, material),
                  buildTextWithStyle(Texts.storeL, almacenNombre),
                  buildTextWithStyle(Texts.date, fecha),
                  buildTextWithStyle(Texts.available, listConteoUno.first.stockTotal.toString()),
                ],),),
                Padding(padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 20),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                    tabla(Texts.countOne, tempListConteoUno, listConteoUno),
                    tablaDrag(Texts.result, listDiferencias),
                    tabla(Texts.countTwo, tempListConteoDos, listConteoDos),
                  ],),),
              ],
            ),
          )
        ),
      ),
    );
  }

  Widget tabla(String title, List<MovilReporte> tempListMovil, List<MovilReporte> listMovil){
    return SizedBox(child: Column(children: [
      Container(width: width/3-20, padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: const BoxDecoration(borderRadius: BorderRadius.vertical(top: Radius.circular(10)), color: ColorPalette.primaryColor,),
          child: Column(children: [
            Text(title, style: const TextStyle(color: ColorPalette.backgroundColor, fontWeight: FontWeight.bold, fontSize: 15),textAlign: TextAlign.center,),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
              const Text("  Total registrado: ", style: TextStyle(color: ColorPalette.backgroundColor),),
              Text('${listMovil.fold(0.0, (sum, movil) => sum + movil.total_Registrado!).toString()}  ', style: const TextStyle(color: ColorPalette.backgroundColor),textAlign: TextAlign.center,),
            ],),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
              const Text("  Diferencia: ", style: TextStyle(color: ColorPalette.backgroundColor),),
              Text((listMovil.fold(0.0, (sum, movil) => sum + (movil.total_Registrado?? 0.0)) - (listMovil.first.stockTotal?? 0.0)).toStringAsFixed(2),
                style: const TextStyle(color: ColorPalette.backgroundColor),textAlign: TextAlign.center,),
            ],),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
              const Text("  Usuario: ", style: TextStyle(color: ColorPalette.backgroundColor),),
              SizedBox(width: width/3-100,child: Text('${listMovil.first.usuario.toString()}  ', style: const TextStyle(color: ColorPalette.backgroundColor),textAlign: TextAlign.right,),)

            ],)
          ],)),
      Container(width: width/3-20,
          decoration: const BoxDecoration(borderRadius: BorderRadius.vertical(bottom: Radius.circular(10)), color: ColorPalette.backgroundSecondaryColor,),
          child: Padding(padding: const EdgeInsets.symmetric(vertical: 1, horizontal: 3),
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                SizedBox(width: width/10-20,
                  child: Text(Texts.materials, textAlign: TextAlign.center,style: TextStyle(fontSize: fontSize),),
                ),
                SizedBox(width: width/13-20,
                  child:  Text(Texts.amountL, textAlign: TextAlign.center,style: TextStyle(fontSize: fontSize),),
                ),
                SizedBox(width: width/13-20,
                  child:  Text(Texts.length, textAlign: TextAlign.center,style: TextStyle(fontSize: fontSize),),
                ),
                SizedBox(width: width/12-20,
                  child:  Text(Texts.location, textAlign: TextAlign.center,style: TextStyle(fontSize: fontSize),),
                ),
              ],),
              SizedBox(height: MediaQuery.of(context).size.height-250,
                child: ListView.builder(itemCount: tempListMovil.length,
                  itemBuilder: (BuildContext context, int index){
                    return Draggable(
                      data: tempListMovil[index],
                      feedback: myCard(tempListMovil[index]),
                      childWhenDragging: const SizedBox(
                        height: 50.0,
                      ),child: myCard(tempListMovil[index]),
                    );
                  },),)
            ],
            ),
          ))
    ],)
    );
  }
  Widget tablaDrag(String title, List<MovilReporte> listMovil){
    return SizedBox(child: Column(children: [
      Container(width: width/3-20, padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
          decoration: const BoxDecoration(borderRadius: BorderRadius.vertical(top: Radius.circular(10)), color: ColorPalette.primaryColor,),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
              const SizedBox(),
              Text(title, style: const TextStyle(color: ColorPalette.backgroundColor),textAlign: TextAlign.center,),
              GestureDetector(child: const Icon(IconLibrary.iconAdd, color: ColorPalette.backgroundColor,), onTap: (){
                alertCodeManually();
              },)
            ],),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
              const Text("  Total registrado: ", style: TextStyle(color: ColorPalette.backgroundColor),),
              Text('${listMovil.fold(0.0, (sum, movil) => sum + movil.total_Registrado!).toString()}  ', style: const TextStyle(color: ColorPalette.backgroundColor),textAlign: TextAlign.center,),
            ],),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
              const Text("  Diferencia: ", style: TextStyle(color: ColorPalette.backgroundColor),),
              Text((listMovil.fold(0.0, (sum, movil) => sum + movil.total_Registrado!) - (listConteoUno.first.stockTotal?? 0)).toStringAsFixed(2),
                style: const TextStyle(color: ColorPalette.backgroundColor),textAlign: TextAlign.center,),
            ],),
          ],)),
      Container(width: width/3-20,
          decoration: const BoxDecoration(borderRadius: BorderRadius.vertical(bottom: Radius.circular(10)), color: ColorPalette.backgroundSecondaryColor,),
          child: Padding(padding: const EdgeInsets.symmetric(vertical: 1, horizontal: 3),
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                SizedBox(width: width/10-20,
                  child: Text(Texts.materials, textAlign: TextAlign.center,style: TextStyle(fontSize: fontSize),),
                ),
                SizedBox(width: width/13-20,
                  child: Text(Texts.amountL, textAlign: TextAlign.center,style: TextStyle(fontSize: fontSize),),
                ),
                SizedBox(width: width/13-20,
                  child: Text(Texts.length, textAlign: TextAlign.center,style: TextStyle(fontSize: fontSize),),
                ),
                SizedBox(width: width/12-20,
                  child: Text(Texts.location, textAlign: TextAlign.center,style: TextStyle(fontSize: fontSize),),
                ),
              ],),

              SizedBox(height: MediaQuery.of(context).size.height-230,
                child: Column(children: [
                  DragTarget<MovilReporte>(
                    builder: (
                        BuildContext context,
                        List<dynamic> accepted,
                        List<dynamic> rejected,
                        ) {
                      return SizedBox(
                        height: 50.0,
                        width: width/3-20,
                        child: const Center(
                          child: Text(Texts.addProduct),
                        ),
                      );
                    },
                    onAccept: (MovilReporte data) {
                      setState(() {
                        if(tempListConteoUno.contains(data)){
                          tempListConteoUno.remove(data);
                        }else if(tempListConteoDos.contains(data)){
                          tempListConteoDos.remove(data);
                        }
                        listDiferencias.add(data);
                      });
                    },
                  ),
                  SizedBox(height: MediaQuery.of(context).size.height-300,
                    child: ListView.builder(itemCount: listMovil.length,
                      itemBuilder: (BuildContext context, int index){
                        return mySwipeCard(listMovil[index]);
                      },),
                  )
                ],))
            ],
            ),
          ))
    ],)
    );
  }
  Widget myCard(MovilReporte movilReporte){
    return Card(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10),),
      child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
        SizedBox(width: width/10-20,
          child: Text(movilReporte.material, textAlign: TextAlign.center,
            style: TextStyle(color: movilReporte.observaciones == ""? null : ColorPalette.redColor),),
        ),
        SizedBox(width: width/13-20,
          child: Text(movilReporte.codigoUnico.toString(), textAlign: TextAlign.center,),
        ),
        SizedBox(width: width/13-20,
          child: Text(movilReporte.cantidad.toString(), textAlign: TextAlign.center,),
        ),
        SizedBox(width: width/13-20,
          child: Text(movilReporte.ubicacion, textAlign: TextAlign.center,),
        ),
      ],),));
  }
  Widget mySwipeCard(MovilReporte movilReporte){
    return MySwipeTileCard(radius: 10, horizontalPadding: 4, verticalPadding: 4, blur: 1,
      opacity: 0.35, offset: 1,
      containerB: Padding(padding: const EdgeInsets.symmetric(vertical: 1, horizontal: 4),child:
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
        SizedBox(width: width/10-20,
          child: Text(movilReporte.material, textAlign: TextAlign.center,
            style: TextStyle(color: movilReporte.observaciones == ""? null : ColorPalette.redColor),),
        ),
        SizedBox(width: width/13-20,
          child: Text(movilReporte.codigoUnico.toString(), textAlign: TextAlign.center,),
        ),
        SizedBox(width: width/13-20,
          child: Text(movilReporte.cantidad.toString(), textAlign: TextAlign.center,),
        ),
        SizedBox(width: width/13-20,
          child: Text(movilReporte.ubicacion, textAlign: TextAlign.center,),
        ),
      ],),), onTapLR: (){
        inputQuantityManualyPrimary.text = movilReporte.codigoUnico.toString();
        handleAutocompleteValueChanged(movilReporte.ubicacion);
        inputLenghtManualyPrimary.text = movilReporte.cantidad.toString();
        inputIncidencia.text = movilReporte.observaciones;
        editCodeManually(movilReporte);
      }, onTapRL: (){
        myShowDialog(alertDialogConfirmar("Confirmar", (){
          if(listConteoUno.contains(movilReporte)){
            tempListConteoUno.add(movilReporte);
          }else if(listConteoDos.contains(movilReporte)){
            tempListConteoDos.add(movilReporte);
          }
          listDiferencias.remove(movilReporte);
          setState(() {});
          Navigator.pop(context);
        }), context);
      }, containerRL: const Row(children: [
      Icon(IconLibrary.iconDelete, color: ColorPalette.textColor,)
    ],), containerLR: const Row(children: [
      Icon(IconLibrary.iconEdit, color: ColorPalette.textColor,)
    ],),);
  }
  Widget buildTextWithStyle(String label, String value) {
    return Container(
      margin: const EdgeInsets.all(5.0),
      child: Column(children: [
        Text('$label: ',
          style: const TextStyle(
            fontSize: 16, decoration: TextDecoration.none,
            color: ColorPalette.primaryColor, fontWeight: FontWeight.bold,
          ),
        ),
        Text( value,
          style: const TextStyle(
            fontSize: 15, decoration: TextDecoration.none,
            color: ColorPalette.secondaryColor, fontWeight: FontWeight.bold,
          ),
        ),
      ],)
    );
  }
  Widget alertDialogConfirmar(String title,Function() onPressed) {
    return CustomAlertDialog(
      title: title, content: const Text(Texts.wannaContinue),
      actions: <Widget>[
        OutlinedButtonIVRA(
          text: Texts.cancel,
          onPressed: () {
            // Cerrar el diálogo sin realizar la acción de confirmación
            Navigator.of(context).pop(); // Cierra el diálogo
          },
        ),
        ElevatedButtonIVRA(text: Texts.accept, onPressed:onPressed,),
      ],
    );
  }
  Widget alertDialogCodigoProducto(StateSetter setState, BuildContext context){
    return CustomAlertDialog(
      title: Texts.enterNumberNote,
      content: Padding(
        padding: const EdgeInsets.all(1),
        child: Form(
          child: Column(
            children: [
              const SizedBox(height: 15,),
              MyTextfieldIcon(labelText: Texts.noteNumber,
                labelStyle: const TextStyle(fontSize: 15, color: ColorPalette.primaryColor),
                textController: textEditingController, colorLine: ColorPalette.primaryColor,
                suffixIcon: const Icon(IconLibrary.iconFile, color: ColorPalette.primaryColor,),
                textStyle: const TextStyle(fontSize: 15), enabled: true, onTap: (){}, toUpperCase: false,
                keyboardType: TextInputType.number, onChanged: null, ),
            ],
          ),
        ),
      ),
      actions: [
        OutlinedButtonIVRA(
            text: Texts.cancel,
            onPressed: () {
              Navigator.pop(context);
            }),
        ElevatedButtonIVRA(
            text: Texts.accept,
            onPressed: () async {
              if(textEditingController.text != ""){
                Navigator.pop(context);
                //await getRuta(textEditingController.text);
              }else{
                CustomSnackBar.showInfoSnackBar(context, Texts.completeError);
              }
            }
        )
      ],
    );
  }
  Widget alertDialogDepuraciones(BuildContext context1,StateSetter setState1){
    return CustomAlertDialog(
      title: Texts.debugLocations,
      content: Padding(
        padding: const EdgeInsets.all(1),
        child: Form(
          child: Column(
            children: [
              const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(Texts.location, style: TextStyle(color: ColorPalette.primaryColor, fontWeight: FontWeight.bold),),
                Text(Texts.amountL, style: TextStyle(color: ColorPalette.primaryColor, fontWeight: FontWeight.bold),),
                Text(Texts.debug, style: TextStyle(color: ColorPalette.primaryColor, fontWeight: FontWeight.bold),)
              ],),
              for(int i = 0; i < _listUbicacionProducto.length; i++)...[
                myCardDepuracion(i, setState1)
                ],
            ]
          )
        )
      ),
      actions: [
        OutlinedButtonIVRA(
          suffixIcon: const Icon(Icons.delete, color: ColorPalette.buttonColorOutilined,),
            text: Texts.debug,
            onPressed: () {
            ubicacionesDepuradas = false;
            UbicacionProductoProvider ubicacionProductoProvider = UbicacionProductoProvider();
              myShowDialog(alertDialogConfirmar(Texts.debugLocations, () async {
                try{
                  bool depuracion = false;
                  for(int i = 0; i < listDepuracionBool.length; i++){
                    if(listDepuracionBool[i]){
                      depuracion = await ubicacionProductoProvider.setControlUbicacionProductos(_listUbicacionProducto[i].ubicacionProductoId);
                    }else{
                      depuracion = await ubicacionProductoProvider.setStatusUbicacionProductos(_listUbicacionProducto[i].ubicacionProductoId);
                    }
                    if(!depuracion){
                      break;
                    }
                  }
                  if(depuracion){
                    ubicacionesDepuradas = true;

                    Navigator.pop(context1);
                    Navigator.pop(context1);
                    CustomSnackBar.showSuccessSnackBar(context, Texts.debuggingLocationsSuccess);
                  }else{
                    ubicacionesDepuradas = false;
                  }
                }catch (e){
                  ubicacionesDepuradas = false;
                  //Navigator.pop(context1);
                  Navigator.of(context1);
                  CustomSnackBar.showErrorSnackBar(context, Texts.debuggingLocationsError);
                }
              }), context1);
            }),
        ElevatedButtonIVRA(
            text: Texts.undebugged,
            onPressed: () async {
              Navigator.pop(context);
              ubicacionesDepuradas = true;
            }
        )
      ],
    );
  }
  Widget myCardDepuracion(int i, StateSetter setState2){
    return Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Column(children: [
      GestureDetector(child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(_listUbicacionProducto[i].nombre),
        Text(_listUbicacionProducto[i].cantidad.toString()),
        Checkbox(activeColor: ColorPalette.primaryColor,value: listDepuracionBool[i], onChanged: (bool? value){
          listDepuracionBool[i] = value!;
          setState2(() {});
        })
      ]), onTap: (){
        listDepuracionBool[i] = !listDepuracionBool[i];
        setState2(() {});
      },)
    ],),);
  }
  void handleAutocompleteValueChanged(String? value) {
    setState(() {
      selectedUbicacion = value ?? "";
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
                              color: ColorPalette.primaryColor), onValueChanged: (String? value){handleAutocompleteValueChanged(value);},
                            onValueChange: (String? value){handleAutocompleteValueChanged(value);},),
                        if(!showLenght)...[
                          Row(children: [
                            SizedBox(width: MediaQuery.of(context).size.width/3,child:
                            MyTextfieldIcon(
                              labelText: Texts.code.toUpperCase(), textController: inputCodeManualyPrimary,
                              keyboardType: TextInputType.number, toUpperCase: false,
                              suffixIcon: const Icon(IconLibrary.iconQrCode, color: ColorPalette.primaryColor,),
                              onChanged: (text) {
                                setState(() {
                                  if (text.isEmpty && inputQuantityManualyPrimary.text.isNotEmpty
                                      && showLenght == false) {
                                    showLenght = true;
                                    setState(() {});
                                  }else{
                                    if(showLenght == true){
                                      showLenght = false;
                                      setState(() {});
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
                            labelText: Texts.amount, textController: inputQuantityManualyPrimary,
                            keyboardType: TextInputType.number, toUpperCase: true,
                              suffixIcon: const Icon(IconLibrary.iconAddList, color: ColorPalette.primaryColor,),
                              onChanged: (text) {
                                setState(() {
                                  if (text.isNotEmpty && inputCodeManualyPrimary.text.isEmpty
                                      && showLenght == false) {
                                    showLenght = true;
                                    setState(() {});
                                  }else{
                                    if(showLenght == true && text.isEmpty){
                                      showLenght = false;
                                      setState(() {});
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
                              textStyle: const TextStyle(fontSize: 15, color: ColorPalette.primaryColor,),),
                          ],
                        ],
                      ),
                      actions: [
                        SizedBox(width: 120,
                          child: OutlinedButtonIVRA(text: Texts.cancel,
                            onPressed: () {
                              inputCodeManualyPrimary.text = "";
                              inputQuantityManualyPrimary.text = "";
                              inputLenghtManualyPrimary.text = "";
                              showLenght = false;
                              Navigator.of(context1).pop();
                            },
                          ),
                        ),
                        SizedBox(width: 120,
                          child: ElevatedButtonIVRA(text: Texts.accept,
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

  Future<void> addProduct2(String lengthProduct, String cantidadAlerta) async {
    print("longitud $lengthProduct" );
    print("cantidad $cantidadAlerta" );
    if(selectedUbicacion != ""){
      if(sugerenciasFiltradas.contains(selectedUbicacion)){
        double lengthProductDouble = double.parse(lengthProduct);
        int cantidadAlertaInt = int.parse(cantidadAlerta);
        final random = Random.secure();
        final bytes = List<int>.generate(16, (index) => random.nextInt(256));
        final idRegistro = bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join('');

        String ubicacionID = await encontrarUbicacionID(selectedUbicacion);

        SharedPreferences preferences = await SharedPreferences.getInstance();
        String nombreCompleto = preferences.getString("nombreCompleto") ?? "Usuario";
        listDiferencias.add(MovilReporte(
          cantidad: lengthProductDouble,
          ubicacion: selectedUbicacion.toString(),
          observaciones: '',
          estado: 'OK',
          usuario: nombreCompleto,
          folio: "folio",
          material: material,
          codigoUnico: cantidadAlertaInt,
          total_Registrado: cantidadAlertaInt*lengthProductDouble,
          fecha: listDiferencias.isNotEmpty?listDiferencias.first.fecha:listConteoUno.first.fecha,
          stockTotal: listDiferencias.isNotEmpty?listDiferencias.first.stockTotal:listConteoUno.first.stockTotal,
          almacen: listDiferencias.isNotEmpty?listDiferencias.first.almacen:listConteoUno.first.almacen,
          idRegistro: idRegistro,
          horainicio: listDiferencias.isNotEmpty?listDiferencias.first.horainicio:listConteoUno.first.horainicio,
          horafin: listDiferencias.isNotEmpty?listDiferencias.first.horafin:listConteoUno.first.horafin,
          productoID: productoID,
          ubicacionID: ubicacionID,
          statusConteo: 1,
        ));

      }else{
        CustomSnackBar.showWarningSnackBar(context, Texts.barSelectUbicacion);
      }
    }else{
      CustomSnackBar.showWarningSnackBar(context, Texts.barSelectUbicacion);
    }
  }
  void editCodeManually(MovilReporte movilReporte) {
    showDialog(context: context, barrierDismissible: false,
        builder:(BuildContext context1){
          return StatefulBuilder(
              builder: (BuildContext context, StateSetter setState)
              {
                return ScaffoldMessenger(child: Builder(
                  builder: (context) => Scaffold(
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
                          }, textController: inputUbicacion, text: movilReporte.ubicacion,),
                          MyTextfieldIcon(labelText: Texts.amount,
                            textController: inputQuantityManualyPrimary, keyboardType: TextInputType.number,
                            toUpperCase: true, suffixIcon: const Icon(IconLibrary.iconAddList, color: ColorPalette.primaryColor,),
                          ),
                          MyTextfieldIcon(colorLine: ColorPalette.primaryColor,
                            labelText: 'LONGITUD', textController: inputLenghtManualyPrimary,
                            keyboardType: TextInputType.number, toUpperCase: true,
                            labelStyle: const TextStyle(color: ColorPalette.primaryColor,),
                            textStyle: const TextStyle(fontSize: 15, color: ColorPalette.primaryColor,),),
                          MyTextfieldIcon(colorLine: ColorPalette.primaryColor,
                            labelText: 'INCIDENCIA', textController: inputIncidencia, toUpperCase: true,
                            labelStyle: const TextStyle(color: ColorPalette.primaryColor,),
                            textStyle: const TextStyle(fontSize: 15, color: ColorPalette.primaryColor,),),
                        ],
                      ),
                      actions: [
                        SizedBox(width: 120,
                          child: OutlinedButtonIVRA(text: Texts.cancel,
                            onPressed: () {
                              inputCodeManualyPrimary.text = "";
                              inputQuantityManualyPrimary.text = "";
                              inputLenghtManualyPrimary.text = "";
                              showLenght = false;
                              inputIncidencia.text = "";
                              Navigator.of(context1).pop();
                            },
                          ),
                        ),
                        SizedBox(width: 120,
                          child: ElevatedButtonIVRA(text: Texts.accept,
                            onPressed: () async {
                              if (inputQuantityManualyPrimary.text.isEmpty ||
                                  selectedUbicacion.isEmpty) {
                                CustomSnackBar.showInfoSnackBar(context, Texts.completeError);
                              } else {
                                // Guardar incidencia
                                if(sugerenciasFiltradas.contains(selectedUbicacion)){
                                  movilReporte.codigoUnico = double.parse(inputQuantityManualyPrimary.text).toInt();
                                  movilReporte.ubicacion = selectedUbicacion;
                                  movilReporte.cantidad = double.parse(inputLenghtManualyPrimary.text);
                                  movilReporte.observaciones = inputIncidencia.text;
                                  String ubicacionID = await encontrarUbicacionID(selectedUbicacion);
                                  movilReporte.ubicacionID = ubicacionID;

                                  inputCodeManualyPrimary.text = "";
                                  inputQuantityManualyPrimary.text = "";
                                  inputLenghtManualyPrimary.text = "";
                                  showLenght = false;
                                  inputIncidencia.text = "";
                                  setState((){});
                                  Navigator.of(context).pop();
                                }else{
                                  CustomSnackBar.showWarningSnackBar(context, Texts.barSelectUbicacion);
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
  String getCurrentDate() {
    final now = DateTime.now();
    final year = now.year.toString();
    final month = now.month.toString().padLeft(2,'0');
    final day = now.day.toString().padLeft(2,'0');

    return '$year-$month-$day';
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
  Future<dynamic> alertConfirmExit() {
    return showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return CustomAlertDialog(
              title: Texts.exitCountTwo,
              content:const Text(Texts.alertRegistryExit),
              actions: <Widget>[
                SizedBox(width: 120,
                  child: OutlinedButtonIVRA(text: Texts.cancel,
                    onPressed: () {
                      Navigator.of(context).pop(false);
                    },
                  ),
                ),
                SizedBox(width: 120,
                  child: ElevatedButtonIVRA(text: Texts.accept,
                    onPressed: () {
                      Navigator.of(context).pop(true);
                      Navigator.pop(context);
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
  Future<void> addCodeManually2(BuildContext context, String code, String cantidadAlerta) async {
    int index = 0;
    bool existeRegistro = false;
    if (selectedUbicacion == "") {
      CustomSnackBar.showWarningSnackBar(context, Texts.barSelectUbicacion);
    }else if(sugerenciasFiltradas.contains(selectedUbicacion)){
      LoadingDialog.showLoadingDialog(context, Texts.loadingData);
      for(MovilReporte x in listDiferencias){
        await getCodigoProducto2(code, productoID);
        if(x.ubicacion == selectedUbicacion && x.cantidad == double.parse(longitud).toInt()){
          existeRegistro = true;
          break;
        }
        index ++;
      }
      setState(() {
        cantidadAlerta = inputQuantityManualyPrimary.text;
      });
      String ubicacionID = await encontrarUbicacionID(selectedUbicacion);
      if (existeRegistro) {
        listDiferencias[index].codigoUnico = (listDiferencias[index].codigoUnico! + double.parse(cantidadAlerta).toInt());
        setState(() {});
        LoadingDialog.hideLoadingDialog(context);
        Navigator.of(context).pop();
      } else {
        if (listDiferencias.isEmpty) {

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
                  SizedBox(width: 120,
                    child: OutlinedButtonIVRA(text: Texts.cancel,
                      onPressed: () {
                        Navigator.of(context1).pop();
                      },
                    ),
                  ),
                  SizedBox(width: 120,
                    child:
                    ElevatedButtonIVRA(text: Texts.accept,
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
    print("longitud $lengthProduct" );
    print("cantidad $cantidadAlerta" );
    double lengthProductDouble = double.parse(lengthProduct);
    int cantidadAlertaInt = int.parse(cantidadAlerta);

    SharedPreferences preferences = await SharedPreferences.getInstance();
    String nombreCompleto = preferences.getString("nombreCompleto") ?? "Usuario";
    listDiferencias.add(MovilReporte(
        cantidad: lengthProductDouble,
        ubicacion: selectedUbicacion,
        observaciones: '',
        estado: 'OK',
        usuario: nombreCompleto,
        folio: folio,
        material: material,
        codigoUnico: cantidadAlertaInt,
        total_Registrado: listConteoUno.first.total_Registrado,
        fecha: listConteoUno.first.fecha,
        stockTotal: listConteoUno.first.stockTotal,
        almacen: listConteoUno.first.almacen,
        idRegistro: listConteoUno.first.idRegistro,
        horainicio: listConteoUno.first.horainicio,
        horafin: listConteoUno.first.horafin,
        productoID: productoID,
        ubicacionID: ubicacionID,
        statusConteo: 3,
    ));

  }
  Future<void> setUbicaciones() async {
    try {
      ubicacionesWS = widget.ubicacionesWS;
      if (ubicacionesWS.isNotEmpty) {
        setState(() {
          sugerenciasFiltradas = widget.sugerenciasFiltradas;
        });
      } else {
        CustomSnackBar.showInfoSnackBar(
            context, 'No contiene ubicaciones el almacen');
      }
    } catch (e) {
      connectionExceptionHandler.handleConnectionException(context, e);
    }
  }
  Future<bool> guardarConteo3() async {
    ///Proceso en Operaciones Ivra
    ///Primero se cambian a historicos el conteo con (PMovil_Cambiar_Historicos)
    ///despues se obtienen una lista de movil reporte con ubicacion con su id, cantidad y producto (Select)
    ///despues se publica en ubicacion producto (PUbicacion_Producto_GENERAR)
    ///enseguida se pone la fecha fin al historico (PMovil_Inventarios_FechaFin_UPDATE)
    ///por ultimo trae ubicaciones anteriores para seleccionar si queremos depurar las ubicaciones
    ///si se escoge depurar pone estatus de control 3

    ///En ivra app se va cambiar el proceso
    ///Se va poner la fecha fin y cambiar a historico en un mismo proceso (PMovil_Inventarios_FechaFin_UPDATE)
    ///Se va subir el registro de conteo3
    ///se va hacer la publicacion ubicacion producto
    ///por ultimo trae ubicaciones anteriores para seleccionar si queremos depurar las ubicaciones
    ///si se escoge depurar pone estatus de control 3
    try{
      LoadingDialog.showLoadingDialog(context, Texts.loadingData);
      CambiarHistoricosProvider cambiarHistoricosProvider = CambiarHistoricosProvider();
      P_Movil_ReporteController p_movil_reporteController = P_Movil_ReporteController();

      SharedPreferences preferences = await SharedPreferences.getInstance();
      String nombreCompleto = preferences.getString("nombreCompleto") ?? "Usuario";
      ///Se va pone la fecha fin y cambiar a historico en un mismo proceso (PMovil_Inventarios_FechaFin_UPDATE)
      bool cambiarHistorico = await cambiarHistoricosProvider.postCambiarHistoricos(folio);
      double totalRegistrado = 0;
      String fechaActual = getCurrentDate();
      bool conteoTres = false, publicacionProducto = false;
      if(cambiarHistorico){
        for(MovilReporte x in listDiferencias){
          final random = Random.secure();
          final bytes = List<int>.generate(16, (index) => random.nextInt(256));
          final idRegistro = bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join('');
          totalRegistrado = (x.cantidad * x.codigoUnico!).toDouble();

          P_Movil_Reporte2 miReporte = P_Movil_Reporte2(
            cantidad: x.codigoUnico.toString(),// CANTIDAD POR REGISTRO ESCANEADOS
            contenido: x.cantidad.toString(),//LONGITUD
            total_registrado: totalRegistrado.toString(),//MULTIPLICAR REGISTROS ESCANEADOS POR LONGITUD
            ubicacion: x.ubicacion,
            estado: x.status.toString(),
            usuario: nombreCompleto,
            folio: folio,
            material:material,
            fecha: fechaActual,
            stocktotal: stockTotal.toString(),
            almacen: almacenNombre,
            observaciones:  x.observaciones,
            id_registro: idRegistro,
            horainicio: x.horainicio ?? "",
            horafin: x.horaFin2 ?? "",
            productoId: productoID,
            ubicacionId: x.ubicacionID ?? "",
            statusConteo: '3',
          );
          CambiarHistoricosConteo3 conteo3 = await CambiarHistoricosConteo3(
              ubicacion: x.ubicacion, cantidad: totalRegistrado,
              productoId: productoID, ubicacionId: x.ubicacionID!);
          ///Se sube el registro de conteo3
          conteoTres = await p_movil_reporteController.postConteo3(miReporte);

          ///se hace la publicacion ubicacion producto
          publicacionProducto = await cambiarHistoricosProvider.postPublicacionProducto(conteo3, 1);
          if(!conteoTres && !publicacionProducto){
            LoadingDialog.hideLoadingDialog(context);
            return false;
            //break;
          }
        }
      }
      LoadingDialog.hideLoadingDialog(context);
      if(!cambiarHistorico && !conteoTres && !publicacionProducto){
        return false;
      }
      return true;
    }catch (e){
      connectionExceptionHandler.handleConnectionException(context, e);
      LoadingDialog.hideLoadingDialog(context);
      return false;
    }
  }
  Future<bool> realizarDepuraciones() async {
    LoadingDialog.showLoadingDialog(context, Texts.loadingData);
    UbicacionProductoProvider ubicacionProductoProvider = UbicacionProductoProvider();
    _listUbicacionProducto = await ubicacionProductoProvider.getUbicacionProductos(productoID);
    List<UbicacionProducto> tempListUbicacionProducto = List.from(_listUbicacionProducto);
    for(UbicacionProducto x in tempListUbicacionProducto){
      for(MovilReporte y in listDiferencias){
        if(x.ubicacionId == y.ubicacionID){
          _listUbicacionProducto.remove(x);
        }
      }
    }
    if(_listUbicacionProducto.isNotEmpty){
      listDepuracionBool.clear();
      for(int i = 0; i <_listUbicacionProducto.length; i++){
        listDepuracionBool.add(true);
      }
      LoadingDialog.hideLoadingDialog(context);
      await showDialog(context: context, barrierDismissible: false,
          builder:(BuildContext context){
            return StatefulBuilder(
                builder: (BuildContext context, StateSetter setState1)
                {
                  return ScaffoldMessenger(child: Builder(
                    builder: (context) => Scaffold(
                        backgroundColor: Colors.transparent,
                        body: alertDialogDepuraciones(context, setState1)
                    ),
                  )
                  );
                }
            );
          });
    }else{
      ubicacionesDepuradas = true;
    }
    return ubicacionesDepuradas;
  }
}
