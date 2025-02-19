/*
@autor: Fernanda Pastrano
@contacto: fernandadelacruz1002@gmail.com
@fecha creación: 01-12-2023
 */
import 'package:flutter/material.dart';
import 'package:ivra_app/controllers/RecepcionMaterialesControllers/contenedorController.dart';
import 'package:ivra_app/models/RecepcionMaterialesModels/contenedores_id_model.dart';
import 'package:ivra_app/utils/color_palette.dart';
import 'package:ivra_app/utils/icon_library.dart';
import 'package:ivra_app/utils/texts.dart';
import 'package:ivra_app/views/RecepcionMateriales/registro_materiales_detalle.dart';
import 'package:ivra_app/widgets/customSnackBar.dart';
import 'package:ivra_app/widgets/loadingDialog.dart';
import '../../controllers/AreaController/areaController.dart';
import '../../widgets/MyDateUtils.dart';
import '../../widgets/constants.dart';
import '../../widgets/customLongButton.dart';
import '../../widgets/handleException.dart';
import '../../widgets/my_textfieldicon.dart';
import 'package:ivra_app/widgets/elevatedButton.dart';
import 'package:ivra_app/widgets/customAlertDialog.dart';
import 'package:ivra_app/widgets/outlinedButton.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class CapturaMaterial extends StatefulWidget {
  @override
  _CapturaMaterialState createState() => _CapturaMaterialState();
}
class _CapturaMaterialState extends State<CapturaMaterial> {
  final double contenedorAltura = 10.0;
  TextEditingController _dateController = TextEditingController();
  DateTime selected = DateTime.now();
  DateTime initial = DateTime(2000);
  DateTime last = DateTime(2025);
  bool isBodegaDropdownOpen = false;
  bool _checkDanos = false;
  bool _checkCandado = false;
  bool _checkGolpes = false;
  bool _checkEnBuenasCondiciones = false;
  bool _checkBuenasCondiciones = false;
  bool _checkSucio = false;
  bool _checkGolpeadoPorDentro = false;
  bool _checkMojado = false;
  bool _showChecklist = false;
  bool _isEditingPedido = false;
  bool _isEditingCandado = false;
  bool _isEditingRecibe = false;
  bool _isEditingEtiqueta = false;
  bool _isEditingPlacas = false;
  String selectedBodega = 'Bodega';
  double  width = 0;

  final TextEditingController inputController = TextEditingController();
  final TextEditingController inputtController = TextEditingController();
  final TextEditingController _pedidoController = TextEditingController();
  final TextEditingController _candadoController = TextEditingController();
  final TextEditingController _recibeController = TextEditingController();
  final TextEditingController _etiquetaController = TextEditingController();
  final TextEditingController _placasController = TextEditingController();
  final TextEditingController _idContenedor = TextEditingController();
  final TextEditingController _almacenID = TextEditingController();
  final TextEditingController _detallesRecibir = TextEditingController();
  final TextEditingController _detallesSalida = TextEditingController();

  List<ContenedorDetalle> detallesRecibir = [];
  List<ContenedorDetalle> detallesSalida = [];

  List<ContenedorDetalle> detalles = [
    ContenedorDetalle('Daños (abolladuras, etc)', false),
    ContenedorDetalle('Candado Manipulado', false),
    ContenedorDetalle('Golpes', false),
    ContenedorDetalle('En Buenas Condiciones', false),
    ContenedorDetalle('Sucio', false),
    ContenedorDetalle('Golpeado por Dentro', false),
    ContenedorDetalle('Mojado', false),
  ];

  @override
  Widget build(BuildContext context) {
     _dateController.text = _getFormattedDate();
    width = MediaQuery.of(context).size.width/2-25;
    return Scaffold(
        appBar: AppBar(
          title: const Center(
            child: Text(
              'Recepción y Registro de Mercancía por Contenedor',
              style: TextStyle(
                fontSize: 18.0,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          backgroundColor: ColorPalette.primaryColor,
          actions: const [
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Código:',
                  style: TextStyle(fontSize: 10.0,
                      color: Colors.white,
                      fontWeight: FontWeight.bold),
                ),
                Text(
                  'Versión:',
                  style: TextStyle(fontSize: 10.0,
                      color: Colors.white,
                      fontWeight: FontWeight.bold),
                ),
                Text(
                  'Elabora:',
                  style: TextStyle(fontSize: 10.0,
                      color: Colors.white,
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
            SizedBox(width: 8.0),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'R1POPE03',
                  style: TextStyle(fontSize: 10.0, color: Colors.white),
                ),
                Text(
                  '01',
                  style: TextStyle(fontSize: 10.0, color: Colors.white),
                ),
                Text(
                  'Lider de Recibo',
                  style: TextStyle(fontSize: 10.0, color: Colors.white),
                ),
              ],
            ),
          ],
          leading: IconButton(
            icon: const Icon(
              IconLibrary.iconBack,
              color: Colors.white,
              size: 30.0,
            ),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        myContainer(_dateController, "Fecha de Elaboración:", width, IconLibrary.iconCalendar,(){
                          //MyDateUtils.displayDatePicker(context, _dateController, selected, initial, last);
                        },false),
                        const SizedBox(height: 14),
                        myContainer(_pedidoController, "Número de Pedido:", width, IconLibrary.iconEdit,(){}, true),
                        const SizedBox(height: 14),
                        myContainer(_candadoController, "Número de Candado:", width, IconLibrary.iconEdit,(){}, true),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        myContainer(_recibeController, "Nombre quien Recibe:", width, IconLibrary.iconEdit,(){},true),
                        const SizedBox(height: 14),
                        myContainer(_etiquetaController, "Nombre quien Etiqueta:", width, IconLibrary.iconEdit,(){}, true),
                        const SizedBox(height: 14),
                        SizedBox(width: width,child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                          myContainer(_placasController, "Placas:", width/1.4, IconLibrary.iconEdit,(){}, true, ),
                          DropdownButton<String>(
                            value: selectedBodega,
                            onChanged: (String? value) {
                              if (value != null) {
                                setState(() {
                                  selectedBodega = value;
                                  _showChecklist = value == 'Bodega';
                                });
                              }
                            },
                            items: ['Bodega', 'Kappa', 'Gamma', 'Monjaraz', 'Monjaraz 2', 'Delta', 'Kayro']
                                .map<DropdownMenuItem<String>>(
                                  (String value) =>
                                  DropdownMenuItem<String>(
                                    value: value,
                                    child: Text(value),
                                  ),
                            ).toList(),
                          ),
                        ],),)
                      ],
                    ),
                  ],
                ),
                Container(
                  margin: EdgeInsets.symmetric(vertical: 15.0),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Divider(
                        color: ColorPalette.primaryColor,
                        thickness: 23.0,
                      ),
                      Positioned(
                        child: Text(
                          'Detalles del Contenedor al Recibir',
                          style: TextStyle(
                            fontSize: 15.0,
                            fontWeight: FontWeight.bold,
                            color: ColorPalette.backgroundColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8.0),
                            decoration: BoxDecoration(
                              color: ColorPalette.backgroundSecondaryColor,
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 2),
                                Container(decoration: BoxDecoration(color: ColorPalette.primaryColor, borderRadius: BorderRadius.circular(10)),
                                  child: const Padding(padding: EdgeInsets.all(5),child: Text(
                                  'EXTERIOR',
                                  style: TextStyle(
                                    color: ColorPalette.backgroundColor,
                                  ),
                                ),),),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    Checkbox(
                                      value: _checkDanos,
                                      onChanged: (bool? value) {
                                      setState(() {
                                        _checkDanos = value ?? false;
                                        detalles[0].seleccionado = _checkDanos;
                                      });
                                      },
                                    ),
                                    Text('Daños(abolladuras,etc)'),
                                  ],
                                ),
                                SizedBox(height: 5),
                                Row(
                                  children: [
                                    Checkbox(
                                      value: _checkCandado,
                                      onChanged: (bool? value) {
                                        setState(() {
                                          _checkCandado = value ?? false;
                                          detalles[0].seleccionado = _checkCandado;
                                        });
                                      },
                                    ),
                                    Text('Candado Manipulado'),
                                  ],
                                ),
                                SizedBox(height: 2),
                                Row(
                                  children: [
                                    Checkbox(
                                      value: _checkGolpes,
                                      onChanged: (bool? value) {
                                        setState(() {
                                          _checkGolpes = value ?? false;
                                          detalles[0].seleccionado = _checkGolpes;
                                        });
                                      },
                                    ),
                                    Text('Golpes'),
                                  ],
                                ),
                                SizedBox(height: 2),
                                Row(
                                  children: [
                                    Checkbox(
                                      value: _checkEnBuenasCondiciones,
                                      onChanged: (bool? value) {
                                        setState(() {
                                          _checkEnBuenasCondiciones = value ?? false;
                                          detalles[0].seleccionado = _checkEnBuenasCondiciones;
                                        });
                                      },
                                    ),
                                    Text('En buenas condiciones'),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: EdgeInsets.fromLTRB(16, 16, 16, 150),
                            child: MyTextfieldIcon(
                              colorLine: ColorPalette.textColor,
                              enabled: true,
                              labelStyle: TextStyle(),
                              labelText: 'Otros',
                              onTap: () {},
                              suffixIcon: null,
                              textController: inputController,
                              textStyle: TextStyle(),
                              toUpperCase: true,
                              onChanged: (value) {
                                // Acciones al cambiar el contenido del campo de texto
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: EdgeInsets.all(8.0),
                            decoration: BoxDecoration(
                              color: ColorPalette.backgroundSecondaryColor,
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 2),
                                Container(decoration: BoxDecoration(color: ColorPalette.primaryColor, borderRadius: BorderRadius.circular(10)),
                                  child: const Padding(padding: EdgeInsets.all(5),child: Text(
                                    'INTERIOR',
                                    style: TextStyle(
                                      color: ColorPalette.backgroundColor,
                                    ),
                                  ),),),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    Checkbox(
                                      value: _checkSucio,
                                      onChanged: (bool? value) {
                                        setState(() {
                                          _checkSucio = value ?? false;
                                          detalles[0].seleccionado = _checkSucio;
                                        });
                                      },
                                    ),
                                    Text('Sucio'),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Row(
                                  children: [
                                    Checkbox(
                                      value: _checkGolpeadoPorDentro,
                                      onChanged: (bool? value) {
                                        setState(() {
                                          _checkGolpeadoPorDentro = value ?? false;
                                          detalles[0].seleccionado = _checkGolpeadoPorDentro;
                                        });
                                      },
                                    ),
                                    const Text('Golpeado por dentro'),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    Checkbox(
                                      value: _checkMojado,
                                      onChanged: (bool? value) {
                                        setState(() {
                                          _checkMojado = value ?? false;
                                          detalles[0].seleccionado = _checkMojado;
                                        });
                                      },
                                    ),
                                    const Text('Mojado'),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    Checkbox(
                                      value: _checkBuenasCondiciones,
                                      onChanged: (bool? value) {
                                        setState(() {
                                          _checkBuenasCondiciones = value ?? false;
                                          detalles[0].seleccionado = _checkBuenasCondiciones;
                                        });
                                      },
                                    ),
                                    const Text('En buenas condiciones'),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: EdgeInsets.fromLTRB(16, 16, 16, 16),
                            child: MyTextfieldIcon(
                              colorLine: ColorPalette.textColor,
                              enabled: true,
                              labelStyle: TextStyle(),
                              labelText: 'Otros',
                              onTap: () {
                              },
                              suffixIcon: null,
                              textController: inputtController,
                              textStyle: TextStyle(),
                              toUpperCase: true,
                              onChanged: (value) {
                              },
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(top: 80.0), // Agrega espacio entre el campo de texto y el botón
                            child: Align(
                              alignment: Alignment.centerRight, // Alinea el contenido a la derecha
                              child: SizedBox(
                                width: 160.0,
                                child: CustomLongButton(
                                  text: 'Siguiente',
                                  onPressed: () {
                                    if(_validateAndSubmitForm()) {
                                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                        content: Text('Todos los Campos son Obligatorios, Verifica la información ingresada'),
                                        backgroundColor: Colors.red,
                                      ));
                                    }else{
                                      showDialog(
                                        context: context,
                                        barrierDismissible: false,
                                        builder: (BuildContext context) {
                                          return CustomAlertDialog(
                                            title: 'ENVIAR FORMULARIO',
                                            content: const Text(
                                                '¿Estás seguro de querer enviar el formulario?'),
                                            actions: [
                                              OutlinedButtonIVRA(
                                                text: 'CANCELAR',
                                                onPressed: () {
                                                  Navigator.of(context).pop();
                                                },
                                              ),
                                              SizedBox(width: 5.0),
                                              ElevatedButtonIVRA(
                                                text: 'ACEPTAR',
                                                onPressed: () async {
                                                  // _validateAndSubmitForm();
                                                  if (_placasController.text != "") {
                                                    try {
                                                      LoadingDialog.showLoadingDialog(context, Texts.savingData);
                                                      ContenedorController contenedorController = ContenedorController();
                                                      _almacenID.text = "3fa85f64-5717-4562-b3fc-2c963f66afa6";
                                                      String now = DateFormat('yyyy-MM-dd').format(DateTime.now());
                                                      _saveOtherDetails(inputController.text, true);
                                                      _saveOtherDetails(inputtController.text, true);
                                                      print(now);
                                                      List<ContenedorDetalle> contenedorDetalleList = [];
                                                      contenedorDetalleList.add(ContenedorDetalle("Daños", _checkDanos));
                                                      contenedorDetalleList.add(ContenedorDetalle("Candado Manipulado", _checkCandado));
                                                      contenedorDetalleList.add(ContenedorDetalle("Golpes", _checkGolpes));
                                                      contenedorDetalleList.add(ContenedorDetalle("En Buenas Condiciones", _checkEnBuenasCondiciones));
                                                      contenedorDetalleList.add(ContenedorDetalle("Sucio", _checkSucio));
                                                      contenedorDetalleList.add(ContenedorDetalle("Golpeado por Dentro", _checkGolpeadoPorDentro));
                                                      contenedorDetalleList.add(ContenedorDetalle("Mojado", _checkMojado));
                                                      contenedorDetalleList.add(ContenedorDetalle("En Buenas Condiciones", _checkBuenasCondiciones));
                                                      bool subida = await contenedorController.guardarContenedor(
                                                          _idContenedor.text,
                                                          _almacenID.text, now,
                                                          _pedidoController.text,
                                                          _candadoController.text,
                                                          _recibeController.text,
                                                          _etiquetaController.text,
                                                          _placasController.text,
                                                          contenedorDetalleList
                                                      );
                                                      LoadingDialog.hideLoadingDialog(context);
                                                      Navigator.pop(context);
                                                      if (subida) {
                                                        Navigator.push(context, MaterialPageRoute(builder: (context) => RegistroMaterial(idContenedor: _idContenedor.text),));
                                                      } else {
                                                        CustomSnackBar.showErrorSnackBar(context, "Error al guardar los datos");
                                                      }
                                                    } catch (e) {
                                                      LoadingDialog.hideLoadingDialog(context);
                                                      Navigator.pop(context);
                                                      CustomSnackBar.showErrorSnackBar(context, "Error al guardar los datos");
                                                      final connectionExceptionHandler = ConnectionExceptionHandler();
                                                      connectionExceptionHandler.handleConnectionException(context, e);
                                                    }
                                                  }
                                                },
                                              ),
                                            ],
                                          );
                                        },
                                      );
                                    }
                                  },
                                  icon: IconLibrary.iconNext,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        )
    );
  }
  bool _validateAndSubmitForm (){
    if (_pedidoController.text.isEmpty ||
        _candadoController.text.isEmpty ||
        _recibeController.text.isEmpty ||
        _etiquetaController.text.isEmpty ||
        _placasController.text.isEmpty){
      return true;
    }
    return false;
  }
  void _saveOtherDetails(String otherDetails, bool fromInputController) {
    otherDetails = otherDetails.trim();
    if (otherDetails.isNotEmpty) {
      print("Detalle ingresado: $otherDetails");
      detallesRecibir.add(ContenedorDetalle(otherDetails, true));
    }
  }
  // Función para obtener la fecha y hora formateadas
  static String _getFormattedDate() {
    String now = DateFormat('dd MMM yyyy').format(DateTime.now());
    return now;
  }
  Widget myContainer(TextEditingController textEditingController, String label, double width, IconData icon, Function()? onTap, bool enable){
    return Container(
        width: width,
        height: 50.0,
        padding: const EdgeInsets.all(8.0),
        decoration: BoxDecoration(
          color: Colors.black12,
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: ColorPalette.primaryColor, fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: width/3*1.8,
              child:
              MyTextfieldIcon(
                textController: textEditingController,
                labelText: "",
                suffixIcon: Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: Icon(icon, color: ColorPalette.primaryColor, size: 25),
                ),
                textStyle: const TextStyle(fontSize: 14),
                colorLine: ColorPalette.primaryColor,
                enabled: enable, toUpperCase: enable, onTap: onTap,
              ),
            ),
          ],
        ),
      );
  }

}
