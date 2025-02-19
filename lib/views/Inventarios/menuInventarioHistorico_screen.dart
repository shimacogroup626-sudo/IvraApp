import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ivra_app/models/InventarioModels/inventarioHistorico.dart';
import 'package:ivra_app/views/Inventarios/tabletInventarioHistorico.dart';
import 'package:shimmer/shimmer.dart';

import '../../controllers/InventarioController/inventariosProcesoController.dart';
import '../../controllers/InventarioController/movilReporteController.dart';
import '../../models/InventarioModels/MovilReporte.dart';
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

class MenuInventarioHistoricoScreen extends StatefulWidget {
  const MenuInventarioHistoricoScreen({Key? key}) : super(key: key);

  @override
  _MenuInventarioHistoricoScreen createState() => _MenuInventarioHistoricoScreen();
}

class _MenuInventarioHistoricoScreen extends State<MenuInventarioHistoricoScreen> {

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
  List<InventarioHistorico> listInventariosHistorico = [];
  List<InventarioHistorico> filteredInventariosHistorico = [];
  List<MovilReporte> listMovilReporteConteoUno = [];
  List<MovilReporte> listMovilReporteConteoDos = [];
  List<MovilReporte> listMovilReporteConteoTres = [];
  @override
  void initState() {
    super.initState();
    _getDatos();
    const timeLimit = Duration(seconds: 10);
    Timer(timeLimit, () {
      if(listInventariosHistorico.isEmpty){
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
        appBar: myAppBar(Texts.inventoryHistory, null, context),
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
                                await _getDatosByDate(_dateInitial.text, _dateFinal.text);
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
                          textController: _buscador, labelText: Texts.seeker,
                          suffixIcon: const Icon(IconLibrary.iconFilter, color: ColorPalette.primaryColor),
                          toUpperCase: true,
                          onChanged: (String? value){
                            _searchInventario(value ?? "");
                          },
                        ),),
                      ],
                    ),
                    FutureBuilder<List<InventarioHistorico>>(
                      future: getDatos(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return Center(child: _buildLoadingIndicator(10));
                        } else {
                          final listProducto = snapshot.data ?? [];
                          if (listProducto.isNotEmpty) {
                            return listConteos(filteredInventariosHistorico);
                          } else {
                            if(!isEmpty){
                              if(_isLoading){
                                return Center(child: _buildLoadingIndicator(10));
                              }else{
                                return Center(child: NoDataWidget());
                              }
                            }else{
                              return Center(child: NoDataWidget(text: Texts.noDifferenceDates,));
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
  Widget listConteos(List<InventarioHistorico> listMovilReporte){
    return  Column(children: [
      for(int i = 0; i < listMovilReporte.length; i++)...[
        myCard(listMovilReporte[i], i)
      ]
    ],);
  }
  Widget myCard(InventarioHistorico movilReporte, int i){
    return GestureDetector(onTap: (){
      showDialog(context: context, barrierDismissible: false,
          builder:(BuildContext context){
            return StatefulBuilder(
                builder: (BuildContext context, StateSetter setState1)
                {
                  return alertDialogHistorico(setState1, i);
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
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Column(children: [
                  filaTexto(Texts.firstCount, width/2-25),
                  SizedBox(width: width/2-25,
                    child: Padding(padding: const EdgeInsets.symmetric(horizontal: 20),child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                      filaEncabezado("${Texts.startDate}: ", movilReporte.fechaInicio),
                      filaEncabezado("${Texts.finishDate}: ", movilReporte.fechaFin),
                    ],),))
                ],),
                Column(children: [
                  filaTexto("2° Conteo", width/2-25),
                  SizedBox(width: width/2-25,
                  child: Padding(padding: const EdgeInsets.symmetric(horizontal: 20),child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                    filaEncabezado("${Texts.startDate}: ", movilReporte.fechaInicio2),
                    filaEncabezado("${Texts.finishDate}: ", movilReporte.fechaFin2),
                  ],),))
                ],)
              ],),
              const SizedBox(height: 10,),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                SizedBox(width: width/3-20,child: const Text("${Texts.materials} : "),),
                SizedBox(width: width/3-20,child: const Text("${Texts.totalRegistry} : "),),
                SizedBox(width: width/3-20,child: const Text("${Texts.storeL} : "),),
              ],),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                filaTexto(movilReporte.material, width/3-20),
                filaTexto(movilReporte.totalRegistrado.toString(), width/3-20),
                filaTexto(movilReporte.almacen, width/3-20),
              ],),
            ],
          ),),),),);
  }
  Widget filaTexto(String text, double width){
    return Row(children: [
      SizedBox(width: width,child: Text(text,
        style: const TextStyle(color: ColorPalette.primaryColor, fontWeight: FontWeight.bold),
        textAlign: TextAlign.left,
      ),)
    ],);
  }
  Widget filaEncabezado(String title, String text){
    return Row(children: [
      Text(title),
      Text(text,
        style: const TextStyle(color: ColorPalette.primaryColor, fontWeight: FontWeight.bold),
        textAlign: TextAlign.center,
      ),
    ],);
  }
  Widget alertDialogHistorico(StateSetter setState1, int index){
    return CustomAlertDialog(
      title: Texts.inventoryHistory,
      content: const Padding(
        padding: EdgeInsets.all(1),
        child: Form(
          child: Column(
              children: [
                Text(Texts.seeHistory)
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
              Navigator.pop(context);
              LoadingDialog.showLoadingDialog(context, Texts.loadingData);

              listMovilReporteConteoUno = await getConteoUnoDetails(filteredInventariosHistorico[index].folio);
              listMovilReporteConteoDos = await getConteoDosDetails(filteredInventariosHistorico[index].folio);
              listMovilReporteConteoTres = await getConteoTres(filteredInventariosHistorico[index].folio);
              LoadingDialog.hideLoadingDialog(context);
              if(listMovilReporteConteoUno.isNotEmpty){
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) =>  TabletInventarioHistorico(
                        listConteoTres: listMovilReporteConteoTres, listConteoUno: listMovilReporteConteoUno,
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
  Future<List<InventarioHistorico>> getDatos()async {
    try {
      return filteredInventariosHistorico;
    } catch (e) {
      print('Error al obtener datos: $e');
      return [];
    }
  }
  void _searchInventario(String busqueda) {
    final searchTerm = busqueda;
    final filteredReporte = listInventariosHistorico
        .where((movilReporte) =>
    (movilReporte.material.toUpperCase().contains(searchTerm) ||
        movilReporte.almacen.toUpperCase().contains(searchTerm)
    ))
        .toList();
    setState(() {
      filteredInventariosHistorico = filteredReporte;
    });
  }
  Future<void> _getDatosByDate(String date1, String date2)async {
    try{
      final inventarioProcesoProvider = InventariosProcesoProvider();
      DateTime fechaBusqueda1 = DateTime.tryParse(date1)!;
      DateTime fechaBusqueda2 = DateTime.tryParse(date2)!;
      listInventariosHistorico = await inventarioProcesoProvider.getInventarioHistorico
        ("${fechaBusqueda1.day}-${(fechaBusqueda1.month)}-${fechaBusqueda1.year}",
          "${fechaBusqueda2.day}-${fechaBusqueda2.month}-${fechaBusqueda2.year}");
      filteredInventariosHistorico = listInventariosHistorico;
      setState(() {});
    }catch(e){
      CustomSnackBar.showErrorSnackBar(context, Texts.errorGettingData);
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
    }
  }
  Future<void> _getDatos()async {
    try{
      final inventarioProcesoProvider = InventariosProcesoProvider();

      DateTime oneWeekBefore=today.subtract(const Duration(days: 5));
      _dateInitial.text = "${oneWeekBefore.year}-${(oneWeekBefore.month).toString().padLeft(2,"0")}-${oneWeekBefore.day.toString().padLeft(2,"0")} / ${today.year}-${today.month.toString().padLeft(2,"0")}-${today.day.toString().padLeft(2,"0")}";
      listInventariosHistorico = await inventarioProcesoProvider.getInventarioHistorico
        ("${oneWeekBefore.day}-${oneWeekBefore.month}-${oneWeekBefore.year}", "${today.day}-${today.month}-${today.year}");
      filteredInventariosHistorico = listInventariosHistorico;
      if(listInventariosHistorico.isEmpty){
        isEmpty = true;
      }
      setState(() {});
    }catch(e){
      CustomSnackBar.showErrorSnackBar(context, Texts.errorGettingData);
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
    List<MovilReporte> listConteoDos = await movilReporteProvider.getConteoDosDetails(folio);
    return listConteoDos;
  }
  Future<List<MovilReporte>> getConteoTres (String folio) async {
    final movilReporteProvider= P_Movil_ReporteController();
    List<MovilReporte> listConteoUno = await movilReporteProvider.getConteoTres(folio);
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