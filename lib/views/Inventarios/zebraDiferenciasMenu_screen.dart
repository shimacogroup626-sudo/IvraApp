import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ivra_app/views/Inventarios/zebraDiferenciasResolucion_screen.dart';
import 'package:shimmer/shimmer.dart';

import '../../controllers/InventarioController/almacenProvider.dart';
import '../../controllers/InventarioController/inventariosProcesoController.dart';
import '../../controllers/InventarioController/movilReporteController.dart';
import '../../controllers/InventarioController/ubicacionProvider.dart';
import '../../models/InventarioModels/MovilReporte.dart';
import '../../models/InventarioModels/almacen.dart';
import '../../models/InventarioModels/inventariosProceso.dart';
import '../../models/InventarioModels/ubicacion.dart';
import '../../utils/color_palette.dart';
import '../../utils/icon_library.dart';
import '../../utils/texts.dart';
import '../../widgets/ElevatedButton.dart';
import '../../widgets/MyDateUtils.dart';
import '../../widgets/appBar_decoration.dart';
import '../../widgets/customAlertDialog.dart';
import '../../widgets/customNoData.dart';
import '../../widgets/customSnackBar.dart';
import '../../widgets/handleException.dart';
import '../../widgets/loadingDialog.dart';
import '../../widgets/my_textfieldicon.dart';
import '../../widgets/outlinedButton.dart';

class ZebraDiferenciasMenuScreen extends StatefulWidget {
  const ZebraDiferenciasMenuScreen({Key? key}) : super(key: key);

  @override
  _ZebraDiferenciasMenuScreenState createState() => _ZebraDiferenciasMenuScreenState();
}

class _ZebraDiferenciasMenuScreenState extends State<ZebraDiferenciasMenuScreen> {

  TextEditingController _dateInitial = TextEditingController();
  TextEditingController _dateFinal = TextEditingController();
  TextEditingController _buscador = TextEditingController();
  DateTime selected = DateTime.now();
  DateTime initial = DateTime(2000);
  DateTime last = DateTime(2025);
  DateTime today = DateTime.now();
  double width = 0;
  bool _isLoading = true;
  bool isEmpty = false;
  List<String> sugerenciasFiltradas = [];
  List<Almacen> almacenesWS = [];
  List<Ubicacion> ubicacionesWS = [];
  List<InventariosProceso> listInventariosProceso = [];
  List<InventariosProceso> filteredInventariosProceso = [];
  List<MovilReporte> listMovilReporteConteoUno = [];
  List<MovilReporte> listMovilReporteConteoDos = [];
  @override
  void initState() {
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
  Widget build(BuildContext context) {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    width = MediaQuery.of(context).size.width;
    return Scaffold(
        appBar: myAppBar(Texts.differences, null, context),
        body: RefreshIndicator(onRefresh: (() async {
          await _getDatos();
          //_searchUsers();
        }), color: ColorPalette.primaryColor, child: SingleChildScrollView(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [

                      SizedBox(width: width/2-50,child:
                      MyTextfieldIcon(labelText: Texts.datesRange, textController: _dateInitial,
                        suffixIcon: const Icon(IconLibrary.iconCalendar, color: ColorPalette.primaryColor,),
                         enabled: false, onTap: () async {
                          _dateInitial.text = "";_dateFinal.text = "";
                          await MyDateUtils.displayDatePicker(context, _dateInitial, selected, initial, last);
                          if(_dateInitial.text != ""){
                            await MyDateUtils.displayDatePicker(context, _dateFinal, selected, initial, last);
                            if(_dateFinal.text != ""){
                              LoadingDialog.showLoadingDialog(context, Texts.loadingData);
                              _getDatosByDate(_dateInitial.text, _dateFinal.text);
                              _dateInitial.text = "${_dateInitial.text} / ${_dateFinal.text}";
                              LoadingDialog.hideLoadingDialog(context);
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
                        suffixIcon: const Icon(IconLibrary.iconFilter, color: ColorPalette.primaryColor),
                        toUpperCase: true,
                        onChanged: (String? value){
                        _searchProductos(value ?? "");
                      },
                      ),),
                    ],
                  ),
                  FutureBuilder<List<InventariosProceso>>(
                    future: getDatos(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Center(child: _buildLoadingIndicator(10));
                      } else {
                        final listProducto = snapshot.data ?? [];
                        if (listProducto.isNotEmpty) {
                          return listConteos(filteredInventariosProceso);
                        } else {
                          if(!isEmpty){
                            if(_isLoading){
                              return Center(child: _buildLoadingIndicator(10));
                            }else{
                              return Center(child: NoDataWidget());
                            }
                          }else{
                            return Center(child: NoDataWidget(text: Texts.notDifferencesDates,));
                          }
                        }
                      }
                    },
                  )
                ],)
              ),

            ],
          ),
        ),)
    );
  }
  Widget _buildLoadingIndicator(int n) {
    List<Widget> buttonList = List.generate(n, (index) {
      return Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15),),
          color: Colors.white,
          borderOnForeground: true,
          elevation: 10,
          child: Padding(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2.5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Shimmer.fromColors(
                    baseColor: Colors.grey.shade300,
                    highlightColor: Colors.grey.shade100,
                    enabled: true,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start,children: [
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                        Container(
                          height: 18, margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
                          width: 150, decoration:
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
                        ),
                        ),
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
                          width: width/3-50, decoration:
                        BoxDecoration(
                          color: Colors.grey,
                          borderRadius: BorderRadius.circular(10),
                        ),),
                        Container(
                          height: 18, margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
                          width: width/3-50, decoration:
                        BoxDecoration(
                          color: Colors.grey,
                          borderRadius: BorderRadius.circular(10),
                        ),),
                        Container(
                          height: 18, margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
                          width: width/3-50, decoration:
                        BoxDecoration(
                          color: Colors.grey,
                          borderRadius: BorderRadius.circular(10),
                        ),),
                      ],),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                        Container(
                          height: 18, margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
                          width: width/3-50, decoration:
                        BoxDecoration(
                          color: Colors.grey,
                          borderRadius: BorderRadius.circular(10),
                        ),),
                        Container(
                          height: 18, margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
                          width: width/3-50, decoration:
                        BoxDecoration(
                          color: Colors.grey,
                          borderRadius: BorderRadius.circular(10),
                        ),),
                        Container(
                          height: 18, margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
                          width: width/3-50, decoration:
                        BoxDecoration(
                          color: Colors.grey,
                          borderRadius: BorderRadius.circular(10),
                        ),),
                      ],),
                    ],
                    ),
                  ),
                ],
              )
          )
      );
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
  Widget listConteos(List<InventariosProceso> listMovilReporte){
    return  Column(children: [
      for(int i = 0; i < listMovilReporte.length; i++)...[
        myCard(listMovilReporte[i], i)
      ]
    ],);
  }
  Widget myCard(InventariosProceso movilReporte, int i){
    return GestureDetector(onTap: (){
      showDialog(context: context, barrierDismissible: false,
          builder:(BuildContext context){
            return StatefulBuilder(
                builder: (BuildContext context, StateSetter setState1)
                {
                  return alertDialogDiferencias(setState1, i);
                }
            );
          });
    },child: Card(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15),),
      color: Colors.white,
      borderOnForeground: true,
      elevation: 5,
      child: SizedBox(width: width,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9,vertical: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //inicio de datos de la tabla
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
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                SizedBox(width: width/3-20,child: const Text("${Texts.materials} : "),),
                SizedBox(width: width/3-20,child: const Text("${Texts.user} : "),),
                SizedBox(width: width/3-20,child: const Text("${Texts.storeL} : "),),
              ],),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                Row(children: [
                  SizedBox(width: width/3-20,child: Text(movilReporte.material,
                    style: const TextStyle(color: ColorPalette.primaryColor, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.left,
                  ),)
                ],),
                Row(children: [
                  SizedBox(width: width/3-20,child: Text(movilReporte.usuario,
                    style: const TextStyle(color: ColorPalette.primaryColor, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.left,
                  ),)
                ],),
                Row(children: [
                  SizedBox(width: width/3-20,child: Text(movilReporte.almacen.toString(),
                    style: const TextStyle(color: ColorPalette.primaryColor, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.left,
                  ),)
                ],),
              ],),
            ],
          ),),),),);
  }
  Widget alertDialogDiferencias(StateSetter setState1, int index){
    return CustomAlertDialog(
      title: Texts.differences,
      content: const Padding(
        padding: EdgeInsets.all(1),
        child: Form(
          child: Column(
              children: [
                Text(Texts.wannaDoDifferences)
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
              if(almacenesWS.isEmpty){
                await getAlmacenes();
              }
              listMovilReporteConteoUno = await getConteoUnoDetails(filteredInventariosProceso[index].folio);
              listMovilReporteConteoDos = await getConteoDosDetails(filteredInventariosProceso[index].folio);

              LoadingDialog.hideLoadingDialog(context);
              if(listMovilReporteConteoUno.isNotEmpty && listMovilReporteConteoDos.isNotEmpty){
                print(almacenesWS.length);
                Almacen almacen = almacenesWS.firstWhere((element) => element.nombre == listMovilReporteConteoUno.first.almacen);
                await getUbicaciones(almacen.almacenID);
                await Navigator.pushReplacement(context,
                  MaterialPageRoute(
                      builder: (context) =>  ZebraDiferenciasResolucion(almacen: almacen,
                        sugerenciasFiltradas: sugerenciasFiltradas, ubicacionesWS: ubicacionesWS,
                        inventariosProceso: filteredInventariosProceso[index], listConteoUno: listMovilReporteConteoUno,
                        listConteoDos: listMovilReporteConteoDos,)),
                );
              }else{
                CustomSnackBar.showErrorSnackBar(context, Texts.errorGettingData);
              }
            }
        )
      ],
    );
  }
  Future<List<InventariosProceso>> getDatos()async {
    try {
      return filteredInventariosProceso;
    } catch (e) {
      print('Error al obtener datos: $e');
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
  Future<void> _getDatosByDate(String date1, String date2)async {
    try{
      final inventarioProcesoProvider = InventariosProcesoProvider();
      DateTime fechaBusqueda1 = DateTime.tryParse(date1)!;
      DateTime fechaBusqueda2 = DateTime.tryParse(date2)!;
      listInventariosProceso = await inventarioProcesoProvider.getInventariosConteoDosDif
        ("${fechaBusqueda1.day}-${(fechaBusqueda1.month)}-${fechaBusqueda1.year}",
          "${fechaBusqueda2.day}-${fechaBusqueda2.month}-${fechaBusqueda2.year}");
      filteredInventariosProceso = listInventariosProceso;
      setState(() {});
    }catch(e){
      CustomSnackBar.showErrorSnackBar(context, Texts.errorGettingData);
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
      //print('Error al obtener datos: $e');
    }
  }
  Future<void> _getDatos()async {
    try{
      final inventarioProcesoProvider = InventariosProcesoProvider();
      DateTime oneWeekBefore=today.subtract(const Duration(days: 5));
      _dateInitial.text = "${oneWeekBefore.year}-${(oneWeekBefore.month).toString().padLeft(2,"0")}-${oneWeekBefore.day.toString().padLeft(2,"0")} / ${today.year}-${today.month.toString().padLeft(2,"0")}-${today.day.toString().padLeft(2,"0")}";
      listInventariosProceso = await inventarioProcesoProvider.getInventariosConteoDosDif
        ("${oneWeekBefore.day}-${oneWeekBefore.month}-${oneWeekBefore.year}", "${today.day}-${today.month}-${today.year}");
      filteredInventariosProceso = listInventariosProceso;
      if(listInventariosProceso.isEmpty){
        isEmpty = true;
      }
      setState(() {});
    }catch(e){
      CustomSnackBar.showErrorSnackBar(context, Texts.errorGettingData);
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
      //print('Error al obtener datos: $e');
    }
  }
  Future<void> getAlmacenes() async {
    try {
      final almacenProvider = AlmacenProvider();
      almacenesWS = await almacenProvider.getAlmacenes();
      if (almacenProvider.almacenes.isNotEmpty) {
        setState(() {});
      }else{
        CustomSnackBar.showInfoSnackBar(context, Texts.errorGettingData);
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
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
    }
  }
  Future<List<MovilReporte>> getConteoUnoDetails (String folio) async {
    final movilReporteProvider= P_Movil_ReporteController();
    List<MovilReporte> listConteoUno = await movilReporteProvider.getConteoUnoDetails(folio);
    return listConteoUno;
  }
  Future<List<MovilReporte>> getConteoDosDetails (String folio) async {
    final movilReporteProvider= P_Movil_ReporteController();
    List<MovilReporte> listConteoUno = await movilReporteProvider.getConteoDosDetails(folio);
    return listConteoUno;
  }
  int getDiferenciaFechas(String fecha){
    List<String> fechas = fecha.split("-");

    DateTime date = DateTime(int.parse("20${fechas[2]}"),int.parse(fechas[1]), int.parse(fechas[0]));
    int diferencia = today.difference(date).inDays;
    print(diferencia);
    return diferencia;
  }
}