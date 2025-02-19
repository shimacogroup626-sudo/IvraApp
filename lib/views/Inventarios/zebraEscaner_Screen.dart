/*
@autor: Esmeralda Velazquez
@contacto: velazquezesmeraldard@gmail.com
@fecha creación: 01-12-2023
-- Hola aqui algunas cosas a contemplar:
   - Deje un maquetado de lo que seguiria con respecto a este modulo
   - Solo cree el usuario en Orange2, asegurate de crear los usuarios de cada
     una de las personas que estara usuando el dispositivo zebra.
@Fecha de finalización: 25-01-2024
*/
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_datawedge/flutter_datawedge.dart';
import 'dart:async';
import 'dart:io';
import 'package:flutter_datawedge/models/action_result.dart';
import 'package:flutter_datawedge/models/scan_result.dart';
import 'package:flutter_datawedge/models/scanner_status.dart';
import 'package:ivra_app/models/InventarioModels/almacen.dart';
import 'package:ivra_app/utils/color_palette.dart';
import 'package:ivra_app/widgets/ElevatedButton.dart';
import 'package:ivra_app/widgets/MySwipeTileCard.dart';
import 'package:ivra_app/widgets/autocomplete_decoration.dart';
import 'package:ivra_app/widgets/autocomplete_decorationCapital.dart';
import 'package:ivra_app/widgets/customAlertDialog.dart';
import 'package:ivra_app/widgets/dropdown_decoration.dart';
import 'package:ivra_app/utils/icon_library.dart';
import 'package:ivra_app/widgets/handleException.dart';
import 'package:ivra_app/widgets/my_textfieldicon.dart';
import 'package:ivra_app/utils/texts.dart';
import 'package:ivra_app/controllers/InventarioController/ubicacionProvider.dart';
import 'package:ivra_app/models/InventarioModels/ubicacion.dart';
import 'package:ivra_app/widgets/customSnackBar.dart';
import 'package:ivra_app/controllers/InventarioController/materialProvider.dart';
import 'package:ivra_app/widgets/outlinedButton.dart';
import 'package:ivra_app/controllers/InventarioController/codigoProductoProvider.dart';
import 'package:ivra_app/models/InventarioModels/listProductoCodigo.dart';
import 'package:ivra_app/models/InventarioModels/P_Movil_reporte2.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';
import '../../controllers/InventarioController/movilReporteController.dart';
import 'package:ivra_app/models/InventarioModels/material.dart';

import '../../widgets/loadingDialog.dart';

class ZebraScannerProducts extends StatefulWidget {
  List<Almacen> almacenesWS = [];
  List<Ubicacion> ubicacionesWS = [];
  List<String> sugerenciasFiltradas = [];
  ZebraScannerProducts({super.key, required this.almacenesWS, required this.ubicacionesWS, required this.sugerenciasFiltradas});

  @override
  _ZebraScannerProductsState createState() => _ZebraScannerProductsState();
}

class _ZebraScannerProductsState extends State<ZebraScannerProducts> {

  final connectionExceptionHandler = ConnectionExceptionHandler();

  late StreamSubscription<ScanResult> onScanResultListener;
  late StreamSubscription<ScannerStatus> onScannerStatusListener;
  late StreamSubscription<ActionResult> onScannerEventListener;
  late FlutterDataWedge fdw; // para escaner
  bool scannerEnabled = true;
  List<ScanResult> scanResults = [];
  String _lastStatus = '';
  Future<void>? initScannerResult;
  String? selectedValueLugar;

  String material = "", disponible = "", longitud = "", productoID = "";
  double registro = 0;
  double cantidad = 0;
  String cantidadAlerta = '0';
  String? selectedAlmacen = "NULL";
  TextEditingController inputUbicacionController = TextEditingController();
  List<Almacen> almacenesWS = [];
  List<String> sugerenciasFiltradas = [];
  List<Ubicacion> ubicacionesWS = [];
  List<MaterialInventario> materialInfo = [];
  String? selectedUbicacion = "";
  bool showLenght = false;
  TextEditingController inputCodePrimary = TextEditingController();
  TextEditingController inputCodeManualyPrimary = TextEditingController();
  TextEditingController inputQuantityManualyPrimary = TextEditingController();
  TextEditingController inputLenghtManualyPrimary = TextEditingController();
  //variables para editar registro
  TextEditingController inputQuantityEditPrimary = TextEditingController();
  TextEditingController inputLongEditPrimary = TextEditingController();
  TextEditingController inputLocationEditPrimary = TextEditingController();
  TextEditingController inputIncidencePrimary = TextEditingController();
  String totalEdit ="";
  //variables que guardan la hora de registro de inicio y fin
  String horaInicial="";
  String horaFinal = "";

  String locationID = "";
  Ubicacion? ubicacionEncontrada;
  int initialSizeList=0;
  late dynamic Function(String?) handleLocationChange;
  bool locationEditedFound=true;

  String almacenID = '';
  String locationSelected = "";
  List<ProductoEscaneado> productosEscaneados = [];
  Key myAutocompleteCapitalKey = UniqueKey();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  bool codeMaterialEnabled = true;
  bool almacenEnabled = true;
  bool ubicacionEnabled = false;
  bool buscarButtonEnabled = false;
  bool foundMaterial = false;
  bool existeRegistro = false;
  bool ubicacionesEnabled = false;

  TextEditingController otherIncidenceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    initScannerResult = initScanner();
    getAlmacenes();
    //mandamos la ubicacion de el almacen principal desde el inicio
    //getUbicaciones('EC3A0FE5-17B4-4005-9FAB-77C595AA690D');
    setUbicaciones();
  }

  @override
  void dispose() {
    onScanResultListener?.cancel();
    onScannerStatusListener?.cancel();
    onScannerEventListener?.cancel();
    super.dispose();
  }

  Future<void> initScanner() async {
    if (Platform.isAndroid) {
      fdw = FlutterDataWedge(profileName: 'DataWedgeFlutterDemo');
      onScanResultListener = fdw.onScanResult.listen((result) {
        setState(() {
          scanResults.add(result);
          addCode(result.data);
        });
      });
      onScannerStatusListener = fdw.onScannerStatus.listen(
          (status) => setState(() => _lastStatus = status.status.toString()));
      onScannerEventListener = fdw.onScannerEvent.listen((event) {});
      await fdw.initialize();
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: () async{
          return await alertConfirmExit();
        },
        child:  Scaffold(
        key: _scaffoldKey,
        appBar: AppBar(
          title: const Text("1° ${Texts.scanMaterial}"),
          centerTitle: true,
          backgroundColor: ColorPalette.primaryColor,
          flexibleSpace: Container(
              alignment: Alignment.centerRight,
              child: Container(
                margin: const EdgeInsets.fromLTRB(0, 35, 10, 10),
                child: Switch(
                  value: scannerEnabled,
                  onChanged: toggleScanner,
                  activeTrackColor: ColorPalette.greenMenuColor,
                  activeColor: ColorPalette.backgroundColor,
                  inactiveTrackColor: ColorPalette.err,
                  inactiveThumbColor: ColorPalette.backgroundColor,
                ),
              )),
        ),
        body: SingleChildScrollView(
          child: FutureBuilder(
              future: initScannerResult,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                return Container(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      //texto de información material
                      buildTextWithStyle(Texts.material, material),
                      buildTextWithStyle(Texts.amount, cantidad.toStringAsFixed(2)),
                      buildTextWithStyle(Texts.records.toUpperCase(), registro.toString()),
                      buildTextWithStyle(Texts.available, disponible),
                      primaryForm(),
                      textStatusScaner(),
                      tableCode(),
                    ],
                  ),
                );
              }),
        ),
        ),
    );
  }

///contenido del formulario para buscar material
  //Para este formulario primero se elige el codigo del material, posterior a eso
  //Se selecciona el almacen, y precionas buscar, para escanear tienes que elegir
  //una ubicación. <3
  Container primaryForm() {
    return Container(
      margin: const EdgeInsets.fromLTRB(15, 0, 5, 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              codeMaterial(),
              selectStore(),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              if(ubicacionesEnabled)...[
                selectLocation(inputUbicacionController),
              ]else...[
                searchButton(),
              ],
            ],
          ),
        ],
      ),
    );
  }

  SizedBox codeMaterial() {
    return SizedBox(width: 170,
      child: IgnorePointer(ignoring: !codeMaterialEnabled,
        child: Opacity(opacity: codeMaterialEnabled ? 1.0 : 0.6,
            child: MyTextfieldIcon(labelText: Texts.codeMaterial,
              labelStyle: const TextStyle(color: ColorPalette.primaryColor,),
              textStyle: const TextStyle(fontSize: 15, color: ColorPalette.primaryColor,),
              textController: inputCodePrimary, colorLine: ColorPalette.primaryColor,
              keyboardType: TextInputType.number, enabled: codeMaterialEnabled,
              toUpperCase: false,
            )),
      ),
    );
  }

  SizedBox selectStore() {
    // selecciona el almacen
    return SizedBox(width: 170.0,
      child: DropdownButtonHideUnderline(
        child: ButtonTheme(alignedDropdown: true,
            child: MyDropdown(
              dropdownItems: almacenesWS.map((almacen) => almacen.nombre).toList(),
              textStyle: const TextStyle(fontSize: 15, color: ColorPalette.primaryColor,),
              suffixIcon: const Icon(IconLibrary.arrowDawn, color: ColorPalette.primaryColor),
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

  SizedBox selectLocation(TextEditingController controller) {
    return SizedBox(width: MediaQuery.of(context).size.width-50,
      child: IgnorePointer(ignoring: !ubicacionEnabled,
        child: Opacity(opacity: ubicacionEnabled ? 1.0 : 0.6,
          child: MyAutocomplete(
            labelText: Texts.location.toUpperCase(), labelStyle: const TextStyle(color: ColorPalette.primaryColor),
            dropdownItems: sugerenciasFiltradas, textController: controller,
            colorLine: ColorPalette.primaryColor, suffixIcon: const Icon(IconLibrary.location,
                color: ColorPalette.primaryColor,),
            textStyle: const TextStyle(color: ColorPalette.primaryColor),
            onValueChanged: handleAutocompleteValueChanged,
            onValueChange: handleLocationChange = (String? newLocationId) {
              if (ubicacionesWS.any((ubicacion) => ubicacion.nombre == newLocationId)) {
                ubicacionEncontrada = ubicacionesWS.firstWhere((ubicacion) => ubicacion.nombre == newLocationId);
                locationID = ubicacionEncontrada!.ubicacionID;
                inputUbicacionController.text = newLocationId ?? "";
                print(ubicacionEncontrada);
                print('La ubicación existe en la lista. ${controller.text}');
              } else {
                inputUbicacionController.text = newLocationId ?? "";
                print('La ubicación no existe en la lista.');
              }
            }, toUppercase: true,
          ),
        ),
      ),
    );
  }

  // este se utiliza al editar un registro de la tabla
  SizedBox selectUbicationEdit(TextEditingController controller) {
    return SizedBox(width: 150,
      child: IgnorePointer(ignoring: !ubicacionEnabled,
        child: Opacity(opacity: ubicacionEnabled ? 1.0 : 0.6,
          child: MyAutocomplete(
            labelText:  "UBICACIÓN", labelStyle: const TextStyle(color: ColorPalette.primaryColor),
            dropdownItems: sugerenciasFiltradas, text: controller.text,
            colorLine: ColorPalette.primaryColor, suffixIcon: const Icon(IconLibrary.location,
                color: ColorPalette.primaryColor),
            textStyle: const TextStyle(color: ColorPalette.primaryColor),
            onValueChanged: handleAutocompleteValueChangedEdit,
            onValueChange: handleValueChangedEdit,
            toUppercase: true,
          ),
        ),
      ),
    );
  }

  Container searchButton() {
    return Container(margin: const EdgeInsets.fromLTRB(10, 0, 0, 0),
      width: MediaQuery.of(context).size.width-50,
      child: IgnorePointer(ignoring: !buscarButtonEnabled,
        child: Opacity(opacity: buscarButtonEnabled ? 1.0 : 0.6,
          child: ElevatedButtonIVRA(text: Texts.search,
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

  //tabla para mostrar los codigos escaneados
  Expanded tableCode() {
    return Expanded(child: Column(
        children: [Container(height: 28,
            color: ColorPalette.primaryColor,
            child: Row(children: [
                const Expanded(child: Text(Texts.amount,textAlign: TextAlign.center,
                    style: TextStyle(color: ColorPalette.backgroundColor),
                  ),),
                Expanded(child: Text(Texts.length.toUpperCase(),textAlign: TextAlign.center,
                    style: const TextStyle(color: ColorPalette.backgroundColor),
                  ),),
                Expanded(child: Text(Texts.location.toUpperCase(),textAlign: TextAlign.center,
                    style: const TextStyle(color: ColorPalette.backgroundColor),
                  ),),
                const Expanded(child: Text(Texts.status,textAlign: TextAlign.center,
                    style: TextStyle(color: ColorPalette.backgroundColor),
                  ),),
              ],
            ),
          ),
          //fin de encabezado
          Container(color: ColorPalette.backgroundSecondaryColor,
            height: 150, child: ListView.builder(
              itemCount: productosEscaneados.length,
              itemBuilder: (BuildContext context, int index) {
                return MySwipeTileCard(
                  colorBasico: ColorPalette.backgroundSecondaryColor, colorFondo: ColorPalette.backgroundColor,
                  containerB: Row(children: [
                      Expanded(child: Text(textAlign: TextAlign.center,
                          productosEscaneados[index].cantidad.toString(),

                        ),),
                      Expanded(child: Text(textAlign: TextAlign.center,
                          productosEscaneados[index].longitud.toString(),
                        ),),
                      Expanded(child: Text(textAlign: TextAlign.center,
                          productosEscaneados[index].ubicacion,
                        ),),
                      Expanded(child: IconButton(
                          onPressed: () {
                            int indexAlert = index;
                            alertIncidents(
                              context,
                              productosEscaneados[index].codigo,
                              productosEscaneados[index].detalles,
                              indexAlert,
                            );
                          },
                          icon: Icon(productosEscaneados[index].estatus == 'OK'
                                ? IconLibrary.iconCheck
                                : IconLibrary.iconWarning,
                            color: productosEscaneados[index].estatus == 'OK'
                                ? ColorPalette.ok
                                : ColorPalette.accentColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  onTapLR: () {
                    setState(() {
                      inputQuantityEditPrimary.text=productosEscaneados[index].cantidad.toString();
                      inputLongEditPrimary.text=productosEscaneados[index].longitud.toString();
                      inputLocationEditPrimary.text=productosEscaneados[index].ubicacion;
                      selectedValueLugar = productosEscaneados[index].ubicacion;
                      inputIncidencePrimary.text=productosEscaneados[index].detalles;
                      String cantidadTexto = productosEscaneados[index].cantidad.toString();
                      String longitudTexto = productosEscaneados[index].longitud.toString();

                      double cantidadDou = double.tryParse(cantidadTexto) ?? 0.0;
                      double longitudDou = double.tryParse(longitudTexto) ?? 0.0;
                      double resultado = cantidadDou * longitudDou;

                      totalEdit = resultado.toString();
                    });

                    alertEdit(index, productosEscaneados[index].codigo== "0000");
                  },
                  onTapRL: () {
                    alertDelete(index);
                  },
                  containerRL: const Row(
                    children: [
                      Icon(IconLibrary.iconDelete, color: ColorPalette.textColor,)
                    ],
                  ),
                  containerLR: const Row(
                    children: [Icon(IconLibrary.iconEdit, color: ColorPalette.textColor,)
                    ],
                  ),
                );
              },
            ),
          ),
          Row(
            children: [
              const SizedBox(width: 15),
              Container(padding: const EdgeInsets.fromLTRB(0, 5, 0, 0),
                child: addCodeManually(),
              ),
              const SizedBox(width: 10),
              Container(padding: const EdgeInsets.fromLTRB(0, 5, 0, 0),
                child: sendRegistration(),
              ),
              const SizedBox(width: 10),
            ],
          ),
        ],
      ),
    );
  }

  //guardar en la base de datos todos los registros :)
  ElevatedButton sendRegistration() {
    return ElevatedButton(
      onPressed: () {
        alertConfirmSend();
      },
      style: ElevatedButton.styleFrom(
        primary: ColorPalette.ok,
        minimumSize: const Size(160, 35),
      ),
      child: const Text(Texts.send),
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
  //este es un post comun repetido n veces por un for
  //donde n es el tamaño de la lista de productosEscaneados
  Future<void> agregarRegistrosDesdeLista() async {
    List<ProductoEscaneado> productosNoEnviados = [];

   if(productosEscaneados.isNotEmpty){
     LoadingDialog.showLoadingDialog(context, Texts.savingData);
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
     for (int i = 0; i < lenghtList; i++) {
       final product = productosEscaneados[i];
       final random = Random.secure();
       final bytes = List<int>.generate(16, (index) => random.nextInt(256));
       final idRegistro = bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join('');
       total_registrado = (productosEscaneados[i].cantidad * productosEscaneados[i].longitud).toString();

       P_Movil_Reporte2 miReporte = P_Movil_Reporte2(
         cantidad: productosEscaneados[i].cantidad.toStringAsFixed(0),// CANTIDAD POR REGISTRO ESCANEADOS
         contenido: productosEscaneados[i].longitud.toStringAsFixed(3),//LONGITUD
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

  //este es el boton para agregar un registro en la tabla  de forma manual
  ElevatedButton addCodeManually() {
    return ElevatedButton(
      onPressed: () {
        alertCodeManually();
      },
      style: ElevatedButton.styleFrom(
        primary: ColorPalette.primaryColor,
        minimumSize: const Size(160, 35),
      ),
      child: const Text(Texts.insertRecordManually),
    );
  }

  /*
  Este metodo es el mas complejo por asi decirlo, es el que agrega un nuevo codigo
  a la lista que se muestra en la tabla.
  Aqui tenemos que revisar varias cosas:
  -Si la ubicacion actual esta en la lista de ubicacion aqui llamada SugerenciasFiltradas
  -Si el codigo escaneado es igual al que tenemos en algun registro de la lista llamada productosEscaneados
  -Si el codigo y la ubicacion son el mismo y solo sumanos la cantidad
  -Si el codigo es el mismo pero tiene diferente ubicación se genera un nuevo registro
  -Si el codigo es diferente pero tiene una misma ubicación se genera un nuevo registro
   */
  void addCode(String code) {
    setState(() {
      if (!foundMaterial) {
        inputCodePrimary.text = code;
        //buscarButtonEnabled = false;
      } else {
        if (inputUbicacionController.text == "" ||
            inputUbicacionController.text == null) {
          CustomSnackBar.showWarningSnackBar(context, Texts.barSelectUbicacion);
        } else if (sugerenciasFiltradas
            .contains(inputUbicacionController.text)) {
          if (code == inputCodePrimary.text) {
            //el codigo escaneado es igual al que estamos contando
            for (var producto in productosEscaneados) {
              // revisar si la ubicacion actual esta dentro de lo escaneado
              if (producto.codigo == code &&
                  producto.ubicacion == inputUbicacionController.text) {
                //Mismo codigo y ubicacion
                existeRegistro = true;
                break;
              } else {
                // entra aqui cuando cambia de ubicacion
                print('Nuevo registro en ubicacion y codigo existente');
              }
            }
            if (existeRegistro) {
              addProduct(code, longitud, cantidadAlerta);
              existeRegistro = false;
            } else {
              print('Se escaneo un nuevo registro');
              if (productosEscaneados.isEmpty) {
                addProduct(code, longitud, cantidadAlerta);
                existeRegistro = false;
              } else {
                // despues entra aqui con el cambio de material o cambio de ubi
                alertConfirmCambioProducto(context, code, productoID);
              }
            }
          } else {
            alertConfirmCambioProducto(context, code, productoID);
            //Se escaneo un codigo diferente!!!!
          }
        } else {
          CustomSnackBar.showInfoSnackBar(context, Texts.invalidLocation);
        }
      }
    });
  }

  /*
  Este es otro metodo importante
  Aqui tal cual es solamente para agregar el nuevo registro
  -Los nuevos registros pueden tener diferente codigo porque su Longitud es diferente
  --Eso lo encuentras en la tabla CodGeneral con el idProducto, con ese veras que un
    producto tiene muchos codigos dependiendo de su longitud.
  Este metodo se manda llamar en todos los casos cuando se necesita sumar un nuevo producto
  --Ya sea que venga de la alerta para agregar una producto de forma manual o que se escanee
   */
  void addProduct(String codeProduct, String lengthProduct, String cantidadAlerta) {
    double lengthProductDouble = double.parse(lengthProduct);
    double cantidadAlertaDouble = double.parse(cantidadAlerta);
    if (productosEscaneados.any((product) =>
    product.codigo == inputCodePrimary.text &&
        product.ubicacion == inputUbicacionController.text)) {
      //sumar un nuevo producto

      if (cantidadAlerta != "0") {
        //Viene de alerta manual
        ProductoEscaneado productoExistente = productosEscaneados.firstWhere(
                (product) =>
            product.codigo == inputCodePrimary.text &&
                product.ubicacion == inputUbicacionController.text);
        productoExistente.cantidad += cantidadAlertaDouble.toInt();
        registro += cantidadAlertaDouble; //suma general
        cantidad += lengthProductDouble;
      } else {
        //no viene de Alerta Manual
        ProductoEscaneado productoExistente = productosEscaneados.firstWhere(
                (product) =>
            product.codigo == inputCodePrimary.text &&
                product.ubicacion == inputUbicacionController.text);
        productoExistente.cantidad += 1;
        registro += 1; //suma general
        cantidad += lengthProductDouble;
      }
    } else {
      // El código no está en la lista lo voy a agregar
      if (cantidadAlerta != "0") {
        encontrarUbicacionID(inputUbicacionController.text);
        productosEscaneados.add(ProductoEscaneado(
            codigo: codeProduct,
            cantidad: cantidadAlertaDouble.toInt(),
            longitud: lengthProductDouble,
            ubicacion: inputUbicacionController.text,
            estatus: 'OK',
            detalles: '',
            ubicacionID: locationID));
        registro += 1; //suma general
        cantidad += lengthProductDouble;
      } else {
        encontrarUbicacionID(inputUbicacionController.text);
        productosEscaneados.add(ProductoEscaneado(
            codigo: codeProduct,
            cantidad: 1,
            longitud: lengthProductDouble,
            ubicacion: inputUbicacionController.text,
            estatus: 'OK',
            detalles: '',
            ubicacionID: locationID
        ));
        registro += 1; //suma general
        cantidad += lengthProductDouble;
      }
    }
  }

  void addProduct2(String lengthProduct, String cantidadAlerta) {
    double lengthProductDouble = double.parse(lengthProduct);
    double cantidadAlertaDouble = double.parse(cantidadAlerta);
    if(productosEscaneados.any((product) => product.codigo == "0000"
        && product.ubicacion == inputUbicacionController.text
        && product.longitud == lengthProductDouble)
    ) {
      // Encuentra el producto existente y suma la cantidad
      ProductoEscaneado productoExistente = productosEscaneados.firstWhere((product) =>
      product.codigo == "0000" &&
          product.ubicacion == inputUbicacionController.text &&
          product.longitud == lengthProductDouble
      );
      productoExistente.cantidad += cantidadAlertaDouble.toInt();
      setState(() {});
    }else{
      productosEscaneados.add(ProductoEscaneado(
          codigo: "0000",
          cantidad: cantidadAlertaDouble.toInt(),
          longitud: lengthProductDouble,
          ubicacion: inputUbicacionController.text,
          estatus: 'OK',
          detalles: '',
          ubicacionID: locationID));
      setState(() {});
      registro += 1; //suma general
    }
    calculateAmount();
  }

  //este lo hice para buscar en id de la ubicacion elegida actual, no lo tenia contemplado
  //y por eso lo tuve que hacer asi jejeje
  void encontrarUbicacionID(String? ubicacion){
  for(int i =0;i<ubicacionesWS.length;i++){
    if(ubicacionesWS[i].nombre == ubicacion){
      locationID=ubicacionesWS[i].ubicacionID;
    }
  }
}

  Future<void> addCodeManualy(BuildContext context, String code, String cantidadAlerta) async {
    // primero revisamos si eligio ubicacion
    if (inputUbicacionController.text == "" ||
        inputUbicacionController.text == null) {
      CustomSnackBar.showWarningSnackBar(context, Texts.barSelectUbicacion);
    }
    //aqui revisamos si la ubicacion esta dentro de las ubicaciones existentes
    else if (sugerenciasFiltradas.contains(inputUbicacionController.text)) {
      //ahora vamos a revisar si el producto esta dentro de la lista de escaneados
      for (var producto in productosEscaneados) {
        if (producto.codigo == code &&
            producto.ubicacion == inputUbicacionController.text) {
          //Mismo codigo y ubicacion
          print('REGISTRADO: ${producto.ubicacion}');
          print('UBICACION NUEVA: ${inputUbicacionController.text}');
          existeRegistro = true;
          break;
        } else {
          // entra aqui cuando cambia de ubicacion
        }
      }
      //existe el registro solo añade la cantidad porfi
      if (existeRegistro) {
        //aqui tengo que mandar la nueva cantidad y sumarla al registro ya existente :)
        setState(() {
          cantidadAlerta = inputQuantityManualyPrimary.text;
        });

        addProduct(code, longitud, cantidadAlerta);
        Navigator.of(context).pop();
        existeRegistro = false;
      } else {
        if (productosEscaneados.isEmpty) {
          addProduct(code, longitud, cantidadAlerta);
          existeRegistro = false;
          Navigator.of(context).pop();
        } else {
          // aqui tengo que avisar que cambio el producto y que si esta de acuerdo :)
          Navigator.of(context).pop();;
          await alertConfirmCambioProducto(context, code, productoID);
        }
      }
    } else {
      //no existe la ubicacion
      CustomSnackBar.showInfoSnackBar(context, Texts.invalidLocation);
    }
  }

  //Esto lo mando llamar cada que necesito calcular la cantidad y los registros que aparecen en la pantalla
  void calculateAmount() {
    setState(() {
      cantidad = productosEscaneados.fold(
        0.0, (sum, product) => sum + (product.cantidad * product.longitud),
      );
    });
  }

  void calculateRecords(){
    setState(() {
      registro = productosEscaneados.fold(
        0, (sum, product) => sum + (product.cantidad));
    });
  }

///Alertas ---TODAS estan aqui
  Future<void> alertConfirmCambioProducto(BuildContext context1, String code, String productoID) async {
    fdw.enableScanner(false);
    showDialog(
      context: context1,
      builder: (BuildContext context1) {
        return StatefulBuilder(
          builder: (BuildContext context1, StateSetter setState) {
            return WillPopScope(
              onWillPop: () async {
                fdw.enableScanner(true);
                return true;
              },
              child:  CustomAlertDialog(
              title: Texts.titleCareful,
              content: const Text(Texts.changeCode),
              actions: <Widget>[
                SizedBox(width: 120,
                  child: OutlinedButtonIVRA(text: Texts.cancel,
                    onPressed: () {
                      fdw.enableScanner(true);
                      Navigator.of(context).pop();
                    },
                  ),
                ),
                SizedBox(width: 120,
                  child: ElevatedButtonIVRA(text: Texts.accept,
                    onPressed: () {
                      fdw.enableScanner(true);
                      getCodigoProducto(code, productoID);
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

  Future<dynamic> alertDelete(int index) {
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
                  child: OutlinedButtonIVRA(text: Texts.cancel,
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ),
                SizedBox(width: 120,
                  child: ElevatedButtonIVRA(text: Texts.accept,
                    onPressed: () {
                      setState(() {
                        productosEscaneados.removeAt(index);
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

  void alertEdit(int index, bool edit) {
    showDialog(context: context, barrierDismissible: false,
      builder: (BuildContext context1) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return ScaffoldMessenger(
              child: Builder(
                builder: (context) => Scaffold(
                  backgroundColor: Colors.transparent,
                  body: CustomAlertDialog(
                    title: Texts.editRecord,
                    content: Column(children: [
                        Row(children: [Expanded(
                              child: MyTextfieldIcon(labelText: Texts.amount,
                                labelStyle: const TextStyle(
                                  color: ColorPalette.primaryColor,),
                                textStyle: const TextStyle(fontSize: 14,
                                  color: ColorPalette.primaryColor,),
                                textController: inputQuantityEditPrimary,
                                colorLine: ColorPalette.primaryColor,
                                toUpperCase: false, keyboardType: TextInputType.number,
                                onChanged: (text) {
                                  setState(() {
                                    double cantidadEdit = double.tryParse(text) ?? 0.0;
                                    double longitudConst = double.tryParse(inputLongEditPrimary.text) ?? 0.0;
                                    double resultadoEdit = cantidadEdit * longitudConst;
                                    totalEdit = resultadoEdit.toString();
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(child: MyTextfieldIcon(labelText: Texts.length.toUpperCase(),
                                labelStyle: TextStyle(
                                  color: edit? ColorPalette.primaryColor: ColorPalette.buttonColorOutilined,
                                ),
                                textStyle: TextStyle(fontSize: 14,
                                  color: edit? ColorPalette.primaryColor: ColorPalette.buttonColorOutilined,
                                ),
                                textController: inputLongEditPrimary,
                                colorLine: ColorPalette.buttonColorOutilined, toUpperCase: false,
                                keyboardType: TextInputType.number,enabled: edit,
                              ),
                            ),
                            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  const Text(Texts.total, style: TextStyle(fontSize: 18, color: ColorPalette.primaryColor)),
                                  Text(totalEdit ?? "", style: const TextStyle(fontSize: 18)),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Row(children: [selectUbicationEdit(inputLocationEditPrimary),],
                        ),
                      ],
                    ),
                    actions: <Widget>[
                      SizedBox(width: 120,
                        child: OutlinedButtonIVRA(text: Texts.cancel,
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                        ),
                      ),
                      SizedBox(width: 120,
                        child: ElevatedButtonIVRA(text: Texts.save,
                          onPressed: () {
                            setState(() {
                              print(selectedValueLugar);
                              if (inputQuantityEditPrimary.text.isNotEmpty ||
                                  totalEdit.isNotEmpty ||
                                  selectedValueLugar!.isNotEmpty) {
                                if (sugerenciasFiltradas.contains(selectedValueLugar)) {
                                  print('UBICACION EXISTE ??? ${selectedValueLugar}');
                                  double? cantidadAsNum = double.tryParse(inputQuantityEditPrimary.text);

                                  if (cantidadAsNum != null) {
                                    double cantidadRedondeada = (cantidadAsNum < 1) ? 0 : cantidadAsNum;
                                    if (cantidadRedondeada != 0) {
                                      // guardar el registro
                                      for(int i =0;i<ubicacionesWS.length;i++){
                                        if(ubicacionesWS[i].nombre == selectedValueLugar){
                                          productosEscaneados[index].ubicacionID=ubicacionesWS[i].ubicacionID;
                                        }
                                      }
                                      productosEscaneados[index].cantidad = cantidadRedondeada.toInt();
                                      cantidad = double.tryParse(totalEdit) ?? 0;
                                      productosEscaneados[index].ubicacion = selectedValueLugar!;
                                      productosEscaneados[index].detalles = inputIncidencePrimary.text;
                                      if(edit){
                                        productosEscaneados[index].longitud = double.parse(inputLongEditPrimary.text);
                                      }
                                      calculateAmount();
                                      calculateRecords();
                                      Navigator.of(context).pop();
                                    } else {
                                      CustomSnackBar.showInfoSnackBar(context, Texts.zeroQuantity);
                                    }
                                  } else {
                                    CustomSnackBar.showInfoSnackBar(context, Texts.numQuantity);
                                  }
                                } else {
                                  CustomSnackBar.showInfoSnackBar(context, Texts.locationDoesNotExist);
                                }
                              } else {
                                CustomSnackBar.showInfoSnackBar(context, Texts.completeError);
                              }
                            });
                          },
                        ),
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

  Future<dynamic> alertIncidents(BuildContext context, String code, String detalles, int index) {
    setState(() {
      otherIncidenceController.text = detalles;
    });
    return showDialog(barrierDismissible: false, context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState1) {
            return CustomAlertDialog(title: Texts.incidents,
              content: Column(
                children: [MyTextfieldIcon(labelText: Texts.enterIncident,
                      labelStyle: const TextStyle(color: ColorPalette.primaryColor,),
                      textStyle: const TextStyle(fontSize: 18,
                        color: ColorPalette.primaryColor,),
                      textController: otherIncidenceController,
                      colorLine: ColorPalette.primaryColor, toUpperCase: false),
                ],
              ),
              actions: <Widget>[
                SizedBox(width:120,
                  child: OutlinedButtonIVRA(text: Texts.cancel,
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ),
                SizedBox(width: 120, child:  ElevatedButtonIVRA(text: Texts.accept,
                  onPressed: () {
                    //aqui se va a guardar la incidencia seleccionada :)
                    setState(() {
                      productosEscaneados[index].detalles =
                          otherIncidenceController.text;
                      otherIncidenceController.text = '';
                      print('Producto escaneado: ${productosEscaneados[index].detalles}');
                      if (productosEscaneados[index].detalles != 'OK' &&
                          productosEscaneados[index].detalles != '') {
                        productosEscaneados[index].estatus = '0';
                      } else if (productosEscaneados[index].detalles.trim().toUpperCase() == "OK" ||
                          productosEscaneados[index].detalles.trim().toUpperCase() == "" ||
                          productosEscaneados[index].detalles.trim().toUpperCase() == "Ok") {
                        productosEscaneados[index].estatus = 'OK';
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

  Future<dynamic> alertConfirmReport() {
    Vibration.vibrate(duration: 500);
    return showDialog(barrierDismissible: false, context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState1) {
            return CustomAlertDialog(title: 'ÉXITO',
              content: const Text(Texts.generatedSuccessfullyAlert),
              actions: <Widget>[ElevatedButtonIVRA(text: Texts.accept,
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

  //¿Estas seguro que quieres salir de la pantalla de primer conteo?
  Future<dynamic> alertConfirmExit() {
    return showDialog(barrierDismissible: false, context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return CustomAlertDialog(title: Texts.exitCountOne,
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

  Future<dynamic> alertConfirmSend() {
    return showDialog(barrierDismissible: false, context: context,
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
              {
                return ScaffoldMessenger(child: Builder(
                  builder: (context) => Scaffold(
                      backgroundColor: Colors.transparent,
                      body: CustomAlertDialog(
                        title: 'Insertar material manualmente',
                        content: Column(
                          children: [
                            if(!showLenght)...[
                              MyTextfieldIcon(colorLine: ColorPalette.primaryColor,
                                labelText: 'Codigo:', textController: inputCodeManualyPrimary,
                                keyboardType: TextInputType.number, toUpperCase: false,
                                labelStyle: const TextStyle(
                                  color: ColorPalette.primaryColor,),
                                textStyle: const TextStyle(fontSize: 15,
                                  color: ColorPalette.primaryColor,),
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
                              ),
                            ],
                            MyTextfieldIcon(colorLine: ColorPalette.primaryColor,
                              labelText: 'Cantidad:', textController: inputQuantityManualyPrimary,
                              keyboardType: TextInputType.number, toUpperCase: true,
                              labelStyle: const TextStyle(color: ColorPalette.primaryColor,),
                              textStyle: const TextStyle(fontSize: 15,
                                color: ColorPalette.primaryColor,
                              ),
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
                                labelText: 'Longitud:', textController: inputLenghtManualyPrimary,
                                keyboardType: TextInputType.number, toUpperCase: true,
                                labelStyle: const TextStyle(color: ColorPalette.primaryColor,),
                                textStyle: const TextStyle(fontSize: 15,
                                  color: ColorPalette.primaryColor,
                                ),
                              ),
                            ]
                          ],
                        ),
                        actions: [
                          SizedBox(width: 120,
                            child: OutlinedButtonIVRA(text: Texts.cancel,
                              onPressed: () {
                                Navigator.of(context1).pop();
                              },
                            ),
                          ),
                          SizedBox(width: 120,
                            child: ElevatedButtonIVRA(text: Texts.accept,
                              onPressed: () {
                                if (inputCodeManualyPrimary.text.isNotEmpty) {
                                  if(inputQuantityManualyPrimary.text.isNotEmpty) {
                                    addCodeManualy(
                                        context1,
                                        inputCodeManualyPrimary.text,
                                        inputLenghtManualyPrimary.text);
                                    inputCodeManualyPrimary.text = "";
                                    inputQuantityManualyPrimary.text = "";
                                    inputLenghtManualyPrimary.text = "";
                                    showLenght = false;
                                  }else{
                                    CustomSnackBar.showInfoSnackBar(context, 'Ingrese información para continuar');
                                  }
                                } else {
                                  if(inputQuantityManualyPrimary.text.isNotEmpty && inputLenghtManualyPrimary.text.isNotEmpty) {
                                    addProduct2(inputLenghtManualyPrimary.text, inputQuantityManualyPrimary.text);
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

///Metodos para manejar codigo de escaner
  void handleAutocompleteValueChanged(String? value) {
    setState(() {
      inputUbicacionController.text = value ?? "";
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

  void toggleScanner(bool isEnabled) {
    setState(() {
      scannerEnabled = isEnabled;
      if (scannerEnabled) {
        fdw.enableScanner(true);
      } else {
        fdw.enableScanner(false);
      }
    });
  }

  //este es el texto que tengo para avisar que el escaner esta apagado o prendido
  Row textStatusScaner() {
    return Row(children: [
        Expanded(child: Text(
            _getStatusText(_lastStatus),
            style: TextStyle(fontSize: 16, color: _getStatusColor(_lastStatus),),
          ),
        )
      ],
    );
  }

///estilos de textos de informacion de material y escaner
  Widget buildTextWithStyle(String label, String value) {
    return Container(margin: const EdgeInsets.all(5.0),
      child: RichText(text: TextSpan(
          style: DefaultTextStyle.of(context).style,
          children: <TextSpan>[
            TextSpan(text: '$label: ',
              style: const TextStyle(fontSize: 16, decoration: TextDecoration.none,
                color: ColorPalette.primaryColor, fontWeight: FontWeight.bold,
              ),
            ),
            TextSpan(text: value,
              style: const TextStyle(fontSize: 15, decoration: TextDecoration.none,
                color: ColorPalette.secondaryColor, fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getStatusText(String status) {
    if (status == 'ScannerStatusType.WAITING') {
      return Texts.scannerOn;
    } else if (status == 'ScannerStatusType.DISABLED') {
      return Texts.scannerDisabled;
    } else if (status == 'ScannerStatusType.SCANNING') {
      return Texts.scanning;
    } else {
      return '';
    }
  }

  Color _getStatusColor(String status) {
    if (status == 'ScannerStatusType.WAITING') {
      return ColorPalette.greenColor;
    } else if (status == 'ScannerStatusType.DISABLED') {
      return ColorPalette.err;
    } else if (status == 'ScannerStatusType.SCANNING') {
      return ColorPalette.primaryColor;
    } else {
      return ColorPalette.textColor;
    }
  }

///formatos para fechas y horas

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

///traer informacion web service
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
          sugerenciasFiltradas = ubicacionesWS.map((ubicacion) => ubicacion.nombre).toList();
          myAutocompleteCapitalKey = UniqueKey();
          ubicacionEnabled = true;
          buscarButtonEnabled = sugerenciasFiltradas.isNotEmpty;
        });
      } else {
        setState(() {
          ubicacionEnabled = false; buscarButtonEnabled = false;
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
          sugerenciasFiltradas = widget.sugerenciasFiltradas;
          myAutocompleteCapitalKey = UniqueKey();
          ubicacionEnabled = true;
          buscarButtonEnabled = sugerenciasFiltradas.isNotEmpty;
        });
      } else {
        setState(() {
          ubicacionEnabled = false;buscarButtonEnabled = false;
        });
        CustomSnackBar.showInfoSnackBar(
            context, Texts.notLocationsInStore);
      }
    } catch (e) {connectionExceptionHandler.handleConnectionException(context, e);}
  }

  Future<void> getMaterialInfo(String code, String almacenID) async {
    DateTime now = DateTime.now();
    try {
      final materialProvider = MaterialProvider();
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
            context, Texts.notFindMaterial);
      }
    } catch (e) {connectionExceptionHandler.handleConnectionException(context, e);}
  }

  Future<void> getCodigoProducto(String code, String productoID) async {
    try {
      final codigoProductoProvider = CodigoProductoProvider(code, productoID);
      await codigoProductoProvider.getCodigoProducto();
      if (codigoProductoProvider.codigoEncontrado.isNotEmpty) {
        setState(() {
          inputCodePrimary.text = code;
          longitud=codigoProductoProvider.codigoEncontrado.first.longitud.toString();
          addProduct(code, codigoProductoProvider.codigoEncontrado.first.longitud.toString(),
              cantidadAlerta);
        });
      } else {CustomSnackBar.showInfoSnackBar(context, Texts.noExistMaterial);}
    } catch (e) {connectionExceptionHandler.handleConnectionException(context, e);}
  }
}
