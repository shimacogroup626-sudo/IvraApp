/*
@autor: Fabrizio Moreno
@contacto: fabriziomm2001@gmail.com
@fecha creación: 06-03-2023
*/
import 'dart:math';

import 'package:flutter/material.dart';
import 'dart:async';
import 'package:ivra_app/models/InventarioModels/almacen.dart';
import 'package:ivra_app/models/InventarioModels/inventariosProceso.dart';
import 'package:ivra_app/utils/color_palette.dart';
import 'package:ivra_app/widgets/ElevatedButton.dart';
import 'package:ivra_app/widgets/MyShowDialog.dart';
import 'package:ivra_app/widgets/MySwipeTileCard.dart';
import 'package:ivra_app/widgets/autocomplete_decorationCapital.dart';
import 'package:ivra_app/widgets/customAlertDialog.dart';
import 'package:ivra_app/widgets/dropdown_decoration.dart';
import 'package:ivra_app/utils/icon_library.dart';
import 'package:ivra_app/widgets/handleException.dart';
import 'package:ivra_app/widgets/loadingDialog.dart';
import 'package:ivra_app/widgets/my_textfieldicon.dart';
import 'package:ivra_app/utils/texts.dart';
import 'package:ivra_app/controllers/InventarioController/ubicacionProvider.dart';
import 'package:ivra_app/models/InventarioModels/ubicacion.dart';
import 'package:ivra_app/widgets/customSnackBar.dart';
import 'package:ivra_app/controllers/InventarioController/materialProvider.dart';
import 'package:ivra_app/widgets/outlinedButton.dart';
import 'package:ivra_app/controllers/InventarioController/codigoProductoProvider.dart';
import 'package:ivra_app/models/InventarioModels/listProductoCodigo.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';
import 'package:ivra_app/models/InventarioModels/material.dart';

import '../../controllers/InventarioController/cambiarHistoricosController.dart';
import '../../controllers/InventarioController/movilReporteController.dart';
import '../../controllers/InventarioController/ubicacionProductoController.dart';
import '../../models/InventarioModels/MovilReporte.dart';
import '../../models/InventarioModels/P_Movil_reporte2.dart';
import '../../models/InventarioModels/cambiarHistoricosConteo3.dart';
import '../../models/InventarioModels/ubicacionProducto.dart';
import '../../widgets/QEScanScreen.dart';
import '../../widgets/appBar_decoration.dart';
import '../../widgets/autocomplete_decoration.dart';

class TabletConteoDosScreen extends StatefulWidget {
  List<Almacen> almacenesWS = [];
  List<Ubicacion> ubicacionesWS = [];
  List<String> sugerenciasFiltradas = [];
  InventariosProceso inventariosProceso;
  List<MovilReporte> listConteoUno;
  TabletConteoDosScreen({super.key, required this.almacenesWS, required this.ubicacionesWS, required this.sugerenciasFiltradas, required this.inventariosProceso,
    required this.listConteoUno});

  @override
  _TabletConteoDosScreen createState() => _TabletConteoDosScreen();
}

class _TabletConteoDosScreen extends State<TabletConteoDosScreen> {

  final connectionExceptionHandler = ConnectionExceptionHandler();
  bool scannerEnabled = true;
  String? selectedValueLugar;
  String material = "", disponible = "", longitud = "", productoID = "";
  String totalEdit ="", horaInicial="", horaFinal = "", locationID = "", folio = "", almacenID = '', locationSelected = "",ubicacionSelected = "";
  String? selectedAlmacen = "NULL", selectedUbicacion = "";
  double cantidad = 0;

  List<Almacen> almacenesWS = [];
  List<String> sugerenciasFiltradas = [];
  List<Ubicacion> ubicacionesWS = [];
  List<MaterialInventario> materialInfo = [];
  List<ProductoEscaneado> productosEscaneados = [];
  List<MovilReporte> listMovilReporte = [];
  List<UbicacionProducto> _listUbicacionProducto = [];
  List<bool> listDepuracionBool = [];

  bool showLenght = false;
  TextEditingController inputCodePrimary = TextEditingController();
  TextEditingController inputQuantityEditPrimary = TextEditingController();
  TextEditingController inputLongEditPrimary = TextEditingController();
  TextEditingController inputLocationEditPrimary = TextEditingController();
  TextEditingController inputIncidencePrimary = TextEditingController();
  TextEditingController inputController = TextEditingController();
  TextEditingController inputCodeManualyPrimary = TextEditingController();
  TextEditingController inputQuantityManualyPrimary = TextEditingController();
  TextEditingController inputLenghtManualyPrimary = TextEditingController();

  Ubicacion? ubicacionEncontrada;
  int initialSizeList=0;
  late dynamic Function(String?) handleLocationChange;
  bool locationEditedFound=true;
  late bool ubicacionesDepuradas;
  Key myAutocompleteCapitalKey = UniqueKey();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  bool codeMaterialEnabled = true;
  bool almacenEnabled = true;
  bool ubicacionEnabled = false;
  bool buscarButtonEnabled = false;
  bool foundMaterial = false;
  bool existeRegistro = false;
  bool ubicacionesEnabled = false;

  late InventariosProceso _inventariosProceso;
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
  );

  double width = 0, height = 0;
  @override
  void initState() {
    super.initState();
    _inventariosProceso = widget.inventariosProceso;
    material = _inventariosProceso.material;
    disponible =  _inventariosProceso.stockTotal.toString();
    folio = _inventariosProceso.folio;
    buscarButtonEnabled = false;
    codeMaterialEnabled = false;
    almacenEnabled = false;
    foundMaterial = true;
    //longitud = materialInfo.first.longitud.toString();
    productoID = _inventariosProceso.productoID;
    ubicacionesEnabled = true;
    horaInicial = '${_addLeadingZero(now.hour)}:${_addLeadingZero(now.minute)}:${_addLeadingZero(now.second)}.${_padMicroseconds(now.microsecond)}';

    getAlmacenes();
    setUbicaciones();
  }
  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    width = MediaQuery.of(context).size.width;
    height = MediaQuery.of(context).size.height;
    listMovilReporte = widget.listConteoUno;
    return WillPopScope(
      onWillPop: () async{
        return await alertConfirmExit();
      },
      child:  Scaffold(
        key: _scaffoldKey,
        appBar: myAppBar("2° ${Texts.scanMaterial}", null, context),
        body: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                  widgetEncabezados(Texts.store.toUpperCase(), selectedAlmacen!),
                  widgetEncabezados(Texts.material, material),
                  widgetEncabezados(Texts.amount, cantidad.toStringAsFixed(2)),
                  widgetEncabezados(Texts.records.toUpperCase(), productosEscaneados.length.toString()),
                  widgetEncabezados(Texts.available, disponible),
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
  Widget widgetEncabezados(String titulo, String texto){
    return Column(children: [
      Text(titulo, style: textStyleEncabezado,),
      Text(texto, style: textStyleNormal,),
    ],);
  }
  SizedBox codeMaterial() {
    return SizedBox(
      width: 170,
      child: IgnorePointer(
        ignoring: !codeMaterialEnabled,
        child: Opacity(
            opacity: codeMaterialEnabled ? 1.0 : 0.6,
            child: MyTextfieldIcon(
              labelText: Texts.codeMaterial,
              labelStyle: const TextStyle(
                color: ColorPalette.primaryColor,
              ),
              textStyle: const TextStyle(
                fontSize: 15,
                color: ColorPalette.primaryColor,
              ),
              textController: inputCodePrimary,
              colorLine: ColorPalette.primaryColor,
              keyboardType: TextInputType.number,
              enabled: codeMaterialEnabled,
              toUpperCase: false,
            )),
      ),
    );
  }
  SizedBox selectStore() {
    return SizedBox(
      width: 170.0,
      child: DropdownButtonHideUnderline(
        child: ButtonTheme(
            alignedDropdown: true,
            child: MyDropdown(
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
                  setState(() {
                    selectedAlmacen = selectedNombre;
                  });
                  getUbicaciones(almacenID);
                } else {
                  CustomSnackBar.showWarningSnackBar(
                      context, Texts.selectStore);
                }
              }
                  : null,
              enabled: almacenEnabled,
            )),
      ),
    );
  }

  SizedBox selectUbicacion(TextEditingController controller) {
    return SizedBox(
      width: MediaQuery.of(context).size.width-50,
      child: IgnorePointer(
        ignoring: !ubicacionEnabled,
        child: Opacity(
          opacity: ubicacionEnabled ? 1.0 : 0.6,
          child: MyAutocompleteCapital(
            key: myAutocompleteCapitalKey,
            labelText: Texts.location.toUpperCase(),
            labelStyle: const TextStyle(color: ColorPalette.primaryColor),
            dropdownItems: sugerenciasFiltradas,
            textController: controller,
            colorLine: ColorPalette.primaryColor,
            suffixIcon: const Icon(IconLibrary.location,
                color: ColorPalette.primaryColor),
            textStyle: const TextStyle(color: ColorPalette.primaryColor),
            onValueChanged: handleAutocompleteValueChanged,
            onValueChange: handleLocationChange = (String? newLocationId) {
              if (ubicacionesWS.any((ubicacion) => ubicacion.nombre == newLocationId)) {
                ubicacionEncontrada = ubicacionesWS.firstWhere((ubicacion) => ubicacion.nombre == newLocationId);
                locationID = ubicacionEncontrada!.ubicacionID;
                ubicacionSelected = newLocationId ?? "";
                print(ubicacionEncontrada);
                print('La ubicación existe en la lista. ${controller.text}');
              } else {
                ubicacionSelected = newLocationId ?? "";
                print('La ubicación no existe en la lista.');
              }
            },
            toUppercase: false,
          ),
        ),
      ),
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
            onValueChanged: handleAutocompleteValueChangedEdit,
            onValueChange: handleValueChangedEdit,
            toUppercase: false,
          ),
        ),
      ),
    );
  }
  Container searchButton() {
    return Container(
      margin: const EdgeInsets.fromLTRB(10, 0, 0, 0),
      width: MediaQuery.of(context).size.width-50,
      child: IgnorePointer(
        ignoring: !buscarButtonEnabled,
        child: Opacity(
          opacity: buscarButtonEnabled ? 1.0 : 0.6,
          child: ElevatedButtonIVRA(
            text: Texts.search,
            onPressed: () {
              if (inputCodePrimary.text.isNotEmpty &&
                  inputCodePrimary.text != "") {
                setState(() {
                  ubicacionesEnabled = true;
                  getMaterialInfo(inputCodePrimary.text, almacenID);
                });
              } else {
                CustomSnackBar.showWarningSnackBar(
                    context, Texts.barInsertMaterial);
              }
            },
          ),
        ),
      ),
    );
  }
  Widget tableCode(double width) {
    return Column(
      children: [
        Container(width: width,padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: const BoxDecoration(color: ColorPalette.primaryColor,
              borderRadius: BorderRadius.vertical(top: Radius.circular(10))),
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
        //fin de encabezado
        Container(
          decoration: const BoxDecoration(color: ColorPalette.backgroundSecondaryColor,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(10))),
          height: height/3*2,width: width,
          //crear lists de cards
          child: ListView.builder(
            itemCount: productosEscaneados.length,
            itemBuilder: (BuildContext context, int index) {
              return myCard(productosEscaneados[index], width);
            },
          ),
        ),
      ],
    );
  }
  Widget botonesDeAccion(){
    return
      Column(
        children: [
          const SizedBox(width: 15),
          Container(
            padding: const EdgeInsets.fromLTRB(0, 5, 0, 0),
            child: addCodeManually(),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.fromLTRB(0, 5, 0, 0),
            child: sendRegistration(),
          ),
          const SizedBox(width: 10),
        ],
      );
  }
  Widget textTablaContenido(String text, double width){
    return SizedBox(width: width,child: Text(text, textAlign: TextAlign.center,),);
  }
  Widget myCard(ProductoEscaneado productoEscaneado, double width){
    return MySwipeTileCard(
      colorBasico: ColorPalette.backgroundSecondaryColor, colorFondo: ColorPalette.backgroundSecondaryColor,
      containerB: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          textTablaContenido(productoEscaneado.cantidad.toString(),width/5-20),
          textTablaContenido(productoEscaneado.longitud.toString(),width/5-20),
          textTablaContenido((productoEscaneado.cantidad * productoEscaneado.longitud).toStringAsFixed(2),width/5-20),
          textTablaContenido(productoEscaneado.ubicacion.toString(),width/5-20),
          SizedBox(width: width/5-20,child:
          Icon(
            productoEscaneado.detalles == ''
                ? IconLibrary.iconCheck
                : IconLibrary.iconWarning,
            color: productoEscaneado.detalles == ''
                ? ColorPalette.ok
                : ColorPalette.accentColor,
          ),)
        ],
      ),
      onTapLR: () {
        inputQuantityManualyPrimary.text = productoEscaneado.cantidad.toString();
        handleAutocompleteValueChanged(productoEscaneado.ubicacion);
        inputLenghtManualyPrimary.text = productoEscaneado.longitud.toString();
        inputIncidencePrimary.text = productoEscaneado.detalles;
        editCodeManually(productoEscaneado);
      },
      onTapRL: () {
        alertDelete(productoEscaneado);
      },
      containerRL: const Row(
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
      ),
    );
  }
  Widget textTablaEncabezado(String text, double width){
    return  SizedBox(width: width,child: Text(text, style: const TextStyle(color: ColorPalette.backgroundColor),
      textAlign: TextAlign.center,));
  }
  ElevatedButton sendRegistration() {
    return ElevatedButton(
      onPressed: () {
        alertConfirmSend();
      },
      style: ButtonStyle(
        backgroundColor: MaterialStateProperty.all(ColorPalette.greenMenuColor),
      ),
      child: const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(Icons.check, color: ColorPalette.backgroundColor),
        Text(Texts.send,
              style: TextStyle(color: ColorPalette.backgroundColor)),
          SizedBox()
        ],
      ),
    );
  }
  void handleAutocompleteValueChangedEdit(String? value) {
    setState(() {
      selectedValueLugar = value;
    });
  }
  void handleValueChangedEdit(String? value) {
    setState(() {
      selectedValueLugar = value;
    });
  }
  /// nuevo registro desde zebra
  //este es un post común repetido n veces por un for
  //donde n es el tamaño de la lista de productosEscaneados
  Future<void> agregarRegistrosDesdeLista() async {
    List<ProductoEscaneado> productosNoEnviados = [];
    try{
      if(productosEscaneados.isNotEmpty){
        LoadingDialog.showLoadingDialog(context, Texts.loadingData);
        String totalRegistrado="";
        SharedPreferences preferences = await SharedPreferences.getInstance();
        String nombreCompleto = preferences.getString("nombreCompleto") ?? "Usuario";
        final folio = listMovilReporte.first.folio;
        List<MovilReporte> tempListMovilReporte = List.from(listMovilReporte);
        String fechaActual = getCurrentDate();
        DateTime now = DateTime.now();
        horaFinal='${_addLeadingZero(now.hour)}:${_addLeadingZero(now.minute)}:${_addLeadingZero(now.second)}.${_padMicroseconds(now.microsecond)}';
        int i = 0;
        bool encontrado = false;
        while(tempListMovilReporte.isNotEmpty && i<tempListMovilReporte.length){
          for(int j = 0; j < productosEscaneados.length; j++){
            if(productosEscaneados[j].cantidad == tempListMovilReporte[i].codigoUnico &&
                productosEscaneados[j].ubicacion == tempListMovilReporte[i].ubicacion &&
                productosEscaneados[j].longitud == tempListMovilReporte[i].cantidad
            ){
              tempListMovilReporte.removeAt(i);
              i = 0;
              encontrado = true;
              break;
            }
          }
          if(!encontrado){
            i++;
          }
          encontrado = false;
        }
        if(tempListMovilReporte.isEmpty && cantidad == listMovilReporte.first.stockTotal){
          P_Movil_ReporteController pMovilReporteController = P_Movil_ReporteController();
          bool subido = await pMovilReporteController.finalizarConteoUno(fechaActual, folio);
          bool publicacionProducto = false;

          CambiarHistoricosProvider cambiarHistoricosProvider = CambiarHistoricosProvider();
          ///Se va pone la fecha fin y cambiar a historico en un mismo proceso (PMovil_Inventarios_FechaFin_UPDATE)
          bool cambiarHistorico = await cambiarHistoricosProvider.postCambiarHistoricos(folio);

          double totalRegistrado = 0;
          if(cambiarHistorico){
            for(ProductoEscaneado x in productosEscaneados){
              totalRegistrado = x.longitud * x.cantidad.toDouble();
              CambiarHistoricosConteo3 conteo3 = await CambiarHistoricosConteo3(
                  ubicacion: x.ubicacion, cantidad: totalRegistrado,
                  productoId: productoID, ubicacionId: x.ubicacionID!);
              publicacionProducto = await cambiarHistoricosProvider.postPublicacionProducto(conteo3, 1);
            }
            if(subido && publicacionProducto){
              LoadingDialog.hideLoadingDialog(context);
              await myShowDialog(alertDiscrepancias(Texts.countTwo, Texts.countTwoSuccessNoDifference), context,);
              bool depuracionRealizada = await realizarDepuraciones();
              if(depuracionRealizada){
                Navigator.pop(context);
                CustomSnackBar.showSuccessSnackBar(context, Texts.resolutionSuccess);
                Vibration.vibrate(duration: 500);
              }else{
                CustomSnackBar.showErrorSnackBar(context, Texts.errorSavingRoute);
              }
            }
          }else{
            LoadingDialog.hideLoadingDialog(context);
            CustomSnackBar.showWarningSnackBar(context, Texts.errorSavingRoute);
          }
        }else{
          for (int i = 0; i < productosEscaneados.length; i++) {
            final product = productosEscaneados[i];
            final random = Random.secure();
            final bytes = List<int>.generate(16, (index) => random.nextInt(256));
            final idRegistro = bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join('');
            totalRegistrado = (productosEscaneados[i].cantidad * productosEscaneados[i].longitud).toString();

            P_Movil_Reporte2 miReporte = P_Movil_Reporte2(
              cantidad: productosEscaneados[i].cantidad.toString(),// CANTIDAD POR REGISTRO ESCANEADOS
              contenido: productosEscaneados[i].longitud.toString(),//LONGITUD
              total_registrado: totalRegistrado,//MULTIPLICAR REGISTROS ESCANEADOS POR LONGITUD
              ubicacion: productosEscaneados[i].ubicacion,
              estado: 'DIF',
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
              statusConteo: '2',
            );
            try{
              P_Movil_ReporteController reporteController = P_Movil_ReporteController();
              int resultado = await reporteController.postConteo2(miReporte);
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
          P_Movil_ReporteController p_movil_reporteController = P_Movil_ReporteController();
          bool subido = await p_movil_reporteController.finalizarConteoUnoDif(fechaActual, folio);

          LoadingDialog.hideLoadingDialog(context);
          if(productosEscaneados.isEmpty && subido){
            await myShowDialog(alertDiscrepancias(Texts.countTwo, Texts.countTwoSuccessWDifference), context,);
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
        }
      }else{
        CustomSnackBar.showInfoSnackBar(context, Texts.addRecords);
      }
    }catch(e){
      LoadingDialog.hideLoadingDialog(context);
      CustomSnackBar.showErrorSnackBar(context, Texts.errorSavingRoute);
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
    }
  }

  Future<bool> realizarDepuraciones() async {
    LoadingDialog.showLoadingDialog(context, Texts.loadingData);
    UbicacionProductoProvider ubicacionProductoProvider = UbicacionProductoProvider();
    _listUbicacionProducto = await ubicacionProductoProvider.getUbicacionProductos(productoID);
    List<UbicacionProducto> tempListUbicacionProducto = List.from(_listUbicacionProducto);
    for(UbicacionProducto x in tempListUbicacionProducto){
      for(ProductoEscaneado y in productosEscaneados){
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
                      Text(Texts.amount, style: TextStyle(color: ColorPalette.primaryColor, fontWeight: FontWeight.bold),),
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
  }Widget alertDialogConfirmar(String title,Function() onPressed) {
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
  Widget alertDiscrepancias(String title, String content){
    return CustomAlertDialog(
      title: title,
      content: Text(content),
      actions: <Widget>[
        ElevatedButtonIVRA(
          text: Texts.accept,
          onPressed: () {
            Navigator.of(context).pop(); // Cierra el diálogo
          },
        ),
      ],
    );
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
  void addProduct(String codeProduct, String lengthProduct, String cantidadAlerta) {
    double lengthProductDouble = double.parse(lengthProduct);
    double cantidadAlertaDouble = double.parse(cantidadAlerta);
    if (productosEscaneados.any((product) =>
    product.codigo == inputCodePrimary.text &&
        product.ubicacion == ubicacionSelected)) {
      //sumar un nuevo producto

      if (cantidadAlerta != "0") {
        //Viene de alerta manual
        ProductoEscaneado productoExistente = productosEscaneados.firstWhere(
                (product) => product.codigo == inputCodePrimary.text &&
                product.ubicacion == ubicacionSelected);
        productoExistente.cantidad += cantidadAlertaDouble.toInt();
      } else {
        //no viene de Alerta Manual
        ProductoEscaneado productoExistente = productosEscaneados.firstWhere((product) =>
        product.codigo == inputCodePrimary.text && product.ubicacion == ubicacionSelected);
        productoExistente.cantidad += 1;
      }
    } else {
      // El código no está en la lista lo voy a agregar
      if (cantidadAlerta != "0") {
        encontrarUbicacionID(ubicacionSelected);
        productosEscaneados.add(ProductoEscaneado(
            codigo: codeProduct,
            cantidad: cantidadAlertaDouble.toInt(),
            longitud: lengthProductDouble,
            ubicacion: ubicacionSelected,
            estatus: 'OK',
            detalles: inputIncidencePrimary.text,
            ubicacionID: locationID));
      } else {
        encontrarUbicacionID(ubicacionSelected);
        productosEscaneados.add(ProductoEscaneado(
            codigo: codeProduct,
            cantidad: 1,
            longitud: lengthProductDouble,
            ubicacion: ubicacionSelected,
            estatus: 'OK',
            detalles: inputIncidencePrimary.text,
            ubicacionID: locationID
        ));
      }
      calculateAmount();
    }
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
    }else{
      productosEscaneados.add(ProductoEscaneado(
          codigo: "0000",
          cantidad: cantidadAlertaDouble.toInt(),
          longitud: lengthProductDouble,
          ubicacion: ubicacionSelected,
          estatus: 'OK',
          detalles: inputIncidencePrimary.text,
          ubicacionID: locationID));

    }
    setState(() {});
    calculateAmount();
  }
  void encontrarUbicacionID(String? ubicacion){
    for(int i =0;i<ubicacionesWS.length;i++){
      if(ubicacionesWS[i].nombre == ubicacion){
        locationID=ubicacionesWS[i].ubicacionID;
      }
    }
  }
  Future<void> addCodeManualy(BuildContext context, String code, String cantidadAlerta) async {
    // primero revisamos si eligio ubicacion
    if (ubicacionSelected == "") {
      CustomSnackBar.showWarningSnackBar(context, Texts.barSelectUbicacion);
    }
    //aqui revisamos si la ubicacion esta dentro de las ubicaciones existentes
    else if (sugerenciasFiltradas.contains(ubicacionSelected)) {
      //ahora vamos a revisar si el producto esta dentro de la lista de escaneados
      for (var producto in productosEscaneados) {
        if (producto.codigo == code &&
            producto.ubicacion == ubicacionSelected) {
          //Mismo codigo y ubicacion
          print('REGISTRADO: ${producto.ubicacion}');
          print('UBICACION NUEVA: ${ubicacionSelected}');
          existeRegistro = true;
          break;
        } else {
          // entra aqui cuando cambia de ubicacion
        }
      }
      //existe el registro solo añade la cantidad
      cantidadAlerta = inputQuantityManualyPrimary.text;
      if (existeRegistro) {
        //aqui tengo que mandar la nueva cantidad y sumarla al registro ya existente :)
        addProduct(code, longitud, cantidadAlerta);
        Navigator.of(context).pop();
        existeRegistro = false;
      } else {
        if (productosEscaneados.isEmpty) {
          getCodigoProducto(code, productoID, cantidadAlerta);
          existeRegistro = false;
          Navigator.of(context).pop();
        } else {
          // aqui tengo que avisar que cambio el producto y que si esta de acuerdo :)
          Navigator.of(context).pop();
          await alertConfirmCambioProducto(context, code, productoID, cantidadAlerta);
        }
      }
    } else {
      //no existe la ubicacion
      CustomSnackBar.showInfoSnackBar(context, Texts.invalidLocation);
    }
  }
  void calculateAmount() {
    setState(() {
      cantidad = productosEscaneados.fold(
        0.0, (sum, product) => sum + (product.cantidad * product.longitud),
      );
    });
  }

  Future<void> alertConfirmCambioProducto(BuildContext context1, String code, String productoID, String cantidadAlerta) async {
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
                        getCodigoProducto(code, productoID, cantidadAlerta);
                        Navigator.of(context).pop();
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
  Future<dynamic> alertDelete(ProductoEscaneado productoEscaneado) {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState1) {
            return CustomAlertDialog(
              title: Texts.deleteRecord,
              content:const Text(Texts.askConfirm),
              actions: <Widget>[
                SizedBox(width: 120,
                  child: OutlinedButtonIVRA(
                    text: Texts.cancel,
                    onPressed: () {
                      Navigator.of(context).pop();},),
                ),
                SizedBox(width: 120,
                  child: ElevatedButtonIVRA(
                    text: Texts.accept,
                    onPressed: () {
                      setState(() {
                        productosEscaneados.remove(productoEscaneado);
                        calculateAmount();
                      });
                      Navigator.of(context).pop();
                    },),)],);},);},
    );
  }

  void editCodeManually(ProductoEscaneado productoEscaneado) {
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
                            }, text: productoEscaneado.ubicacion,),
                          MyTextfieldIcon(
                            labelText: Texts.amount, textController: inputQuantityManualyPrimary,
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
                          MyTextfieldIcon(colorLine: ColorPalette.primaryColor,
                            labelText: 'INCIDENCIA', textController: inputIncidencePrimary,
                            toUpperCase: true,
                            labelStyle: const TextStyle(color: ColorPalette.primaryColor,),
                            textStyle: const TextStyle(fontSize: 15, color: ColorPalette.primaryColor,),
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
                              inputIncidencePrimary.text = "";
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
                              if (inputQuantityManualyPrimary.text.isEmpty ||
                                  ubicacionSelected.isEmpty) {
                                CustomSnackBar.showInfoSnackBar(context, Texts.completeError);
                              } else {
                                // Guardar incidencia
                                if(sugerenciasFiltradas.contains(ubicacionSelected)){
                                  productoEscaneado.cantidad = double.parse(inputQuantityManualyPrimary.text).toInt();
                                  productoEscaneado.ubicacion = ubicacionSelected;
                                  productoEscaneado.longitud = double.parse(inputLenghtManualyPrimary.text);
                                  productoEscaneado.detalles = inputIncidencePrimary.text;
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
  Future<dynamic> alertConfirmReport() {
    Vibration.vibrate(duration: 500);
    return showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState1) {
            return CustomAlertDialog(title: 'ÉXITO',
              content: const Text(Texts.generatedSuccessfullyAlert),
              actions: <Widget>[
                ElevatedButtonIVRA(
                  text: Texts.accept,
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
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
              title: Texts.exitCountTwo,
              content:const Text(Texts.alertRegistryExit),
              actions: <Widget>[
                SizedBox(width: 120,
                  child: OutlinedButtonIVRA(
                    text: Texts.cancel,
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
  Future<dynamic> alertConfirmSend() {
    return showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState1) {
            return CustomAlertDialog(title: Texts.save,
              content:const Text(Texts.saveInfoQuestion),
              actions: <Widget>[
                SizedBox(width: 120,
                  child: OutlinedButtonIVRA(text: Texts.cancel,
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ),
                SizedBox(width: 120,
                  child: ElevatedButtonIVRA(text: Texts.accept,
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
  void alertCodeManually() {
    showDialog(context: context, barrierDismissible: false,
        builder:(BuildContext context1){
          return StatefulBuilder(
              builder: (BuildContext context, StateSetter setState)
              {return ScaffoldMessenger(child: Builder(
                  builder: (context) => Scaffold(
                    backgroundColor: Colors.transparent,
                    body: CustomAlertDialog(title: 'Insertar material manualmente',
                      content: Column(
                        children: [
                          MyAutocomplete(toUppercase: true,labelText: Texts.location.toUpperCase(), dropdownItems: sugerenciasFiltradas,
                            suffixIcon: const Icon(IconLibrary.location,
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
                          MyTextfieldIcon(enabled: true,
                            labelText: 'CANTIDAD', textController: inputQuantityManualyPrimary,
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
                              textStyle: const TextStyle(fontSize: 15,
                                color: ColorPalette.primaryColor,
                              ),
                            ),
                          ],
                        ],
                      ),
                      actions: [
                        SizedBox(width: 120,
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
                        SizedBox(width: 120,
                          child: ElevatedButtonIVRA(text: Texts.accept,
                            onPressed: () async {
                              if (inputCodeManualyPrimary.text.isNotEmpty) {
                                if(inputQuantityManualyPrimary.text.isNotEmpty) {
                                  await addCodeManualy(context1,
                                      inputCodeManualyPrimary.text,
                                      inputQuantityManualyPrimary.text);
                                  inputCodeManualyPrimary.text = "";
                                  inputQuantityManualyPrimary.text = "";
                                  inputLenghtManualyPrimary.text = "";
                                  inputIncidencePrimary.text = "";
                                  showLenght = false;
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
  void handleAutocompleteValueChanged(String? value) {
    setState(() {
      //inputUbicacionController.text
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
  Widget buildTextWithStyle(String label, String value) {
    return Container(
      margin: const EdgeInsets.all(5.0),
      child: RichText(
        text: TextSpan(
          style: DefaultTextStyle.of(context).style,
          children: <TextSpan>[
            TextSpan(text: '$label: ',
              style: const TextStyle(fontSize: 16, decoration: TextDecoration.none,
                color: ColorPalette.primaryColor, fontWeight: FontWeight.bold,
              ),
            ),
            TextSpan(text: value,
              style: const TextStyle(fontSize: 15,
                decoration: TextDecoration.none, color: ColorPalette.secondaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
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
            context, 'No cargo lista de almacenes');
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
          sugerenciasFiltradas.clear();
          sugerenciasFiltradas =
              ubicacionesWS.map((ubicacion) => ubicacion.nombre).toList();
          myAutocompleteCapitalKey = UniqueKey();
          ubicacionEnabled = true;
          buscarButtonEnabled = sugerenciasFiltradas.isNotEmpty;
        });
      } else {
        setState(() {
          ubicacionEnabled = false;
          buscarButtonEnabled = false;
        });
        CustomSnackBar.showInfoSnackBar(
            context, 'No contiene ubicaciones el almacen');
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
          sugerenciasFiltradas = widget.sugerenciasFiltradas;
          myAutocompleteCapitalKey = UniqueKey();
          ubicacionEnabled = true;
          buscarButtonEnabled = sugerenciasFiltradas.isNotEmpty;
        });
      } else {
        setState(() {
          ubicacionEnabled = false;
          buscarButtonEnabled = false;
        });
        CustomSnackBar.showInfoSnackBar(
            context, 'No contiene ubicaciones el almacen');
      }
    } catch (e) {
      connectionExceptionHandler.handleConnectionException(context, e);
    }
  }
  Future<void> getMaterialInfo(String code, String almacenID) async {
    DateTime now = DateTime.now();
    print('CONTENIDO DEL ALMACEN SELECCIONADO: $almacenID y $code');
    try {
      final materialProvider = MaterialProvider();
      print(code);
      print(almacenID);
      materialInfo = await materialProvider.getMateriales(code, almacenID);

      if (materialInfo.isNotEmpty) {
        setState(() {
          buscarButtonEnabled = false;
          codeMaterialEnabled = false;
          almacenEnabled = false;
          material = materialInfo.first.nombreProducto;
          disponible = materialInfo.first.disponible.toString();
          foundMaterial = true;
          longitud = materialInfo.first.longitud.toString();
          productoID = materialInfo.first.productoID;
          print('ESTE ES EL ID PRODUCTO: $productoID');
          horaInicial = '${_addLeadingZero(now.hour)}:${_addLeadingZero(now.minute)}:${_addLeadingZero(now.second)}.${_padMicroseconds(now.microsecond)}';
        });
      } else {
        CustomSnackBar.showInfoSnackBar(
            context, 'No se encuentra el material');
      }
    } catch (e) {
      connectionExceptionHandler.handleConnectionException(context, e);
    }
  }
  Future<void> getCodigoProducto(String code, String productoID, String cantidadAlerta) async {
    try {
      final codigoProductoProvider = CodigoProductoProvider(code, productoID);
      await codigoProductoProvider.getCodigoProducto();
      if (codigoProductoProvider.codigoEncontrado.isNotEmpty) {
        setState(() {
          inputCodePrimary.text = code;
          longitud=codigoProductoProvider.codigoEncontrado.first.longitud.toString();
          addProduct(
              code,
              codigoProductoProvider.codigoEncontrado.first.longitud.toString(),
              cantidadAlerta);
        });
      } else {
        CustomSnackBar.showInfoSnackBar(context, Texts.noExistMaterial);
      }
    } catch (e) {
      connectionExceptionHandler.handleConnectionException(context, e);
    }
  }
}