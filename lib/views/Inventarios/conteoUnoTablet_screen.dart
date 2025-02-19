/*
@autor: Fabrizio Moreno
@contacto: fabriziomm2001@gmail.com
@fecha creación: 06-03-2023
*/
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'package:ivra_app/models/InventarioModels/almacen.dart';
import 'package:ivra_app/models/InventarioModels/inventariosProceso.dart';
import 'package:ivra_app/utils/color_palette.dart';
import 'package:ivra_app/widgets/ElevatedButton.dart';
import 'package:ivra_app/widgets/MySwipeTileCard.dart';
import 'package:ivra_app/widgets/autocomplete_decorationCapital.dart';
import 'package:ivra_app/widgets/customAlertDialog.dart';
import 'package:ivra_app/utils/icon_library.dart';
import 'package:ivra_app/widgets/handleException.dart';
import 'package:ivra_app/widgets/loadingDialog.dart';
import 'package:ivra_app/widgets/my_textfieldicon.dart';
import 'package:ivra_app/utils/texts.dart';
import 'package:ivra_app/controllers/InventarioController/ubicacionProvider.dart';
import 'package:ivra_app/models/InventarioModels/ubicacion.dart';
import 'package:ivra_app/widgets/customSnackBar.dart';
import 'package:ivra_app/widgets/outlinedButton.dart';
import 'package:ivra_app/controllers/InventarioController/codigoProductoProvider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';
import 'package:ivra_app/models/InventarioModels/material.dart';

import '../../controllers/InventarioController/movilReporteController.dart';
import '../../models/InventarioModels/MovilReporte.dart';
import '../../models/InventarioModels/P_Movil_reporte2.dart';
import '../../widgets/QEScanScreen.dart';
import '../../widgets/appBar_decoration.dart';
import '../../widgets/autocomplete_decoration.dart';

class ConteoUnoEditarTablet extends StatefulWidget {
  List<Almacen> almacenesWS = [];
  List<Ubicacion> ubicacionesWS = [];
  List<String> sugerenciasFiltradas = [];
  InventariosProceso inventariosProceso;
  List<MovilReporte> listConteoUno;
  ConteoUnoEditarTablet({super.key, required this.almacenesWS, required this.ubicacionesWS, required this.sugerenciasFiltradas, required this.inventariosProceso,
    required this.listConteoUno});

  @override
  _ConteoUnoEditarTablet createState() => _ConteoUnoEditarTablet();
}

class _ConteoUnoEditarTablet extends State<ConteoUnoEditarTablet> {

  final connectionExceptionHandler = ConnectionExceptionHandler();

  String material = "", disponible = "", longitud = "", productoID = "", cantidadAlerta = '0', nombreCompleto ="";
  String totalEdit ="",horaInicial="", horaFinal = "", locationID = "", folio = "", almacenID = '', locationSelected = "";
  String? selectedAlmacen = "NULL", selectedUbicacion = "", selectedValueLugar;
  double cantidad = 0;
  int registro = 0;
  double width = 0, height = 0;

  List<Almacen> almacenesWS = [];
  List<String> sugerenciasFiltradas = [];
  List<Ubicacion> ubicacionesWS = [];
  List<MaterialInventario> materialInfo = [];
  List<MovilReporte> listMovilReporte = [];
  List<String> listFolios = [];

  bool showLenght = false;
  TextEditingController inputCodePrimary = TextEditingController();
  TextEditingController inputCodeManualyPrimary = TextEditingController();
  TextEditingController inputQuantityManualyPrimary = TextEditingController();
  TextEditingController inputQuantityEditPrimary = TextEditingController();
  TextEditingController inputLongEditPrimary = TextEditingController();
  TextEditingController inputLocationEditPrimary = TextEditingController();
  TextEditingController inputIncidencePrimary = TextEditingController();
  TextEditingController otherIncidenceController = TextEditingController();
  TextEditingController inputLenghtManualyPrimary = TextEditingController();

  Ubicacion? ubicacionEncontrada;
  late InventariosProceso _inventariosProceso;
  late dynamic Function(String?) handleLocationChange;
  bool locationEditedFound=true;

  Key myAutocompleteCapitalKey = UniqueKey();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  bool codeMaterialEnabled = true;
  bool almacenEnabled = true;
  bool ubicacionEnabled = false;
  bool foundMaterial = false;
  bool existeRegistro = false;
  bool ubicacionesEnabled = false;
  bool scannerEnabled = true;

  DateTime now = DateTime.now();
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
    _inventariosProceso = widget.inventariosProceso;
    material = _inventariosProceso.material;
    disponible =  _inventariosProceso.stockTotal.toString();
    folio = _inventariosProceso.folio;
    codeMaterialEnabled = false;
    almacenEnabled = false;
    foundMaterial = true;
    productoID = _inventariosProceso.productoID;
    ubicacionesEnabled = true;
    horaInicial = '${_addLeadingZero(now.hour)}:${_addLeadingZero(now.minute)}:${_addLeadingZero(now.second)}.${_padMicroseconds(now.microsecond)}';
    listMovilReporte = widget.listConteoUno;
    listFolios = widget.listConteoUno.map((reporte) => reporte.folio).toList();
    calculateAmount();
    calculateRecords();
    getAlmacenes();
    setUbicaciones();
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

  @override
  Widget build(BuildContext context) {
    width = MediaQuery.of(context).size.width;
    height = MediaQuery.of(context).size.height;
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    return WillPopScope(
      onWillPop: () async{
        return await alertConfirmExit();
      },
      child:  Scaffold(
        key: _scaffoldKey,
        appBar: myAppBar("Editar 1° Conteo", null, context),
        body: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            constraints: BoxConstraints(
              maxHeight: height,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                  Column(children: [
                    Text(Texts.store, style: textStyleEncabezado,),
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
                    Text(listMovilReporte.length.toString(), style: textStyleNormal,),
                  ],),
                  Column(children: [
                    Text(Texts.available, style: textStyleEncabezado,),
                    Text(disponible, style: textStyleNormal,),
                  ],),
                ],),
                const SizedBox(height: 10,),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.start,children: [
                  tableCode(width/4*3),
                  SizedBox(width: width/4-50,child: botonesDeAccion(),)
                ],)
              ],
            ),
          ),
        ),
      ),
    );
  }
  Widget botonesDeAccion(){
    return Column(
      children: [
        const SizedBox(width: 15),
        Container(
          padding: const EdgeInsets.fromLTRB(0, 5, 0, 0),
          child: addCodeManually(),
        ),
        const SizedBox(width: 10),
        buttonSaveRecord(),
        const SizedBox(width: 10),
      ],
    );
  }
  SizedBox selectUbicacionEdit(TextEditingController controller) {
    return SizedBox(
      width: 150,
      child: IgnorePointer(
        ignoring: !ubicacionEnabled,
        child: Opacity(
          opacity: ubicacionEnabled ? 1.0 : 0.6,
          child: MyAutocompleteCapital(
            key: myAutocompleteCapitalKey,
            labelText:  inputLocationEditPrimary.text,
            labelStyle: const TextStyle(color: ColorPalette.primaryColor),
            dropdownItems: sugerenciasFiltradas,
            textController: controller,
            colorLine: ColorPalette.primaryColor,
            suffixIcon: const Icon(IconLibrary.location,
                color: ColorPalette.primaryColor),
            textStyle: const TextStyle(color: ColorPalette.primaryColor),
            onValueChanged: handleAutocompleteValueChanged,
            onValueChange: handleAutocompleteValueChanged,
            toUppercase: false,
          ),
        ),
      ),
    );
  }
  Widget tableCode(double width) {
    return Column(
      children: [
        Container(width: width, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: const BoxDecoration(color: ColorPalette.primaryColor,
              borderRadius: BorderRadius.vertical(top: Radius.circular(10))),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              textTablaEncabezado(Texts.amount, width/5-20),
              textTablaEncabezado(Texts.length.toUpperCase(), width/5-20),
              textTablaEncabezado(Texts.totalContent, width/5-20),
              textTablaEncabezado(Texts.location.toUpperCase(), width/5-20),
              textTablaEncabezado(Texts.status, width/5-20)
            ],
          ),
        ),
        Container(
          decoration: const BoxDecoration(color: ColorPalette.backgroundSecondaryColor,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(10))),
          height: height/3*2, width: width,
          //crear lists de cards
          child: ListView.builder(
            itemCount: listMovilReporte.length,
            itemBuilder: (BuildContext context, int index) {
              return myCard(listMovilReporte[index], width);
            },
          ),
        ),
      ],
    );
  }
  Widget myCard(MovilReporte movilReporte, double width){
    return MySwipeTileCard(
      colorBasico: ColorPalette.backgroundSecondaryColor, colorFondo: ColorPalette.backgroundSecondaryColor,
      containerB: Padding(padding: const EdgeInsets.symmetric(horizontal: 10),child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          textTablaContenido(movilReporte.codigoUnico.toString(),width/5-20),
          textTablaContenido(movilReporte.cantidad.toString(),width/5-20),
          textTablaContenido((movilReporte.cantidad * movilReporte.codigoUnico!).
          toString(),width/5-20),
          textTablaContenido(movilReporte.ubicacion,width/5-20),
          SizedBox(width: width/5-20,child: IconButton(
            onPressed: () {
              alertIncidents(
                context,
                movilReporte.observaciones,
                movilReporte,
              );
            },
            icon: Icon(
              movilReporte.observaciones == ''
                  ? IconLibrary.iconCheck
                  : IconLibrary.iconWarning,
              color: movilReporte.observaciones == ''
                  ? ColorPalette.ok
                  : ColorPalette.accentColor,
            ),
          ),),
        ],
      ),),
      onTapLR: () {
        setState(() {
          inputQuantityManualyPrimary.text=movilReporte.codigoUnico.toString();
          inputLenghtManualyPrimary.text=movilReporte.cantidad.toString();
          inputLocationEditPrimary.text=movilReporte.ubicacion;
          inputIncidencePrimary.text=movilReporte.observaciones;
          selectedUbicacion = movilReporte.ubicacion;
          inputIncidencePrimary.text = movilReporte.observaciones;
          String cantidadTexto = movilReporte.cantidad.toString();
          String longitudTexto = movilReporte.codigoUnico.toString();

          double cantidadDou = double.tryParse(cantidadTexto) ?? 0.0;
          double longitudDou = double.tryParse(longitudTexto) ?? 0.0;
          double resultado = cantidadDou * longitudDou;

          totalEdit = resultado.toString();
        });

        editCodeManually(movilReporte);
      },
      onTapRL: () {
        if(listFolios.contains(movilReporte.folio)){
          CustomSnackBar.showInfoSnackBar(context, Texts.errorDeleteRegistry);
          //alertDeleteBD(movilReporte);
        }else{
          alertDelete(movilReporte);
        }
      },
      containerRL: const Row(
        children: [
          Icon(
            IconLibrary.iconDelete,
            color: ColorPalette.textColor,
          )
        ],
      ),
      containerLR: const Row(
        children: [
          Icon(
            IconLibrary.iconEdit,
            color: ColorPalette.textColor,
          )
        ],
      ),
    );
  }
  Widget textTablaEncabezado(String text, double width){
    return  SizedBox(width: width,child: Text(text, style: const TextStyle(color: ColorPalette.backgroundColor),
      textAlign: TextAlign.center,));
  }
  Widget textTablaContenido(String text, double width){
    return SizedBox(width: width,child: Text(text, textAlign: TextAlign.center,),);
  }
  ElevatedButton addCodeManually() {
    return ElevatedButton(
      onPressed: () {
        alertCodeManually();
      },
      style: ButtonStyle(
        backgroundColor: MaterialStateProperty.all(ColorPalette.primaryColor,),
      ),
      child: const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
        Icon(IconLibrary.iconAdd, color: ColorPalette.backgroundColor),
        Text(Texts.insertRecordManually),
        SizedBox()
      ],)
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
    List<MovilReporte> productosNoEnviados = [];
    if(listMovilReporte.isNotEmpty){
      LoadingDialog.showLoadingDialog(context, Texts.savingData);
      String total_registrado="";
      String fechaActual = getCurrentDate();
      int lengthList = listMovilReporte.length;
      DateTime now = DateTime.now();

      horaFinal='${_addLeadingZero(now.hour)}:${_addLeadingZero(now.minute)}:${_addLeadingZero(now.second)}.${_padMicroseconds(now.microsecond)}';
      for (int i = 0; i < lengthList; i++) {
        final movilReporte = listMovilReporte[i];
        total_registrado = (listMovilReporte[i].cantidad * listMovilReporte[i].codigoUnico!).toString();

        P_Movil_Reporte2 miReporte = P_Movil_Reporte2(
          cantidad: listMovilReporte[i].codigoUnico.toString(),// CANTIDAD POR REGISTRO ESCANEADOS
          contenido: listMovilReporte[i].cantidad.toString(),//LONGITUD
          total_registrado: total_registrado,//MULTIPLICAR REGISTROS ESCANEADOS POR LONGITUD
          ubicacion: listMovilReporte[i].ubicacion,
          estado: listMovilReporte[i].estado, // si es 0 o 1
          usuario: nombreCompleto,
          folio: folio,
          material:material,
          fecha: fechaActual,
          stocktotal: disponible,
          almacen: selectedAlmacen ?? "",
          observaciones:  listMovilReporte[i].observaciones,
          id_registro: listMovilReporte[i].idRegistro.toString(),
          horainicio: horaInicial,
          horafin: horaFinal,
          productoId: productoID,
          ubicacionId: listMovilReporte[i].ubicacionID.toString(),
          statusConteo: '1',
        );
        try{
          P_Movil_ReporteController reporteController = P_Movil_ReporteController();
          int resultado = await reporteController.postReport(miReporte);

          if (resultado == 200 || resultado ==204) {
            print(Texts.successReport);
          } else {
            productosNoEnviados.add(movilReporte);
            print('${Texts.errorReport}.$resultado');
          }
        }catch(e){
          connectionExceptionHandler.handleConnectionException(context, e);
          productosNoEnviados.add(movilReporte);
        }
      }
      setState(() {
        listMovilReporte.removeWhere((item) => !productosNoEnviados.contains(item));
      });
      //Se subio correctamente

      LoadingDialog.hideLoadingDialog(context);
      if(listMovilReporte.isEmpty){
        CustomSnackBar.showSuccessSnackBar(context, Texts.successfully);
        Navigator.of(context).popUntil((route) => route.isFirst);
        Vibration.vibrate(duration: 500);
      }
      //incompletos
      else if(listMovilReporte.length==lengthList){
        CustomSnackBar.showInfoSnackBar(context, Texts.errorSuccessfully);
      }
      //ninguno se subio
      else if(listMovilReporte.length<lengthList){
        Vibration.vibrate(duration: 500);
        Navigator.of(context).popUntil((route) => route.isFirst);
        CustomSnackBar.showWarningSnackBar(context, Texts.errorFullRecords);
      }
    }else{
      CustomSnackBar.showInfoSnackBar(context, Texts.addRecords);
    }
  }
  Future<void> addCodeManually2(BuildContext context, String code, String cantidadAlerta) async {
    int index = 0;
    bool existeRegistro = false;
    if (selectedUbicacion == "") {
      CustomSnackBar.showWarningSnackBar(context, Texts.barSelectUbicacion);
    }else if(sugerenciasFiltradas.contains(selectedUbicacion)){
      LoadingDialog.showLoadingDialog(context, Texts.loadingData);
      for(MovilReporte x in listMovilReporte){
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
      print(ubicacionID);
      if (existeRegistro) {
        listMovilReporte[index].codigoUnico = (listMovilReporte[index].codigoUnico! + double.parse(cantidadAlerta).toInt());
        setState(() {});
        LoadingDialog.hideLoadingDialog(context);
        Navigator.of(context).pop();
      } else {
        if (listMovilReporte.isEmpty) {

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
      inputLocationEditPrimary.text = "";
      inputIncidencePrimary.text = "";
      showLenght = false;
    }else{
      CustomSnackBar.showWarningSnackBar(context, Texts.barSelectUbicacion);
    }
  }
  Future<void> addProduct(String codeProduct, String lengthProduct, String cantidadAlerta, String ubicacionID) async{
    print("longitud $lengthProduct" );
    print("cantidad $cantidadAlerta" );
    double lengthProductDouble = double.parse(lengthProduct);
    int cantidadAlertaInt = int.parse(cantidadAlerta);
    final random = Random.secure();
    final bytes = List<int>.generate(16, (index) => random.nextInt(256));
    final idRegistro = bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join('');

    listMovilReporte.add(MovilReporte(
      cantidad: lengthProductDouble,
      ubicacion: selectedUbicacion.toString(),
      observaciones: inputIncidencePrimary.text,
      estado: 'OK',
      usuario: nombreCompleto,
      folio: "folio",
      material: material,
      codigoUnico: cantidadAlertaInt,
      total_Registrado: listMovilReporte.first.total_Registrado,
      fecha: listMovilReporte.first.fecha,
      stockTotal: listMovilReporte.first.stockTotal,
      almacen: listMovilReporte.first.almacen,
      idRegistro: idRegistro,
      horainicio: listMovilReporte.first.horainicio,
      horafin: listMovilReporte.first.horafin,
      productoID: productoID,
      ubicacionID: ubicacionID,
      statusConteo: 1,
    ));
    calculateAmount();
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
  Future<void> getUbicaciones(String almacenID) async {
    try {
      final ubicacionProvider = UbicacionProvider(almacenID);
      ubicacionesWS = await ubicacionProvider.getUbicaciones();
      if (ubicacionesWS.isNotEmpty) {
        setState(() {
          //ubicacionesWS = ubicacionProvider.ubicaciones;
          sugerenciasFiltradas.clear();
          sugerenciasFiltradas = ubicacionesWS.map((ubicacion) => ubicacion.nombre).toList();
          myAutocompleteCapitalKey = UniqueKey();
          ubicacionEnabled = true;
        });
      } else {
        setState(() {
          ubicacionEnabled = false;
        });
        CustomSnackBar.showInfoSnackBar(
            context, 'No contiene ubicaciones el almacen');
      }
    } catch (e) {
      connectionExceptionHandler.handleConnectionException(context, e);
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
  Future<void> setUbicaciones() async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      nombreCompleto = preferences.getString("nombreCompleto") ?? "Usuario";
      ubicacionesWS = widget.ubicacionesWS;
      if (ubicacionesWS.isNotEmpty) {
        setState(() {
          //sugerenciasFiltradas.clear();
          sugerenciasFiltradas = widget.sugerenciasFiltradas;
          myAutocompleteCapitalKey = UniqueKey();
          ubicacionEnabled = true;
        });
      } else {
        setState(() {
          ubicacionEnabled = false;
        });
        CustomSnackBar.showInfoSnackBar(
            context, Texts.notLocationsInStore);
      }
    } catch (e) {
      connectionExceptionHandler.handleConnectionException(context, e);
    }
  }
  Future<dynamic> alertDelete(MovilReporte movilReporte) {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState1) {
            return CustomAlertDialog(
              title: Texts.deleteRecord,
              content:const Text(Texts.askConfirm),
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
                  child:
                  ElevatedButtonIVRA(
                    text: Texts.accept,
                    onPressed: () {
                      setState(() {
                        listMovilReporte.remove(movilReporte);
                        calculateAmount();
                        calculateRecords();
                      });
                      Navigator.of(context).pop();
                    },
                  ),
                )

              ],
            );
          },
        );
      },
    );
  }

  Future<dynamic> alertDeleteBD(MovilReporte movilReporte) {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState1) {
            return CustomAlertDialog(
              title: Texts.deleteRecord,
              content:const Text(Texts.askConfirm),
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
                  child:
                  ElevatedButtonIVRA(
                    text: Texts.accept,
                    onPressed: () async {
                      P_Movil_ReporteController movilReporteProvider = P_Movil_ReporteController();
                      bool result = await movilReporteProvider.eliminarConteoUnoRegistro(movilReporte.idRegistro!);
                      LoadingDialog.hideLoadingDialog(context);
                      if(result) {
                        CustomSnackBar.showSuccessSnackBar(context, "Registro eliminado exitosamente");
                        listMovilReporte.remove(movilReporte);
                      }else{
                        CustomSnackBar.showInfoSnackBar(context, "No fue posible eliminar el registro");
                      }
                      setState(() {
                        calculateAmount();
                        calculateRecords();
                      });
                    },
                  ),
                )

              ],
            );
          },
        );
      },
    );
  }
  Future<dynamic> alertIncidents(BuildContext context, String detalles, MovilReporte movilReporte) {
    setState(() {
      otherIncidenceController.text = detalles;
    });
    return showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState1) {
            return CustomAlertDialog(
              title: Texts.incidents,
              content: Column(
                children: [
                  MyTextfieldIcon(
                      labelText: Texts.enterIncident,
                      labelStyle: const TextStyle(
                        color: ColorPalette.primaryColor,
                      ),
                      textStyle: const TextStyle(
                        fontSize: 18,
                        color: ColorPalette.primaryColor,
                      ),
                      textController: otherIncidenceController,
                      colorLine: ColorPalette.primaryColor,
                      enabled: true,
                      toUpperCase: false),
                ],
              ),
              actions: <Widget>[
                SizedBox(
                  width:120,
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
                  child:  ElevatedButtonIVRA(
                    text: Texts.accept,
                    onPressed: () {
                      //aqui se va a guardar la incidencia seleccionada :)
                      setState(() {
                        movilReporte.observaciones =
                            otherIncidenceController.text;
                        otherIncidenceController.text = '';
                        print('Producto escaneado: ${movilReporte.observaciones}');
                        if (movilReporte.observaciones != 'OK' &&
                            movilReporte.observaciones != '') {
                          movilReporte.estado = '0';
                        } else if (movilReporte
                            .observaciones
                            .trim()
                            .toUpperCase() ==
                            "OK" ||
                            movilReporte
                                .observaciones
                                .trim()
                                .toUpperCase() ==
                                "" ||
                            movilReporte
                                .observaciones
                                .trim()
                                .toUpperCase() ==
                                "Ok") {
                          movilReporte.estado = 'OK';
                        }
                      });
                      _scaffoldKey.currentState?.setState(() {});
                      Navigator.of(context).pop();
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
  Future<dynamic> alertConfirmExit() {
    return showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return CustomAlertDialog(
              title: Texts.exitCountOne,
              content:const Text(Texts.alertRegistryExit),
              actions: <Widget>[
                SizedBox(
                  width: 120,
                  child:
                  OutlinedButtonIVRA(
                    text: Texts.cancel,
                    onPressed: () {
                      Navigator.of(context).pop(false);
                    },
                  ),
                ),
                SizedBox(
                  width: 120,
                  child: ElevatedButtonIVRA(
                    text: Texts.accept,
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
                              SizedBox(width: width/3,child:
                              MyTextfieldIcon(
                                enabled: true,
                                labelText: Texts.code.toUpperCase(),
                                textController: inputCodeManualyPrimary,
                                keyboardType: TextInputType.number,
                                toUpperCase: false,suffixIcon: const Icon(IconLibrary.iconQrCode, color: ColorPalette.primaryColor,),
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
                            enabled: true,
                            labelText: Texts.amount,
                            textController: inputQuantityManualyPrimary,
                            keyboardType: TextInputType.number,
                            toUpperCase: true, suffixIcon: const Icon(IconLibrary.iconAddList, color: ColorPalette.primaryColor,),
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
                              textStyle: const TextStyle(fontSize: 15,
                                color: ColorPalette.primaryColor,
                              ),
                            ),
                          ],
                          MyTextfieldIcon(
                              labelText: 'INCIDENCIA',
                              labelStyle: const TextStyle(color: ColorPalette.primaryColor,),
                              textStyle: const TextStyle(fontSize: 18, color: ColorPalette.primaryColor,),
                              textController: inputIncidencePrimary, colorLine: ColorPalette.primaryColor,
                              toUpperCase: true),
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
                              showLenght = false;
                              inputIncidencePrimary.text = "";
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
                                  inputIncidencePrimary.text = "";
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

        listMovilReporte.add(MovilReporte(
          cantidad: lengthProductDouble,
          ubicacion: selectedUbicacion.toString(),
          observaciones: inputIncidencePrimary.text,
          estado: 'OK',
          usuario: nombreCompleto,
          folio: "folio",
          material: material,
          codigoUnico: cantidadAlertaInt,
          total_Registrado: listMovilReporte.first.total_Registrado,
          fecha: listMovilReporte.first.fecha,
          stockTotal: listMovilReporte.first.stockTotal,
          almacen: listMovilReporte.first.almacen,
          idRegistro: idRegistro,
          horainicio: listMovilReporte.first.horainicio,
          horafin: listMovilReporte.first.horafin,
          productoID: productoID,
          ubicacionID: ubicacionID,
          statusConteo: 1,
        ));

        calculateAmount();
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
                            }, textController: inputLocationEditPrimary, text: movilReporte.ubicacion,),
                          MyTextfieldIcon(
                            enabled: true,
                            labelText: Texts.amount,
                            textController: inputQuantityManualyPrimary,
                            keyboardType: TextInputType.number,
                            toUpperCase: true, suffixIcon: const Icon(IconLibrary.iconAddList, color: ColorPalette.primaryColor,),
                          ),
                          MyTextfieldIcon(colorLine: ColorPalette.primaryColor,
                            labelText: 'LONGITUD', textController: inputLenghtManualyPrimary,
                            keyboardType: TextInputType.number, toUpperCase: true,
                            labelStyle: const TextStyle(color: ColorPalette.primaryColor,),
                            textStyle: const TextStyle(fontSize: 15,
                              color: ColorPalette.primaryColor,
                            ),
                          ),
                          MyTextfieldIcon(
                              labelText: 'INCIDENCIA',
                              labelStyle: const TextStyle(color: ColorPalette.primaryColor,),
                              textStyle: const TextStyle(fontSize: 18, color: ColorPalette.primaryColor,),
                              textController: inputIncidencePrimary, colorLine: ColorPalette.primaryColor,
                              toUpperCase: true),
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
                              showLenght = false;
                              inputIncidencePrimary.text = "";
                              Navigator.of(context1).pop();
                            },
                          ),
                        ),
                        SizedBox(
                          width: 120,
                          child: ElevatedButtonIVRA(
                            text: Texts.accept,
                            onPressed: () async {
                              if (inputQuantityManualyPrimary.text.isEmpty ||
                                  selectedUbicacion == null) {
                                CustomSnackBar.showInfoSnackBar(context, Texts.completeError);
                              } else {
                                // Guardar incidencia
                                if(sugerenciasFiltradas.contains(selectedUbicacion)){
                                  movilReporte.codigoUnico = double.parse(inputQuantityManualyPrimary.text).toInt();
                                  movilReporte.ubicacion = selectedUbicacion!;
                                  movilReporte.cantidad = double.parse(inputLenghtManualyPrimary.text);
                                  movilReporte.observaciones = inputIncidencePrimary.text;
                                  String ubicacionID = await encontrarUbicacionID(selectedUbicacion);
                                  movilReporte.ubicacionID = ubicacionID;
                                  inputCodeManualyPrimary.text = "";
                                  inputQuantityManualyPrimary.text = "";
                                  inputLenghtManualyPrimary.text = "";
                                  inputIncidencePrimary.text = "";
                                  showLenght = false;
                                  calculateAmount();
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
  void calculateAmount() {
    setState(() {
      cantidad = listMovilReporte.fold(
        0.0, (sum, product) => sum + (product.cantidad * double.parse(product.codigoUnico.toString())),
      );
    });
  }
  void calculateRecords(){
    setState(() {
      registro = listMovilReporte.length;
    });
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
  String getCurrentDate() {
    final now = DateTime.now();
    final year = now.year.toString();
    final month = _addLeadingZero(now.month);
    final day = _addLeadingZero(now.day);

    return '$year-$month-$day';
  }
  String _addLeadingZero(int number) {
    return number.toString().padLeft(2, '0');
  }
  String _padMicroseconds(int microseconds) {
    String microsString = microseconds.toString();
    return microsString.padRight(7, '0');
  }
}
