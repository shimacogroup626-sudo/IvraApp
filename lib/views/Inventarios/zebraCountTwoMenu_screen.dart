/*
@autor: Fabrizio Moreno Mejía
@contacto: fabriziomm2001@gmail.com
@fecha creación: 17-01-2023
 */
import 'dart:async';

import 'package:expandable/expandable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ivra_app/controllers/InventarioController/inventariosProcesoController.dart';
import 'package:ivra_app/controllers/InventarioController/movilReporteController.dart';
import 'package:ivra_app/models/InventarioModels/inventariosProceso.dart';
import 'package:ivra_app/utils/texts.dart';
import 'package:ivra_app/views/Inventarios/conteoUnoTablet_screen.dart';
import 'package:ivra_app/views/Inventarios/tabletConteoDos_screen.dart';
import 'package:ivra_app/views/Inventarios/zebraEscanerConteoDos_screen.dart';
import 'package:ivra_app/widgets/MyShowDialog.dart';
import 'package:ivra_app/widgets/my_textfieldicon.dart';
import 'package:shimmer/shimmer.dart';
import '../../controllers/InventarioController/almacenProvider.dart';
import '../../controllers/InventarioController/ubicacionProvider.dart';
import '../../models/InventarioModels/MovilReporte.dart';
import '../../models/InventarioModels/almacen.dart';
import '../../models/InventarioModels/ubicacion.dart';
import '../../utils/color_palette.dart';
import '../../utils/icon_library.dart';
import '../../widgets/appBar_decoration.dart';
import '../../widgets/customNoData.dart';
import '../../widgets/elevatedButton.dart';
import '../../widgets/MyDateUtils.dart';
import '../../widgets/customAlertDialog.dart';
import '../../widgets/customExpandable.dart';
import '../../widgets/customSnackBar.dart';
import '../../widgets/handleException.dart';
import '../../widgets/loadingDialog.dart';
import '../../widgets/outlinedButton.dart';

class ZebraCountTwoMenuScreen extends StatefulWidget{
  ZebraCountTwoMenuScreen({Key? key}) : super(key:key);
  @override
  _ZebraCountTwoMenuScreen createState() => _ZebraCountTwoMenuScreen();
}

class _ZebraCountTwoMenuScreen extends State<ZebraCountTwoMenuScreen>{
  TextEditingController _dateInitial = TextEditingController(), _dateFinal = TextEditingController(),
      _buscador = TextEditingController(), password = TextEditingController();
  double width = 0;
  ///Date
  DateTime selected = DateTime.now();
  DateTime initial = DateTime(2000);
  DateTime last = DateTime(2025);
  DateTime today = DateTime.now();
  bool _isLoading = true;
  bool isEmpty = false;
  //List<MovilReporte> filteredMovilReporte = [];
  List<Almacen> almacenesWS = [];
  List<InventariosProceso> filteredInventariosProceso = [];
  List<MovilReporte> listMovilReporte = [];
  List<InventariosProceso> listInventariosProceso = [];
  List<Ubicacion> ubicacionesWS = [];
  List<String> sugerenciasFiltradas = [];
  @override
  void initState(){
    super.initState();
    _getDatos();
    const timeLimit = Duration(seconds: 10);
    Timer(timeLimit, () {
      if(listInventariosProceso.isEmpty){
        if(!isEmpty){
          setState(() {
            _isLoading = false;
          });
        }
      }else{
        _isLoading = false;
      }
    });
  }
  @override
  Widget build(BuildContext context){
    final size = MediaQuery.of(context).size;
    width = size.width;
    if(size.width < 370 && size.height < 600){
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
  Widget bodyPortrait(){
    return Scaffold(
      backgroundColor: ColorPalette.backgroundSecondaryColor,
      appBar: myAppBar(Texts.secondCount, null, context),
      body: RefreshIndicator(onRefresh: (() async {
    await _getDatos();//_searchUsers();
    }), color: ColorPalette.primaryColor, child:Container(
        color: ColorPalette.backgroundSecondaryColor,
        height: MediaQuery.of(context).size.height,
        child:SingleChildScrollView(
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10), child:
            Column(children: [
              MyExpandable(isExpanded: false,header: const Padding(padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  child:
                  Row(children: [
                    SizedBox(width: 10,),
                    Text(Texts.filters, style: TextStyle(
                      color: ColorPalette.primaryColor, fontSize: 18.0, fontWeight: FontWeight.bold,),),
                  ],)),
                expanded: Padding(padding: const EdgeInsets.only(left: 10, bottom: 10, right: 10),
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    children: [

                      SizedBox(width: width-50,child:
                      MyTextfieldIcon(labelText: Texts.datesRange, textStyle: const TextStyle(color: ColorPalette.primaryColor),
                        labelStyle: const TextStyle(color: ColorPalette.primaryColor), textController: _dateInitial,
                        colorLineBase: ColorPalette.primaryColor, suffixIcon: const Icon(IconLibrary.iconCalendar, color: ColorPalette.primaryColor,),
                        colorLine: ColorPalette.primaryColor, enabled: false, toUpperCase: false, onTap: () async {
                          _dateInitial.text = "";_dateFinal.text = "";
                          await MyDateUtils.displayDatePicker(context, _dateInitial, selected, initial, last);
                          if(_dateInitial.text != ""){
                            await MyDateUtils.displayDatePicker(context, _dateFinal, selected, initial, last);
                            if(_dateFinal.text != ""){
                              _getDatosByDate(_dateInitial.text, _dateFinal.text);
                              _dateInitial.text = "${_dateInitial.text} / ${_dateFinal.text}";
                              setState(() {});
                            }else{
                              _getDatos();
                              _dateInitial.text = "";_dateFinal.text = "";
                              setState(() {});
                            }
                          }else{
                            _getDatos();
                            _dateInitial.text = "";_dateFinal.text = "";
                            setState(() {});
                          }
                        },
                      ),),
                      SizedBox(width: width-50, child: MyTextfieldIcon(
                        textController: _buscador, labelText: Texts.seeker,
                        labelStyle: const TextStyle(fontSize: 14, color: ColorPalette.primaryColor),
                        suffixIcon: const Icon(IconLibrary.iconFilter, color: ColorPalette.primaryColor),
                        textStyle: const TextStyle(fontSize: 14),
                        colorLine: ColorPalette.primaryColor, enabled: true, toUpperCase: true,
                        keyboardType: null, onChanged: (String? value){
                        _searchProductos(value ?? "");
                      },
                      ),),
                    ],
                  ),
                ),
                backgroundColor:  ColorPalette.backgroundSecondaryColor,
                theme: const ExpandableThemeData(
                  iconColor: ColorPalette.primaryColor, // Cambia el color del icono aquí
                ),
              ),
              FutureBuilder<List<InventariosProceso>>(
                future: getDatos(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: _buildLoadingIndicatorPortrait(10, width));
                  } else {
                    final listProducto = snapshot.data ?? [];
                    if (listProducto.isNotEmpty) {
                      return listConteosPortrait(filteredInventariosProceso);
                    } else {
                      if(!isEmpty){
                        if(_isLoading){
                          return Center(child: _buildLoadingIndicatorPortrait(10, width));
                        }else{
                          return Center(child: NoDataWidget());
                        }
                      }else{
                        return Center(child: NoDataWidget(text: "No existen diferencias en este rango de fechas",));
                      }
                    }
                  }
                },
              )
            ],)
            )
        )
    ),
      )
    );
  }
  Widget bodyLandscape(){
    return Scaffold(
        backgroundColor: ColorPalette.backgroundSecondaryColor,
        appBar: myAppBar(Texts.secondCount, null, context),
        body:
        RefreshIndicator(onRefresh: (() async {
          await _getDatos();
          //_searchUsers();
        }), color: ColorPalette.primaryColor, child:Container(
            color: ColorPalette.backgroundSecondaryColor,
            height: MediaQuery.of(context).size.height,
            child:SingleChildScrollView(
                child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10), child:
                Column(children: [
                  MyExpandable(isExpanded: false,header: const Padding(padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                      child:
                      Row(children: [
                        SizedBox(width: 10,),
                        Text(Texts.filters, style: TextStyle(
                          color: ColorPalette.primaryColor, fontSize: 18.0, fontWeight: FontWeight.bold,),),
                      ],)),
                    expanded: Padding(padding: const EdgeInsets.only(left: 10, bottom: 10, right: 10),
                      child: Row(
                        mainAxisSize: MainAxisSize.max, mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SizedBox(width: width/2-50,child: MyTextfieldIcon(labelText: Texts.datesRange,
                            textStyle: const TextStyle(color: ColorPalette.primaryColor),
                            labelStyle: const TextStyle(color: ColorPalette.primaryColor), textController: _dateInitial,
                            colorLineBase: ColorPalette.primaryColor, suffixIcon: const Icon(IconLibrary.iconCalendar, color: ColorPalette.primaryColor,),
                            colorLine: ColorPalette.primaryColor, enabled: false, toUpperCase: false, onTap: () async {
                              _dateInitial.text = "";_dateFinal.text = "";
                              await MyDateUtils.displayDatePicker(context, _dateInitial, selected, initial, last);
                              if(_dateInitial.text != ""){
                                await MyDateUtils.displayDatePicker(context, _dateFinal, selected, initial, last);
                                if(_dateFinal.text != ""){
                                  _getDatosByDate(_dateInitial.text, _dateFinal.text);
                                  _dateInitial.text = "${_dateInitial.text} / ${_dateFinal.text}";
                                  setState(() {});
                                }else{
                                  _getDatos();
                                  _dateInitial.text = "";_dateFinal.text = "";
                                  setState(() {});
                                }
                              }else{
                                _getDatos();
                                _dateInitial.text = "";_dateFinal.text = "";
                                setState(() {});
                              }
                            },
                          ),),
                          SizedBox(width: width/2-50, child: MyTextfieldIcon(
                            textController: _buscador, labelText: "Buscador",
                            labelStyle: const TextStyle(fontSize: 14, color: ColorPalette.primaryColor),
                            suffixIcon: const Icon(IconLibrary.iconFilter, color: ColorPalette.primaryColor),
                            textStyle: const TextStyle(fontSize: 14),
                            colorLine: ColorPalette.primaryColor, enabled: true, toUpperCase: true,
                            keyboardType: null, onChanged: (String? value){
                            _searchProductos(value ?? "");
                          },
                          ),),
                        ],
                      ),
                    ),
                    backgroundColor:  ColorPalette.backgroundSecondaryColor,
                    theme: const ExpandableThemeData(
                      iconColor: ColorPalette.primaryColor, // Cambia el color del icono aquí
                    ),
                  ),
                  FutureBuilder<List<InventariosProceso>>(
                    future: getDatos(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Center(child: _buildLoadingIndicatorLandscape(10, width/2));
                      } else {
                        final listProducto = snapshot.data ?? [];
                        if (listProducto.isNotEmpty) {
                          return listConteosLandscape(filteredInventariosProceso);
                        } else {
                          if(!isEmpty){
                            if(_isLoading){
                              return Center(child: _buildLoadingIndicatorLandscape(10, width/2));
                            }else{
                              return Center(child: NoDataWidget());
                            }
                          }else{
                            return Center(child: NoDataWidget(text: "No existen diferencias en este rango de fechas",));
                          }
                        }
                      }
                    },
                  )
                ],)
                )
            )
        ),
        )
    );
  }
  Widget myCard(InventariosProceso movilReporte, int i, double width){
    return Card(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15),),
      color: Colors.white, borderOnForeground: true, elevation: 5,
      child: SizedBox(width: width,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9,vertical: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween, //inicio de datos de la tabla
            children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                Row(children: [
                  const Text("${Texts.date} : "),
                  Text(movilReporte.fecha,
                    style: const TextStyle(color: ColorPalette.primaryColor, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ],),
                Icon(IconLibrary.iconWatch, color: getDiferenciaFechas(movilReporte.fecha)<3 ? ColorPalette.greenMenuColor: ColorPalette.redColor,)
              ],),
              Row(children: [
                const Text("${Texts.materials} : "),
                SizedBox(width: width-130,child: Text(movilReporte.material,
                  style: const TextStyle(color: ColorPalette.primaryColor, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.left,
                ),)
              ],),
              Row(children: [
                const Text("${Texts.user} : "),
                SizedBox(width: width-130,child: Text(movilReporte.usuario,
                  style: const TextStyle(color: ColorPalette.primaryColor, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.left,
                ),)
              ],),
              Row(children: [
                const Text("${Texts.storeL} : "),
                SizedBox(width: width-140,child: Text(movilReporte.almacen.toString(),
                  style: const TextStyle(color: ColorPalette.primaryColor, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.left,
                ),)
              ],),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                SizedBox(width: width/3-20,child: const Text("${Texts.physical} :"),),
                SizedBox(width: width/3-20,child: const Text("${Texts.system} :"),),
                SizedBox(width: width/3-20,child: const Text("${Texts.difference} :"),),
              ],),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                SizedBox(width: width/3-20,child:
                Text(movilReporte.total_registrado.toString(),style: const TextStyle(color: ColorPalette.primaryColor, fontWeight: FontWeight.bold),),),
                SizedBox(width: width/3-20,child:
                Text(movilReporte.stockTotal.toString(), style: const TextStyle(color: ColorPalette.primaryColor, fontWeight: FontWeight.bold),),),
                SizedBox(width: width/3-20,child:
                Text((movilReporte.total_registrado - movilReporte.stockTotal).toStringAsFixed(2),
                  style: TextStyle(color: (movilReporte.total_registrado-movilReporte.stockTotal)>0?ColorPalette.greenMenuColor: ColorPalette.redColor, fontWeight: FontWeight.bold),),),
              ],),
            ],
          ),),),);
  }
  Widget listConteosPortrait(List<InventariosProceso> listMovilReporte){
    return  Column(children: [
      for(int i = 0; i < listMovilReporte.length; i++)...[
        GestureDetector(onTap: (){
          myShowDialog(alertDialogConfirmarConteo2(i), context);
        },child: myCard(listMovilReporte[i], i, width))
      ]
    ],);
  }
  Widget listConteosLandscape(List<InventariosProceso> listMovilReporte){
    return  Column(children: [
      for(int i = 0; i < listMovilReporte.length; i=i+2)...[
        Row(children: [GestureDetector(onTap: (){
          myShowDialog(alertDialogOpcionesConteo2(i), context);
        },onLongPress: (){
          myShowDialog(alertDialogEliminarConteo2(i), context);
        },
            child: myCard(listMovilReporte[i], i, width/2-20)),
          if(listMovilReporte.length > i+1)...[
            GestureDetector(onTap: (){
            myShowDialog(alertDialogOpcionesConteo2(i+1), context);
          },child: myCard(listMovilReporte[i+1], i+1, width/2-20))
          ]
        ],)
      ]
    ],);
  }
  Widget alertDialogConfirmarConteo2(int index){
    return CustomAlertDialog(
      title: Texts.countTwo,
      content: const Padding(
        padding: EdgeInsets.all(1),
        child: Form(
          child: Column(
            children: [
              Text(Texts.wannaDoCountTwo)
            ]
          ),
        ),
      ),
      actions: [
        OutlinedButtonIVRA(
            text: Texts.cancel, width: 115,
            onPressed: () {
              Navigator.pop(context);
            }),
        ElevatedButtonIVRA(
            text: Texts.accept, width: 115,
            onPressed: () async {
              LoadingDialog.showLoadingDialog(context, Texts.loadingData);
              await getAlmacenes();
              listMovilReporte = await getConteoUnoDetails(filteredInventariosProceso[index].folio);
              LoadingDialog.hideLoadingDialog(context);
              if(ubicacionesWS.isNotEmpty && almacenesWS.isNotEmpty && sugerenciasFiltradas.isNotEmpty){
                await Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                      builder: (context) =>  ZebraScannerConteoDos(almacenesWS: almacenesWS, sugerenciasFiltradas: sugerenciasFiltradas,
                        ubicacionesWS: ubicacionesWS, inventariosProceso: filteredInventariosProceso[index], listConteoUno: listMovilReporte,)),
                );
                almacenesWS = [];
                ubicacionesWS = [];
                sugerenciasFiltradas = [];
                //await _getDatos();
              }else{
                CustomSnackBar.showErrorSnackBar(context, Texts.errorGettingData);
              }
            }
        )
      ],
    );
  }
  Widget alertDialogConfirmarConteo2Tablet(int index){
    return CustomAlertDialog(
      title: Texts.countTwo,
      content: const Padding(
        padding: EdgeInsets.all(1),
        child: Form(
          child: Column(
              children: [
                Text(Texts.wannaDoCountTwo)
              ]
          ),
        ),
      ),
      actions: [
        OutlinedButtonIVRA(
            text: Texts.cancel, width: 115,
            onPressed: () {
              Navigator.pop(context);
            }),
        ElevatedButtonIVRA(
            text: Texts.accept, width: 115,
            onPressed: () async {
              LoadingDialog.showLoadingDialog(context, Texts.loadingData);
              await getAlmacenes();
              listMovilReporte = await getConteoUnoDetails(filteredInventariosProceso[index].folio);
              LoadingDialog.hideLoadingDialog(context);
              if(ubicacionesWS.isNotEmpty && almacenesWS.isNotEmpty && sugerenciasFiltradas.isNotEmpty){
                await Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                      builder: (context) =>  TabletConteoDosScreen(almacenesWS: almacenesWS, sugerenciasFiltradas: sugerenciasFiltradas,
                        ubicacionesWS: ubicacionesWS, inventariosProceso: filteredInventariosProceso[index], listConteoUno: listMovilReporte,)),
                );
                almacenesWS = [];
                ubicacionesWS = [];
                sugerenciasFiltradas = [];
                await _getDatos();
              }else{
                CustomSnackBar.showErrorSnackBar(context, Texts.errorGettingData);
              }
            }
        )
      ],
    );
  }
  Widget alertDialogConfirmarEditar(int index){
    return CustomAlertDialog(
      title: Texts.countOne,
      content: const Padding(
        padding: EdgeInsets.all(1),
        child: Form(
          child: Column(
              children: [
                Text(Texts.wannaEditCountOne)
              ]
          ),
        ),
      ),
      actions: [
        OutlinedButtonIVRA(
            text: Texts.cancel, width: 115,
            onPressed: () {
              Navigator.pop(context);
            }),
        ElevatedButtonIVRA(
            text: Texts.accept, width: 115,
            onPressed: () async {
              LoadingDialog.showLoadingDialog(context, Texts.loadingData);
              await getAlmacenes();
              listMovilReporte = await getConteoUnoDetails(filteredInventariosProceso[index].folio);
              LoadingDialog.hideLoadingDialog(context);
              if(ubicacionesWS.isNotEmpty && almacenesWS.isNotEmpty && sugerenciasFiltradas.isNotEmpty){
                await Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                      builder: (context) =>  ConteoUnoEditarTablet(almacenesWS: almacenesWS, sugerenciasFiltradas: sugerenciasFiltradas,
                        ubicacionesWS: ubicacionesWS, inventariosProceso: filteredInventariosProceso[index], listConteoUno: listMovilReporte,)),
                );
                almacenesWS = [];
                ubicacionesWS = [];
                sugerenciasFiltradas = [];
                await _getDatos();
              }else{
                CustomSnackBar.showErrorSnackBar(context, Texts.errorGettingData);
              }
            }
        )
      ],
    );
  }
  Widget alertDialogOpcionesConteo2(int index){
    return CustomAlertDialog(
      title: 'Conteo 2',
      content: const Padding(
        padding: EdgeInsets.all(1),
        child: Form(
          child: Column(
              children: [
                Text("¿Qué deseas realizar?")
              ]
          ),
        ),
      ),
      actions: [
        OutlinedButtonIVRA(
          text: Texts.cancel, width: 180,
          onPressed: () {
            Navigator.pop(context);
          }),
        ElevatedButtonIVRA(
            text: "Editar 1° conteo", width: 180,
            onPressed: () {
              Navigator.pop(context);
              myShowDialog(alertDialogConfirmarEditar(index), context);
            }),
        ElevatedButtonIVRA(
            text: "Realizar 2° conteo", width: 180,
            onPressed: () async {
              Navigator.pop(context);
              myShowDialog(alertDialogConfirmarConteo2Tablet(index), context);
            }
        )
      ],
    );
  }

  Widget alertDialogEliminarConteo2(int index){
    return CustomAlertDialog(
      title: 'Conteo 1',
      content: Padding(
        padding: const EdgeInsets.all(1),
        child: Form(
          child: Column(
              children: [
                const Text("¿Estás seguro que deseas eliminar el registro?"),
                MyTextfieldIcon(labelText: "Contraseña", textController: password)
              ]
          ),
        ),
      ),
      actions: [
        OutlinedButtonIVRA(
            text: Texts.cancel, width: 180,
            onPressed: () {
              Navigator.pop(context);
            }),
        ElevatedButtonIVRA(
            text: "Aceptar", width: 180,
            onPressed: () async {
              if(password.text == "Inv!123@"){
                Navigator.pop(context);
                LoadingDialog.showLoadingDialog(context, Texts.loadingData);
                P_Movil_ReporteController movilReporteProvider = P_Movil_ReporteController();
                bool result = await movilReporteProvider.eliminarConteoUno(filteredInventariosProceso[index].folio);
                LoadingDialog.hideLoadingDialog(context);
                if(result) {
                  CustomSnackBar.showSuccessSnackBar(context, "Registro eliminado");
                  Future.delayed(Duration(milliseconds: 200), () {
                    LoadingDialog.showLoadingDialog(context, Texts.loadingData);
                    _getDatos();
                    LoadingDialog.hideLoadingDialog(context);
                  });

                }else{
                  CustomSnackBar.showErrorSnackBar(context, "Error al eliminar el registro");
                }
              }else{
                CustomSnackBar.showErrorSnackBar(context, "Contraseña incorrecta");
              }
            }),
        
      ],
    );
  }
  Widget _buildLoadingIndicatorPortrait(int n, double width) {
    List<Widget> buttonList = List.generate(n, (index) {
      return myCardEsqueleto(width);
    });
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.max,
        children: buttonList,
      ),
    );
  }
  Widget _buildLoadingIndicatorLandscape(int n, double width) {
    List<Widget> buttonList = List.generate(n, (index) {
      return Row(children: [
        myCardEsqueleto(width),myCardEsqueleto(width)
      ],);
    });
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.max,
        children: buttonList,
      ),
    );
  }
  Widget myCardEsqueleto(double width){
    return Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15),),
        color: Colors.white,
        borderOnForeground: true,
        elevation: 10,
        child: SizedBox(width: width-20,child: Padding(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2.5),
          child: Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            enabled: true,
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 18, margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
                    width: 50, decoration:
                  BoxDecoration(
                    color: Colors.grey,
                    borderRadius: BorderRadius.circular(10),
                  ),),
                  Container(
                    height: 18, margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
                    width: 120, decoration:
                  BoxDecoration(
                    color: Colors.grey,
                    borderRadius: BorderRadius.circular(10),
                  ),),
                ],),
              Row(children: [
                Container(
                  height: 16, margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
                  width: width-60, decoration:
                BoxDecoration(
                  color: Colors.grey,
                  borderRadius: BorderRadius.circular(10),
                ),),
              ],),
              Row(children: [
                Container(
                  height: 16, margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
                  width: width-60, decoration:
                BoxDecoration(
                  color: Colors.grey,
                  borderRadius: BorderRadius.circular(10),
                ),),
              ],),
              Row(children: [
                Container(
                  height: 16, margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
                  width: width-60, decoration:
                BoxDecoration(
                  color: Colors.grey,
                  borderRadius: BorderRadius.circular(10),
                ),
                ),
              ],),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                Container(
                  height: 18, margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
                  width: 85, decoration:
                BoxDecoration(
                  color: Colors.grey,
                  borderRadius: BorderRadius.circular(10),
                ),),
                Container(
                  height: 18, margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
                  width: 85, decoration:
                BoxDecoration(
                  color: Colors.grey,
                  borderRadius: BorderRadius.circular(10),
                ),),
                Container(
                  height: 18, margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
                  width: 85, decoration:
                BoxDecoration(
                  color: Colors.grey,
                  borderRadius: BorderRadius.circular(10),
                ),),
              ],),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                Container(
                  height: 18, margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
                  width: 85, decoration:
                BoxDecoration(
                  color: Colors.grey,
                  borderRadius: BorderRadius.circular(10),
                ),),
                Container(
                  height: 18, margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
                  width: 85, decoration:
                BoxDecoration(
                  color: Colors.grey,
                  borderRadius: BorderRadius.circular(10),
                ),),
                Container(
                  height: 18, margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
                  width: 85, decoration:
                BoxDecoration(
                  color: Colors.grey,
                  borderRadius: BorderRadius.circular(10),
                ),),
              ],),
            ],
            ),
          ),
        ),)
    );
  }
  Future<List<MovilReporte>> getConteoUnoDetails (String folio) async {
    final movilReporteProvider= P_Movil_ReporteController();
    List<MovilReporte> listConteoUno = await movilReporteProvider.getConteoUnoDetails(folio);
    return listConteoUno;
  }
  Future<List<InventariosProceso>> getDatos()async {
    try {
      return filteredInventariosProceso;
    } catch (e) {
      print('Error al obtener permisos: $e');
      return [];
    }
  }
  void _searchProductos(String busqueda) {
    final searchTerm = busqueda;
    final filteredReporte = listInventariosProceso
        .where((movilReporte) =>
    (movilReporte.material.toUpperCase().contains(searchTerm) ||
        movilReporte.usuario.toUpperCase().contains(searchTerm) ||
        movilReporte.almacen.toUpperCase().contains(searchTerm)
    ))
        .toList();
    setState(() {
      filteredInventariosProceso = filteredReporte;
    });
  }
  void irAtras(){
    Navigator.pop(context);
  }
  Future<void> _getDatos()async {
    try{
      final inventarioProcesoProvider = InventariosProcesoProvider();

      _dateInitial.text = "${today.year}-${(today.month-1).toString().padLeft(2,"0")}-${today.day.toString().padLeft(2,"0")} / ${today.year}-${today.month.toString().padLeft(2,"0")}-${today.day.toString().padLeft(2,"0")}";
      DateTime oneWeekBefore=today.subtract(const Duration(days: 5));
      listInventariosProceso = await inventarioProcesoProvider.getInventariosConteoUno
        ("${oneWeekBefore.day}-${oneWeekBefore.month}-${oneWeekBefore.year}", "${today.day}-${today.month}-${today.year}");
      filteredInventariosProceso = listInventariosProceso;
      if(listInventariosProceso.isEmpty){
        isEmpty = true;
      }
      setState(() {});
    }catch(e){
      CustomSnackBar.showErrorSnackBar(context, "Error al obtener productos");
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
      print('Error al obtener productos: $e');
    }
  }
  Future<void> _getDatosByDate(String date1, String date2)async {
    try{
      final inventarioProcesoProvider = InventariosProcesoProvider();
      //final movilReporteProvider= P_Movil_ReporteController();
      DateTime fechaBusqueda1 = DateTime.tryParse(date1)!;
      DateTime fechaBusqueda2 = DateTime.tryParse(date2)!;
      listInventariosProceso = await inventarioProcesoProvider.getInventariosConteoUno
        ("${fechaBusqueda1.day}-${(fechaBusqueda1.month)}-${fechaBusqueda1.year}",
          "${fechaBusqueda2.day}-${fechaBusqueda2.month}-${fechaBusqueda2.year}");
      filteredInventariosProceso = listInventariosProceso;
      setState(() {});
    }catch(e){
      CustomSnackBar.showErrorSnackBar(context, "Error al obtener productos");
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
      print('Error al obtener productos: $e');
    }
  }
  Future<void> getAlmacenes() async {
    try {
      final almacenProvider = AlmacenProvider();
      almacenesWS = await almacenProvider.getAlmacenes();
      if (almacenProvider.almacenes.isNotEmpty) {
        setState(() {});
        await getUbicaciones("EC3A0FE5-17B4-4005-9FAB-77C595AA690D");
      }else{
        CustomSnackBar.showInfoSnackBar(context, 'No cargo lista de almacenes');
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
            context, 'No contiene ubicaciones el almacen');
      }
    } catch (e) {
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
    }
  }
  int getDiferenciaFechas(String fecha){
    List<String> fechas = fecha.split("-");

    DateTime date = DateTime(int.parse("20${fechas[2]}"),int.parse(fechas[1]), int.parse(fechas[0]));
    int diferencia = today.difference(date).inDays;
    print(diferencia);
    return diferencia;
  }
}

