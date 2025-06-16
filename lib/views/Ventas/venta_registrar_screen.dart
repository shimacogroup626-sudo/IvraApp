//Clase para crear usuario
//Fabrizio Moreno Mejia y Juan Pablo Neri
//Fecha de creación: 12/12/2023
//Contacto: fabriziomm2001@gmail.com

import 'dart:io';
import 'package:expandable/expandable.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:ivra_app/controllers/ProductosController/producto_precio_controller.dart';
import 'package:ivra_app/controllers/VentasController/crear_compra_controller.dart';
import 'package:ivra_app/controllers/VentasController/datos_controller.dart';
import 'package:ivra_app/controllers/VentasController/vendedorIDController.dart';
import 'package:ivra_app/models/PermisosModels/permiso.dart';
import 'package:ivra_app/models/ProductosModels/producto_precio_models.dart';
import 'package:ivra_app/models/VentasModels/CompraDetail.dart';
import 'package:ivra_app/models/VentasModels/cliente_pedido_models.dart';
import 'package:ivra_app/utils/color_palette.dart';
import 'package:ivra_app/utils/icon_library.dart';
import 'package:ivra_app/widgets/MyShowDialog.dart';
import 'package:ivra_app/widgets/autocomplete_decoration.dart';
import 'package:ivra_app/widgets/customSnackBar.dart';
import 'package:ivra_app/widgets/handleException.dart';
import 'package:ivra_app/widgets/loadingDialog.dart';
import 'package:ivra_app/widgets/myTextFormField_widwets.dart';
import 'package:ivra_app/widgets/my_button_decoration.dart';
import 'package:ivra_app/widgets/my_textfieldicon.dart';
import 'package:money_formatter/money_formatter.dart';
import 'package:pdf/pdf.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

import '../../controllers/ProductosController/almacenProductoController.dart';
import '../../models/ProductosModels/almacenProducto.dart';
import '../../models/ProductosModels/producto.dart';
import '../../models/VentasModels/crear_compra_models.dart';
import '../../models/VentasModels/pedidos.dart';
import '../../utils/texts.dart';
import '../../widgets/ElevatedButton.dart';
import '../../widgets/MySwipeTileCard.dart';
import '../../widgets/appBar_decoration.dart';
import '../../widgets/constants.dart';
import '../../widgets/customAlertDialog.dart';
import '../../widgets/customExpandable.dart';
import '../../widgets/dropdown_decoration.dart';
import '../../widgets/outlinedButton.dart';
import 'package:pdf/widgets.dart' as pw;

class VentaRegistrarScreen extends StatefulWidget {
  String usuario;
  String vendedorID;
  String usuarioID;
  List<Producto> listProducto = [];
  List<String> listProductoString = [];
  List<ClientePedido> listClientePedido = [];
  List<String> listClientePedidoString = [];
  VentaRegistrarScreen({Key? key,
    required this.usuario,
    required this.vendedorID,
    required this.usuarioID,
    required this.listProducto,
    required this.listProductoString,
    required this.listClientePedido,
    required this.listClientePedidoString,
  }) : super(key:key);
  @override
  _VentaRegistrarScreen createState() => _VentaRegistrarScreen();
}

class _VentaRegistrarScreen extends State<VentaRegistrarScreen> {
  final TextEditingController _direccionEntrega = TextEditingController();
  final TextEditingController _razonSocController = TextEditingController();
  final TextEditingController _observaciones = TextEditingController();
  final TextEditingController _observaciones1 = TextEditingController();
  final TextEditingController _diasDeCredito = TextEditingController();
  final TextEditingController _vendedorController = TextEditingController();
  final TextEditingController _fechaEntregaController = TextEditingController();
  final TextEditingController _precioController = TextEditingController();
  final TextEditingController _cantidadController = TextEditingController();
  final TextEditingController _productoController = TextEditingController();

  List<String> listPrecioProductoString = [];
  List<String> listClientePedidoString = [];
  List<String> listAlmacenProductoString = [];
  List<String> listProductoString = [];

  List<ClientePedido> listClientePedido = [];
  List<PrecioProducto> listPrecioproducto = [];
  List<AlmacenProducto> listAlmacenProducto = [];
  List<Producto> listProducto = [];

  DateTime selected = DateTime.now();

  String nombreCliente = "", nombreProducto = "", idCliente = "", devAlmacen = "";
  double existenciasTotales = 0.0, width = 0, height = 0, importe = 0;
  bool pedidoEnable = false;
  int  precioProducto    = 0, cantidadProductos = 0, importeCantidad   = 0, diasCredito = 0;

  //final TextEditingController _areaController = TextEditingController();
  List<String> TipoCambio = ["PESOS - MXN"];
  List<Permiso> listPermiso = [];
  List<bool> permisosSwitch = [];
  bool postResult = false;

  //final TextEditingController _areaController = TextEditingController();
  List<String> listFormaDePago = ["01 EFECTIVO", "02 CHEQUE NOMINATIVO", "03 TRANSFERENCIA ELECTRÓNICA DE FONDOS",
    "99 POR DEFINIR"];
  List<String> listTipoPedido = ["ENVIAR", "R2", "R1", "R3", "C1", "M5 R1", "M5 R2",
    "M5 R3", "M5 ENVIAR", "OTROS"];
  List<String> listFacturar = [""];
  List<String> listTipoDocumento = ["NOTA CONTADO", "FACTURA CREDITO", "FACTURA CONTADO",
    "NOTA CREDITO", "MUESTRAS SIN COSTO"];
  List<CompraDetail> listCompraDetail = [];
  List<Pedidos> listPedidos = [];
  List<String> listPedidosString = [];
  List<CrearCompra> listCrearCompra = [];

  double subTotal = 0.0;
  double? cantidad;
  String idPructoAlmacen = "07D217D8-36AB-4908-94C9-AF10A756E68A";
  String selectedItemTipoPedido = "", selectedItemFormaDePago = "", selectedTipomoneda = "";
  String selectedTipoDocumento = "", idUsuario = "", vendedorID = "", nombreUsuario = "";
  Producto? productoEncontrado;
  Pedidos? infoPedido;
  CrearCompra? detailFinded;

  MoneyFormatter fmfImporte = MoneyFormatter(amount: 0.00);

  int facturar = 0;
  String fecha = "";
  Map< String , String > formaDePago = {
    "01": "01 EFECTIVO",
    "02": "02 CHEQUE NOMINATIVO",
    "03": "03 TRANSFERENCIA ELECTRÓNICA DE FONDOS",
    "99": "99 POR DEFINIR"
  };
  @override
  void initState() {
    super.initState();
    _fechaEntregaController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
    idUsuario = widget.usuarioID;
    vendedorID = widget.vendedorID;
    nombreUsuario = widget.usuario;
    listProducto = widget.listProducto;
    listProductoString = widget.listProductoString;
    listClientePedido = widget.listClientePedido;
    listClientePedidoString = widget.listClientePedidoString;
    setNombreCompletoUsuario();
    selectedItemFormaDePago = listFormaDePago.first;
    selectedItemTipoPedido = listTipoPedido.first;
    selectedTipomoneda = TipoCambio.first;
    selectedTipoDocumento = listTipoDocumento.first;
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
  // // se tiene que crear modelo y tal vez un cpntroller de os datos obtenidos
  @override
  Widget build(BuildContext context) {
    width = MediaQuery.of(context).size.width;
    height = MediaQuery.of(context).size.height;
    _observaciones1.text = "1.0";
    fecha = "${selected.year}-${selected.month.toString().padLeft(
        2, '0')}-${selected.day.toString().padLeft(2, '0')}";
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    return Scaffold(
        appBar: myAppBar("Nuevo pedido", null, context),
        body: WillPopScope(
            onWillPop: () async {
              bool confirmacion = await _mostrarDialogoDeConfirmacion(context,() {
                Navigator.of(context).pop(true);
              });
              return confirmacion;
            },
            child: SingleChildScrollView(padding: const EdgeInsets.all(10.0),
                child: Column(
                  children: [
                    expandableDatosCliente(),
                    const SizedBox(height: 10.0),
                    expandableInformacionDocumento(),
                    const SizedBox(height: 10,),
                    tablaProductos(),
                    const SizedBox(height: 10,),
                    Row(mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        MyButton(text: "Vista previa  ", padding: 15, margin: 5,
                          borderRadius: 10, colorText: ColorPalette.backgroundColor,
                          colorButton: ColorPalette.primaryColor,
                          suffixIcon: const Icon(
                            IconLibrary.iconFile, color: ColorPalette.backgroundColor,),
                          prefixIcon: null,
                          onTap: () async {
                            myShowDialog(alertDialogConfirmar("Generar Vista Previa",
                                    () async {
                                  if(nombreCliente == ""){
                                    CustomSnackBar.showErrorSnackBar(
                                        context, 'Ingrese los datos del cliente para continuar');
                                  } else if(_fechaEntregaController.text == "" ){
                                    CustomSnackBar.showErrorSnackBar(
                                        context, 'Ingrese una fecha de entrega para continuar');
                                  } else if( importe <= 0 ){
                                    CustomSnackBar.showErrorSnackBar(context, 'Por favor ingrese un  producto');
                                  } else {
                                    LoadingDialog.showLoadingDialog(context, Texts.generatingReport);
                                    await Permission.storage.request().isGranted;
                                    await generarReporte(context);
                                    LoadingDialog.hideLoadingDialog(context);
                                    Navigator.pop(context);
                                  }
                                }), context);
                          },
                        ),
                        MyButton(text: "Guardar  ", padding: 15, margin: 5,
                          borderRadius: 10, colorText: ColorPalette.backgroundColor,
                          colorButton: ColorPalette.primaryColor,
                          suffixIcon: const Icon(
                            IconLibrary.iconSave, color: ColorPalette.backgroundColor,),
                          prefixIcon: null,
                          onTap: () async {
                            myShowDialog(alertDialogConfirmar("Guardar Pedido", () async {
                              print(nombreCliente);
                              if(nombreCliente == ""){
                                CustomSnackBar.showErrorSnackBar(
                                    context, 'Ingrese los datos del cliente para continuar');
                              } else if(_fechaEntregaController.text == "" ){
                                CustomSnackBar.showErrorSnackBar(
                                    context, 'Ingrese una fecha de entrega para continuar');
                              } else if( importe <= 0 ){
                                CustomSnackBar.showErrorSnackBar(context, 'Por favor ingrese un  producto');
                              } else {
                                try{
                                  LoadingDialog.showLoadingDialog(context, Texts.savingData);
                                  String fechaActual = getCurrentDate();
                                  String cajaID = "", razonCadenaID = "", valorSat = "";

                                  DatosProvider datosProvider = DatosProvider();
                                  VendedorIDProvider vendedorProvider = VendedorIDProvider();
                                  cajaID = await datosProvider.getCajaID();
                                  vendedorID = await vendedorProvider.getVendedorID(idUsuario);
                                  valorSat = selectedItemFormaDePago.substring(0,2);
                                  razonCadenaID = await datosProvider.getRazonCadena(idCliente,
                                      _razonSocController.text);
                                  if(cajaID != "" && vendedorID != "" && valorSat != "" && razonCadenaID != "") {
                                    CrearCompra crearCompra = CrearCompra(
                                        empresaId: "11FF120F-942F-4F1B-87E6-7C7AD3D7AFB0",
                                        documentoId: "13",
                                        etapa: "1",
                                        fechaRegistro: fechaActual,
                                        clienteId: idCliente,
                                        clienteNombre: nombreCliente,
                                        vendedorId: vendedorID,
                                        direccionEntrega: _direccionEntrega.text,
                                        total: importe.toString(),
                                        usuarioId: idUsuario,
                                        tipoDocumento: selectedTipoDocumento,
                                        tipoPedido: selectedItemTipoPedido,
                                        observaciones: _observaciones.text,
                                        fechaEntrega: _fechaEntregaController.text,
                                        almacenId: "EC3A0FE5-17B4-4005-9FAB-77C595AA690D",
                                        cajaId: cajaID,
                                        monedaId: "592D80DC-D635-4728-BFE2-222C8DA70712",
                                        razonCadenaId: razonCadenaID,
                                        piezas: facturar == 1 ? "2000"
                                            : facturar == 2 ? "3000" : "0",
                                        valorSat: valorSat, super2: 1,
                                        diasCredito: diasCredito
                                    );

                                    CrearCompraProvider crearCompraProvider = CrearCompraProvider();
                                    bool postCompra = await crearCompraProvider.postCrearCompra(crearCompra);

                                    if (postCompra) {
                                      bool compraDetail = false;
                                      String comprasID = "", numero = "";
                                      comprasID = await datosProvider.getComprasID(vendedorID, idCliente);
                                      for (int i = 0; i < listCompraDetail.length; i++) {
                                        listCompraDetail[i].renglon = i + 1;
                                        listCompraDetail[i].comprasId = comprasID;

                                        compraDetail = await crearCompraProvider.postCrearCompraDetails(listCompraDetail[i]);
                                        if (!compraDetail) {
                                          break;
                                        }
                                      }
                                      if (compraDetail) {
                                        numero = await datosProvider.getNumero(comprasID);
                                        LoadingDialog.hideLoadingDialog(context);
                                        myShowDialog(alertDialogNotificar("Pedido creado correctamente", numero), context);
                                      } else {
                                        LoadingDialog.hideLoadingDialog(context);
                                        CustomSnackBar.showErrorSnackBar(context, Texts.errorSavingRoute);
                                      }
                                    } else {
                                      LoadingDialog.hideLoadingDialog(context);
                                      CustomSnackBar.showErrorSnackBar(context, Texts.errorSavingRoute);
                                    }
                                  } else {
                                    LoadingDialog.hideLoadingDialog(context);
                                    CustomSnackBar.showErrorSnackBar(context, Texts.errorSavingRoute);
                                  }
                                }catch(e){
                                  Navigator.pop(context);
                                  LoadingDialog.hideLoadingDialog(context);
                                  CustomSnackBar.showErrorSnackBar(context, Texts.errorSavingRoute);
                                  final connectionExceptionHandler = ConnectionExceptionHandler();
                                  connectionExceptionHandler.handleConnectionException(context, e);
                                }
                              }
                            }), context);
                          },
                        ),
                      ],
                    ),
                  ],
                )
            )));
  }
  Widget expandableDatosCliente(){
    return MyExpandable(isExpanded: true, header: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Row(
          children: [
            SizedBox(width: 10,),
            SizedBox(width: width - 100, child: const Row(
              children: [
                Flexible(child: Text('INFORMACIÓN DEL CLIENTE', style:
                TextStyle(
                  color: ColorPalette.primaryColor, fontSize: 16.0,
                  fontWeight: FontWeight.bold,),),),
              ],))

          ],)),
      expanded: Padding(
        padding: const EdgeInsets.only(left: 10, bottom: 10, right: 10),
        child: Column(mainAxisSize: MainAxisSize.max,
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(children: [
                  Text("SERIE: "),
                  Text("K", style: TextStyle(
                      color: ColorPalette.redColor),)
                ],),
                Text(fecha)
              ],),
            MyAutocomplete(
                labelText: "Cliente",
                labelStyle: const TextStyle(color: ColorPalette.primaryColor),
                dropdownItems: listClientePedidoString,
                colorLine: ColorPalette.secondaryColor,
                suffixIcon: const Icon(IconLibrary.iconPerson,
                  color: ColorPalette.primaryColor,),
                textStyle: const TextStyle(color: ColorPalette.textColor),
                onValueChanged:
                    (String? value) {
                  nombreCliente = value ?? "";
                  ClientePedido? clienteEncontrado = listClientePedido.firstWhere(
                          (asistente) =>
                      asistente.nombre == nombreCliente);
                  if (clienteEncontrado != null) {
                    _razonSocController.text = clienteEncontrado.razonSocial;
                    _direccionEntrega.text = clienteEncontrado.direccion?? "";
                    idCliente = clienteEncontrado.clienteID;
                    diasCredito = clienteEncontrado.diasCredito;
                    _diasDeCredito.text = diasCredito.toString();
                    print(clienteEncontrado.formaDePago2);
                    String? formaDePagoNumerica = clienteEncontrado.formaDePago2;
                    if( formaDePagoNumerica != null && formaDePago.containsKey(formaDePagoNumerica)){
                      String formaDePagoCompleta = formaDePago[formaDePagoNumerica]!;
                      selectedItemFormaDePago = formaDePagoCompleta;
                    }else{
                      selectedItemFormaDePago = "99 POR DEFINIR";
                    }
                    setState(() {});
                  } else {
                    _razonSocController.text = "";
                    _direccionEntrega.text = "";
                    setState(() {});
                  }
                },
                onValueChange: (String? value) {
                  if (value == null || value.isEmpty) {
                    _razonSocController.text = "";
                    _direccionEntrega.text = "";
                  }
                },
                toUppercase: true
            ),
            const SizedBox(height: 16.0),
            MyTextfieldIcon(labelText: "Facturar",
              textController: _razonSocController,
              suffixIcon: const Icon(IconLibrary.iconDocument,
                  color: ColorPalette.primaryColor),
              textStyle: const TextStyle(color: ColorPalette.textColor),
              colorLine: ColorPalette.secondaryColor,
              enabled: false,
              labelStyle: const TextStyle(color: ColorPalette.primaryColor),
              toUpperCase: true,
            ),
            const SizedBox(height: 16.0),
            MyTextfieldIcon(
              labelText: "Dirección de entrega",
              textController: _direccionEntrega,
              colorLine: ColorPalette.primaryColor,
              enabled: false,
              toUpperCase: false,
              suffixIcon: const Icon(
                IconLibrary.iconMap,
                color: ColorPalette.primaryColor,),
              labelStyle: const TextStyle(
                  color: ColorPalette.primaryColor),
              colorLineBase: ColorPalette
                  .secondaryColor,
            ),
            const SizedBox(height: 16.0),
            MyTextfieldIcon(
              labelText: "Observaciones",
              textController: _observaciones,
              colorLine: ColorPalette.primaryColor,
              enabled: true,
              toUpperCase: false,
              suffixIcon: const Icon(
                IconLibrary.iconCheck,
                color: ColorPalette.primaryColor,),
              labelStyle: const TextStyle(
                  color: ColorPalette.primaryColor),
              formatting: false,
              colorLineBase: ColorPalette.secondaryColor,
            ),
          ],
        ),
      ),
      backgroundColor: ColorPalette.backgroundSecondaryColor,
      theme: const ExpandableThemeData(
        iconColor: ColorPalette.primaryColor, // Cambia el color del icono aquí
      ),
    );
  }
  Widget expandableInformacionDocumento(){
    return MyExpandable(header: Padding(padding: const EdgeInsets.symmetric(horizontal: 10,
        vertical: 10),
        child: Row(children: [
          const SizedBox(width: 10,),
          SizedBox(width: width - 100, child: const Row(
            children: [
              Flexible(child: Text('INFORMACIÓN GENERAL DEL DOCUMENTO',
                style: TextStyle(color: ColorPalette.primaryColor,
                  fontSize: 18.0, fontWeight: FontWeight.bold,),),),
            ],))
        ],)),
      expanded: Padding(padding: const EdgeInsets.only(
          left: 10, bottom: 10, right: 10),
        child: Column(
          mainAxisSize: MainAxisSize.max,
          children: [
            MyTextfieldIcon(
              labelText: "Vendedor",
              textController: _vendedorController,
              colorLine: ColorPalette.primaryColor,
              enabled: false,
              toUpperCase: false,
              suffixIcon: const Icon(
                IconLibrary.iconPerson,
                color: ColorPalette.primaryColor,),
              labelStyle: const TextStyle(
                  color: ColorPalette.primaryColor),
              colorLineBase: ColorPalette
                  .secondaryColor,
              formatting: false,
            ),
            const SizedBox(height: 10.0),
            MyTextfieldIcon(
              labelText: "Fecha de entrega",
              textController: _fechaEntregaController,
              colorLine: ColorPalette.primaryColor,
              enabled: false,
              toUpperCase: false,
              suffixIcon: const Icon(
                IconLibrary.iconCalendar,
                color: ColorPalette.primaryColor,),
              labelStyle: const TextStyle(
                  color: ColorPalette.primaryColor),
              colorLineBase: ColorPalette
                  .secondaryColor,
              formatting: false,
              onTap: () async {
                final DateTime? selectedDate = await
                showDatePicker(context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(1999, 1, 1),
                    lastDate: DateTime(2099, 12, 31));
                if (selectedDate != null) {
                  String formattedDate = DateFormat('yyyy-MM-dd')
                      .format(selectedDate);
                  _fechaEntregaController.text = formattedDate;
                }
              },

            ),
            const SizedBox(height: 10.0),
            const Row(children: [
              Text("Forma de pago", style: (TextStyle(
                  color: ColorPalette.primaryColor)),),
            ],),
            MyDropdown(
                dropdownItems: listFormaDePago,
                suffixIcon: const Icon(
                    IconLibrary.iconDpay,
                    color: ColorPalette.primaryColor),
                textStyle: const TextStyle(
                    color: ColorPalette.textColor),
                selectedItem: selectedItemFormaDePago,
                //  "POR DEFINIR",
                onPressed: (newValue) {
                  print(
                      'New value selected: $newValue');
                  setState(() {
                    selectedItemFormaDePago = newValue!;
                  });
                }
            ),
            MyTextfieldIcon(
              labelText: "Días de credito",
              textController: _diasDeCredito,
              colorLine: ColorPalette.primaryColor,
              enabled: false,
              toUpperCase: false,
              suffixIcon: const Icon(
                IconLibrary.IconDateRange,
                color: ColorPalette.primaryColor,),
              labelStyle: const TextStyle(
                  color: ColorPalette.primaryColor),
              formatting: false,
              colorLineBase: ColorPalette.secondaryColor,
            ),
            const SizedBox(height: 10.0),
            const Row(children: [
              Text("Tipo de pedido", style: (TextStyle(
                  color: ColorPalette.primaryColor)),),
            ],),
            MyDropdown(
                dropdownItems: listTipoPedido,
                suffixIcon: const Icon(
                    IconLibrary.IconShiping,
                    color: ColorPalette.primaryColor),
                textStyle: const TextStyle(
                    color: ColorPalette.textColor),
                selectedItem: selectedItemTipoPedido,
                onPressed: (newValue) {
                  print('New value selected: $newValue');
                  setState(() {
                    selectedItemTipoPedido = newValue!;
                  });
                }
            ),
            const SizedBox(height: 10.0),
            const Row(children: [
              Text("Tipo de moneda", style: (TextStyle(
                  color: ColorPalette.primaryColor)),),
            ],),
            MyDropdown(
                dropdownItems: TipoCambio,
                suffixIcon:
                const Icon(
                    IconLibrary.iconPayment,
                    color: ColorPalette.primaryColor),
                textStyle:
                const TextStyle(
                    color: ColorPalette.textColor),
                selectedItem: selectedTipomoneda,
                onPressed: (newValue) {
                  print(
                      'New value selected: $newValue');
                  setState(() {
                    selectedTipomoneda = newValue!;
                  }); // <= => selectedItem = newValue!;
                }),
            const Row(children: [
              Text("Tipo de documento",
                style: (TextStyle(color: ColorPalette
                    .primaryColor)),),
            ],),
            MyDropdown(dropdownItems: listTipoDocumento,
                suffixIcon: const Icon(
                    IconLibrary.iconPointSale,
                    color: ColorPalette.primaryColor),
                textStyle: const TextStyle(
                    color: ColorPalette.textColor),
                selectedItem: selectedTipoDocumento,
                onPressed: (newValue) {
                  print( 'New value selected: $newValue');
                  setState(() {
                    selectedTipoDocumento = newValue!;
                  });
                }),
            if(selectedTipoDocumento == "FACTURA CONTADO")...[
              Text("FACTURAS MENORES A:"),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                myRadioButton(" \$2,000", 1),
                myRadioButton(" \$5,000", 2),
                myRadioButton(" COMPLETA", 3),
              ],)
            ]
          ],
        ),
      ),
      backgroundColor: ColorPalette.backgroundSecondaryColor,
      theme: const ExpandableThemeData(
        iconColor: ColorPalette.secondaryColor, // Cambia el color del icono aquí.
      ),
    );
  }
  Widget tablaProductos(){
    return Column(children: [
      Container(decoration: const BoxDecoration(
            borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
            color: ColorPalette.primaryColor),
        padding: const EdgeInsets.all(14.0),
        child: Center(
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox(),
              SizedBox(width: width / 3 * 2,
                child: const Text('PRODUCTOS AGREGADOS AL PEDIDO', textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold,),
                ),),
              GestureDetector(
                child: const Icon(IconLibrary.iconAdd,
                  color: ColorPalette.backgroundColor,),
                onTap: () async {
                  return showDialog(context: context, barrierDismissible: false,
                      builder: (BuildContext context) {
                        return StatefulBuilder(
                            builder: (BuildContext context, StateSetter setState1) {
                              return ScaffoldMessenger(
                                  child: Builder(
                                    builder: (
                                        context) => Scaffold(
                                        backgroundColor: Colors.transparent,
                                        body: alertDialogAgregarProducto(setState1,context)
                                    ),
                                  )
                              );
                            }
                        );
                      });
                },
              )
            ],
          ),
        ),
      ),
      Container(
        width: width, decoration: const BoxDecoration(borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(10)), color: ColorPalette.backgroundSecondaryColor),
        child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(height: 250,child: SingleChildScrollView(
              child: Column( // Usa otra Column para organizar los swipeCards
                children: [
                  for (int i = 0; i < listCompraDetail.length; i++) ...[
                    swipeCard(listCompraDetail[i]),
                  ],
                ],),
            ),),
            Container(decoration: const BoxDecoration(color: ColorPalette.primaryColor,
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(10)),),
              padding: const EdgeInsets.all(15.0),
              child: Column( // Usa otra Column para organizar los swipeCards
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      const SizedBox(width: 5),
                      Text('Productos :', style:  TextStyle(
                            color: listCompraDetail.isNotEmpty ? ColorPalette.greenColor
                                : ColorPalette.backgroundColor,fontSize: 13),),
                      const SizedBox(width: 2,),
                      Text('${listCompraDetail.length}',
                        style: TextStyle(color: listCompraDetail.isNotEmpty ? ColorPalette.greenColor
                                : ColorPalette.backgroundColor,fontSize: 13),),
                      const SizedBox(width: 40),
                      Text('Importe :', style: TextStyle(color: importe == 0 ? ColorPalette.backgroundColor
                                : ColorPalette.greenColor, fontSize: 13),),
                      const SizedBox(width: 2,),
                      SizedBox(width: width/4-15,child: Text(fmfImporte.output.symbolOnLeft, style: TextStyle(
                          color: importe == 0 ? ColorPalette.backgroundColor : ColorPalette.greenColor
                          ,fontSize: 13),),)
                    ],
                  ),
                ],),),
          ],),
      ),
    ],);
  }
  Widget myRadioButton(String text, int value){
    return RadioMenuButton(value: value, groupValue: facturar,
      onChanged: (value){facturar = value!;
      setState(() {});
      },
      style: ButtonStyle(textStyle: MaterialStateProperty.resolveWith((states) {
        if(states.contains(MaterialState.pressed)){
          return const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: ColorPalette.primaryColor);
        }else{
          return const TextStyle(fontSize: 15, fontWeight: FontWeight.bold);
        }
      })), child: Text(text),);
  }
  Widget swipeCard(CompraDetail compraDetail) {
    return MySwipeTileCard(colorBasico: ColorPalette.backgroundColor,
        colorFondo: ColorPalette.backgroundColor, radius: 10,
        horizontalPadding: 5, verticalPadding: 5,
        blur: 1, opacity: 0.35, offset: 1,
        containerB:
        Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(children: [
                  Text("MATERIAL: ", style: TextStyle(color: ColorPalette.primaryColor,
                      fontSize: 15, fontWeight: FontWeight.bold
                  ),),
                ]),
                const SizedBox(height: 5,),
                SizedBox(width: width/3*2.5-30,// height: MediaQuery.of(context).size.width/ 4*3 -20
                  child: Text(compraDetail.nombreProducto,),
                ),
                const SizedBox( height: 5,),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(crossAxisAlignment: CrossAxisAlignment.start,children: [
                      const Text("CÓDIGO: ", style: TextStyle(
                          color: ColorPalette.primaryColor, fontSize: 15,
                          fontWeight: FontWeight.bold),),
                      Text(compraDetail.codigo,),
                    ],),
                    Column(crossAxisAlignment: CrossAxisAlignment.start,children: [
                      const Text("CANTIDAD: ", style: TextStyle(
                          color: ColorPalette.primaryColor, fontWeight: FontWeight.bold),),
                      Text(compraDetail.cantidad.toString(),),
                    ],),
                    Column(crossAxisAlignment: CrossAxisAlignment.start,children: [
                      const Text("PRECIO: ", style: TextStyle(
                          color: ColorPalette.primaryColor, fontWeight: FontWeight.bold),),
                      Text(compraDetail.precio.toString(),)
                    ],)
                  ],),
              ],),
        ),
        onTapLR: () async {
          await myShowDialog(alertDialogConfirmar("Editar producto", () async {
            LoadingDialog.showLoadingDialog(context, Texts.loadingData);
            nombreProducto = compraDetail.nombreProducto;
            productoEncontrado =  listProducto.firstWhere(
                    (element) => element.nombre == nombreProducto);
            await getAlmacenProducto(compraDetail.productoID);
            await getPrecioProducto(compraDetail.productoID);
            pedidoEnable = true;
            _precioController.text = compraDetail.precio.toString();
            _cantidadController.text = compraDetail.cantidad.toString();
            calcularSubtotal();
            LoadingDialog.hideLoadingDialog(context);
            return showDialog(context: context, barrierDismissible: false,
                builder: (BuildContext context) {
                  return StatefulBuilder(
                      builder: (BuildContext context, StateSetter setState1) {
                        return ScaffoldMessenger(
                            child: Builder(
                              builder: (context) => Scaffold(
                                  backgroundColor: Colors.transparent,
                                  body: alertDialogEditarProducto(setState1,context, compraDetail)
                              ),
                            )
                        );
                      }
                  );
                });
          }), context);
        },
        onTapRL: () {
          myShowDialog(alertDialogConfirmar("Eliminar producto", (){
            listCompraDetail.remove(compraDetail);
            calcularImporte();
            setState(() {});
            Navigator.pop(context);
          }), context);
        },
        containerRL: const Row(children: [
          Icon(IconLibrary.iconDelete, color: ColorPalette.textColor,)
        ],),
        containerLR: const Row(children: [
          Icon(IconLibrary.iconEdit, color: ColorPalette.textColor,)
        ],));
  }
  //metodo para calcular el subtotal en agregar producto
  Future<void> calcularSubtotal() async {
    if (_cantidadController.text.isNotEmpty &&
        _precioController.text.isNotEmpty) {
      double cantidad = double.parse(_cantidadController.text);
      double precio = double.parse(_precioController.text);
      if (cantidad != 0 && precio != 0) {
        subTotal = cantidad * precio;
        // setState(() {});
      }
    }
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
  void calcularImporte(){
      importe = 0;
      if(listCompraDetail.isNotEmpty){
        for(var x in listCompraDetail){
          importe = importe + ( x.cantidad * x.precio );
        }
      }
      fmfImporte = MoneyFormatter(amount: importe);
      setState(() {

      });
    }
  // recorrido
  Widget alertDialogAgregarProducto(StateSetter setState1, BuildContext context,) {
    return CustomAlertDialog(title: 'Agregar Producto',
      content: Padding(padding: const EdgeInsets.all(1),
        child: Form(autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            children: [
              const SizedBox(height: 5,),
              MyAutocomplete(
                  labelText: "Producto",
                  text: nombreProducto,
                  labelStyle: const TextStyle(color: ColorPalette.primaryColor),
                  dropdownItems: listProductoString,
                  colorLine: ColorPalette.primaryColor,
                  suffixIcon: const Icon(IconLibrary.iconCategories, color: ColorPalette.primaryColor,),
                  textStyle: const TextStyle(color: ColorPalette.textColor),
                  onValueChanged: (String? value) async {
                    nombreProducto = value ?? "";
                    ///----------------------------------------------------------
                    productoEncontrado = listProducto.firstWhere(
                            (element) => element.nombre == nombreProducto);
                    if (productoEncontrado != null) {
                      LoadingDialog.showLoadingDialog(context, Texts.loadingData);
                      _productoController.text = productoEncontrado!.nombre;//
                      String productoID = productoEncontrado!.productoID;
                      print('OBTIENE IDPRODUCTO ${productoID}');
                      await getAlmacenProducto(productoID);
                      await getPrecioProducto(productoID);

                      if(listAlmacenProducto.isNotEmpty){
                        double existenciasTotales = listAlmacenProducto.fold(0.0,(total, almacenProducto) => (total + almacenProducto.existencia ?? 0.0));
                        this.existenciasTotales = existenciasTotales;
                        _precioController.text = listPrecioproducto.first.precio.toString();
                        pedidoEnable = true;

                        setState1(() {});
                        LoadingDialog.hideLoadingDialog(context);
                      }else{
                        LoadingDialog.hideLoadingDialog(context);
                        nombreProducto = "";
                        setState1(() {});
                        CustomSnackBar.showWarningSnackBar(context, "No hay existencias");
                      }
                    } else {
                      LoadingDialog.hideLoadingDialog(context);
                      CustomSnackBar.showWarningSnackBar(context, "Producto invalido");
                    }
                  },
                  onValueChange: (String? value) {},
                  toUppercase: true),

              const SizedBox(height: 30),
              // Row para el llamado de datos
              if(listAlmacenProducto.isNotEmpty)...[
                Container(
                  decoration: BoxDecoration(color: ColorPalette.primaryColor,
                      borderRadius: BorderRadius.circular(5)),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Text('Almacén', style: TextStyle(color: ColorPalette.backgroundColor),),
                      Text('  |', style: TextStyle(color: ColorPalette.backgroundColor),),
                      Text('Existencia', style: TextStyle(color: ColorPalette.backgroundColor),)
                    ],),),

                const SizedBox(height: 5,),
                Container(height: 150,
                    decoration: BoxDecoration(color: ColorPalette.backgroundSecondaryColor,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: ColorPalette.primaryColor, width: 1.5)),
                    child: SingleChildScrollView(child: Column(children: [
                      for(int i = 0; i < listAlmacenProducto.length; i++)...[
                        Padding(padding: const EdgeInsets.symmetric(horizontal: 10),
                            child:
                            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(child: SizedBox(width: width / 2 - 120,
                                  child: Text(listAlmacenProducto[i].almacen,
                                    style: const TextStyle(color: ColorPalette.primaryColor),),)),
                                Text(listAlmacenProducto[i].existencia.toString(),
                                  style: const TextStyle(color: ColorPalette.primaryColor),
                                ),
                              ],
                            )
                        ),
                      ]
                    ],),)
                ),
              ],
              const SizedBox(height: 10,),
              MyTextFormField(
                labelText: 'Cantidad ',
                labelStyle: const TextStyle(fontSize: 15, color: ColorPalette.primaryColor),
                textController: _cantidadController,
                suffixIcon: const Icon(IconLibrary.icondensity, color: ColorPalette.primaryColor),
                colorLine: ColorPalette.primaryColor,enabled: pedidoEnable,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                toUpperCase: false,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Ingrese una cantidad";
                  }
                  cantidad = double.tryParse(value);
                  if (cantidad == null || cantidad! < 0) {
                    return 'Sin existencia';
                  }
                  if (cantidad! > existenciasTotales) {
                    return 'Cantidad supera existencias';
                  }
                  return null;
                },
                onChanged: (String ? value){
                  calcularSubtotal();
                  setState1((){});
                },
              ),
              const SizedBox(height: 10,),
              MyTextfieldIcon(labelText: 'Precio ',
                labelStyle: const TextStyle(
                    fontSize: 15, color: ColorPalette.primaryColor),
                textController: _precioController,colorLine: ColorPalette.primaryColor,
                suffixIcon: const Icon(IconLibrary.iconPayment, color: ColorPalette.primaryColor,),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                enabled: pedidoEnable, toUpperCase: false,
                onChanged: (String ? value){
                  calcularSubtotal();
                  setState1((){});
                },
              ),
              const SizedBox(height: 30,),
              Container(decoration: BoxDecoration(color: ColorPalette.primaryColor,
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: ColorPalette.backgroundColor, width: 1.5)
                ),
                child:
                Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      const Text('Subtotal:  \$',
                        style: TextStyle(fontSize: 17, color: ColorPalette.backgroundColor,),),
                      Text(subTotal.toStringAsFixed(2), style: const TextStyle(color: ColorPalette.greenColor),),
                    ]),),
            ],
          ),
        ),
      ),
      actions: [
        OutlinedButtonIVRA(text: Texts.cancel,
            onPressed: () {
              Navigator.pop(context);
              _precioController.clear();_cantidadController.clear();
              subTotal = 0.0;listAlmacenProducto.clear();
              nombreProducto = "";pedidoEnable = false;
            }),
        ElevatedButtonIVRA(text: Texts.accept,
          onPressed: () {
            if (productoEncontrado == null){
              CustomSnackBar.showInfoSnackBar(context, "Introduzca un producto valido");
            }else if(_precioController.text == "" || _cantidadController.text == ""){
              CustomSnackBar.showInfoSnackBar(context, "Completa los campos para continuar");
            } else if (cantidad == null) {
              CustomSnackBar.showInfoSnackBar(context, "Fuera de linea");
            } else if (existenciasTotales < 0 ){
              CustomSnackBar.showInfoSnackBar(context, 'Sin existencias');
            } else if (cantidad! > existenciasTotales ){
              CustomSnackBar.showInfoSnackBar(context, "Excede existencias");
            } else {
              listCompraDetail.add(CompraDetail(
                  comprasId: "",
                  codigo: productoEncontrado!.codigo,
                  productoID: productoEncontrado!.productoID,
                  nombreProducto: productoEncontrado!.nombre,
                  unidadID: productoEncontrado!.unidadID,
                  unidad: "", fCaptura: "", renglon: 0,
                  precio:  double.parse(_precioController.text),
                  cantidad:  double.parse(_cantidadController.text)
              ));
              calcularImporte();
              _precioController.clear();
              _cantidadController.clear();
              subTotal = 0.0;
              listAlmacenProducto.clear();
              pedidoEnable = false;
              nombreProducto = "";
              setState(() {});
              Navigator.pop(context);
              CustomSnackBar.showSuccessSnackBar(context, "Producto agregado correctamente");
            }
          },
        )
      ],
    );
  }

  Widget alertDialogEditarProducto(StateSetter setState1, BuildContext context, CompraDetail compraDetail) {
    return CustomAlertDialog(title: 'Editar Producto',
      content: Padding(padding: const EdgeInsets.all(1),
        child: Form(autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            children: [
              const SizedBox(height: 5,),
              MyAutocomplete(labelText: "Producto", text: nombreProducto,
                  labelStyle: const TextStyle(color: ColorPalette.primaryColor),
                  dropdownItems: listProductoString, colorLine: ColorPalette.primaryColor,
                  suffixIcon: const Icon(IconLibrary.iconCategories, color: ColorPalette.primaryColor,),
                  textStyle: const TextStyle(color: ColorPalette.textColor),
                  onValueChanged: (String? value) async {
                    nombreProducto = value ?? "";
                    productoEncontrado =  listProducto.firstWhere(
                            (element) => element.nombre == nombreProducto);
                    if (productoEncontrado != null) {
                      LoadingDialog.showLoadingDialog(context, Texts.loadingData);
                      _productoController.text = productoEncontrado!.nombre;//
                      String productoID = productoEncontrado!.productoID;
                      await getAlmacenProducto(productoID);
                      await getPrecioProducto(productoID);
                      if(listAlmacenProducto.isNotEmpty){
                        double existenciasTotales = listAlmacenProducto.fold(0.0,(total, almacenProducto) => (total + almacenProducto.existencia ?? 0.0));
                        this.existenciasTotales = existenciasTotales;
                        _precioController.text = listPrecioproducto.first.precio.toString();
                        pedidoEnable = true;

                        setState1(() {});
                        LoadingDialog.hideLoadingDialog(context);
                      }else{
                        LoadingDialog.hideLoadingDialog(context);
                        nombreProducto = "";
                        setState1(() {});
                        CustomSnackBar.showWarningSnackBar(context, "No hay existencias");
                      }
                    } else {
                      LoadingDialog.hideLoadingDialog(context);
                      CustomSnackBar.showWarningSnackBar(context, "Producto invalido");
                    }
                  },
                  onValueChange: (String? value) {}, toUppercase: true),
              const SizedBox(height: 30),
              if(listAlmacenProducto.isNotEmpty)...[
                Container(
                  decoration: BoxDecoration(color: ColorPalette.primaryColor,
                      borderRadius: BorderRadius.circular(5)),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Text('Almacén', style: TextStyle(color: ColorPalette.backgroundColor),),
                      Text('  |', style: TextStyle(color: ColorPalette.backgroundColor),),
                      Text('Existencia', style: TextStyle(color: ColorPalette.backgroundColor),)
                    ],),),
                const SizedBox(height: 5,),
                Container(height: 150, decoration: BoxDecoration(color: ColorPalette.backgroundSecondaryColor,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: ColorPalette.primaryColor, width: 1.5)),
                    child: SingleChildScrollView(child: Column(children: [
                      for(int i = 0; i < listAlmacenProducto.length; i++)...[
                        Padding(padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(child: SizedBox(width: width / 2 - 120,
                                  child: Text(listAlmacenProducto[i].almacen,
                                    style: const TextStyle(color: ColorPalette.primaryColor),),)),
                                Text(listAlmacenProducto[i].existencia.toString(),
                                  style: const TextStyle(color: ColorPalette.primaryColor),),
                              ],
                            )
                        ),
                      ]
                    ],),)
                ),
              ],
              const SizedBox(height: 10,),
              MyTextFormField(labelText: 'Cantidad ',textController: _cantidadController,
                labelStyle: const TextStyle(fontSize: 15, color: ColorPalette.primaryColor),
                suffixIcon: const Icon(IconLibrary.icondensity, color: ColorPalette.primaryColor),
                colorLine: ColorPalette.primaryColor,enabled: pedidoEnable,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                toUpperCase: false,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Ingrese una cantidad";
                  }
                  cantidad = double.tryParse(value);
                  if (cantidad == null || cantidad! < 0) {
                    return ' Sin existencia';
                  }
                  if (cantidad! > existenciasTotales) {
                    return 'Cantidad supera existencias';
                  }
                  return null;
                },
                onChanged: (String ? value){
                  calcularSubtotal();
                  setState1((){});
                },
              ),
              const SizedBox(height: 10,),
              MyTextfieldIcon(labelText: 'Precio ',enabled: pedidoEnable, toUpperCase: false,
                labelStyle: const TextStyle(fontSize: 15, color: ColorPalette.primaryColor),
                textController: _precioController,
                colorLine: ColorPalette.primaryColor,
                suffixIcon: const Icon(IconLibrary.iconPayment, color: ColorPalette.primaryColor,),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onChanged: (String ? value){
                  calcularSubtotal();
                  setState1((){});
                },
              ),
              const SizedBox(height: 30,),
              Container(decoration: BoxDecoration(color: ColorPalette.primaryColor,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(color: ColorPalette.backgroundColor, width: 1.5)
              ),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      const Text('Subtotal:  \$',
                        style: TextStyle(fontSize: 17, color: ColorPalette.backgroundColor,),),
                      Text(subTotal.toStringAsFixed(2), style: const TextStyle(color: ColorPalette.greenColor),),
                    ]),),
            ],
          ),
        ),
      ),
      actions: [
        OutlinedButtonIVRA(text: Texts.cancel,
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
              _precioController.clear();_cantidadController.clear();
              subTotal = 0.0;listAlmacenProducto.clear();
              nombreProducto = "";pedidoEnable = false;
            }),
        ElevatedButtonIVRA(text: Texts.accept,
          onPressed: () {
            if (productoEncontrado == null){
              CustomSnackBar.showInfoSnackBar(context, "Introduzca un producto valido");
            }else if(_precioController.text == "" || _cantidadController.text == ""){
              CustomSnackBar.showInfoSnackBar(context, "Completa los campos para continuar");
            } else if (cantidad == null) {
              CustomSnackBar.showInfoSnackBar(context, "Fuera de linea");
            } else if (existenciasTotales < 0 ){
              CustomSnackBar.showInfoSnackBar(context, 'Sin existencias');
            } else if (cantidad! > existenciasTotales ){
              CustomSnackBar.showInfoSnackBar(context, "Excede existencias");
            } else {
              compraDetail.codigo = productoEncontrado!.codigo;
              compraDetail.cantidad = double.parse(_cantidadController.text);
              compraDetail.precio = double.parse(_precioController.text);
              compraDetail.nombreProducto = productoEncontrado!.nombre;
              compraDetail.productoID = productoEncontrado!.productoID;
              compraDetail.unidadID = productoEncontrado!.unidadID;

              calcularImporte();
              _precioController.clear();
              _cantidadController.clear();
              subTotal = 0.0;
              listAlmacenProducto.clear();
              pedidoEnable = false;
              nombreProducto = "";
              setState(() {});

              Navigator.pop(context);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content: Text('Producto agregado correctamente'),
              ),);
            }
          },
        )
      ],
    );
  }
  Widget alertDialogConfirmar(String title, Function() onPressed) {
    return CustomAlertDialog(title: title,
      content: const Text(Texts.wannaContinue),
      actions: <Widget>[
        OutlinedButtonIVRA(text: Texts.cancel,
          onPressed: () {Navigator.of(context).pop();},
        ),
        ElevatedButtonIVRA(text: Texts.accept, onPressed: onPressed,),
      ],
    );
  }
  Widget alertDialogNotificar(String title, String text) {
    return CustomAlertDialog(title: title,
      content: Column(children: [
        const Text("FOLIO", style: TextStyle(fontSize: 14),),
        Text("K$text", style: const TextStyle(fontSize: 18, color: ColorPalette.primaryColor,
            fontWeight: FontWeight.bold),)
      ],),
      actions: <Widget>[
        ElevatedButtonIVRA(text: Texts.continues, onPressed: (){
          Navigator.of(context).pop();
          Navigator.of(context).pop();
          Navigator.of(context).pop();
          },),
      ],
    );
  }
  Widget buildPedidoItemWidget(CompraDetail compraDetail) {
    return Container(margin: const EdgeInsets.all(8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: ColorPalette.backgroundColor,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.3),
            spreadRadius: 2, blurRadius: 5, offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ListTile(
        title: Text('Material: ${compraDetail.nombreProducto}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start,
          children:  [
            const SizedBox(height: 8),
            Text('Código: ${compraDetail.codigo}'),
            const SizedBox(height: 4),
            Text('Precio: \$${compraDetail.precio}'),
            const SizedBox(height: 4),
            Text('Cantidad: ${compraDetail.cantidad}'),
          ],
        ),
      ),
    );
  }
  Widget buildPedidoList(List<CompraDetail> pedidoLista) {
    return ListView.builder(itemCount: pedidoLista.length,
      itemBuilder: (context, index) {
        final pedido = pedidoLista[index];
        return buildPedidoItemWidget(pedido);
      },
    );
  }

  Future<void> generarReporte(BuildContext context) async{
    try{
      final imageJpg = (await rootBundle.load('assets/shimaco2.jpg')).buffer.asUint8List();
      final pdf = pw.Document();
      pdf.addPage(pw.MultiPage(maxPages: 150, build: (pw.Context context) {
        return [
          pw.Column(
              children:[
                pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.center,
                    children: [
                      _buildBox(pw.Image(pw.MemoryImage(imageJpg), width: 140), context,5,0),
                      _buildBox(pw.Text("Pedido", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)), context,0,0),
                      _buildBox(pw.Text("Fecha: $fecha", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)), context,0,5),
                    ]
                ),
                pw.SizedBox(height: 30),
                pw.Text("Información del cliente", style: pw.TextStyle(color: PdfColor.fromHex("#193a63"), fontWeight: pw.FontWeight.bold, fontSize: 14),),

                pw.Row(children: [
                  pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                    pw.Text("Cliente : ${nombreCliente}"),
                    pw.Text("Facturar : ${_razonSocController.text}"),
                    pw.Text("Dirección de entrega : ${_direccionEntrega.text}"),

                    if(_observaciones.text != "")...[
                      pw.Text("Observaciones : ${_observaciones.text}"),
                    ],
                  ]),
                ]),
                pw.SizedBox(height: 20),
                pw.Divider(height: 10, color: PdfColor.fromHex("#193a63")),
                pw.SizedBox(height: 20),
                pw.Text("Información general del documento", style: pw.TextStyle(color: PdfColor.fromHex("#193a63"), fontWeight: pw.FontWeight.bold, fontSize: 14),),
                pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.SizedBox(width: 300, child: pw.Text("Vendedor : ${_vendedorController.text}"),),
                      pw.Text("Fecha de entrega : ${_fechaEntregaController.text}"),
                    ]
                ),
                pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.SizedBox(width: 300, child: pw.Text("Forma de pago : ${selectedItemFormaDePago.substring(3)}"),),
                      pw.Text("Días de credito : ${_diasDeCredito.text}"),
                    ]
                ),
                pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text("Tipo de pedido : ${selectedItemTipoPedido}"),
                      pw.Text("Tipo de documento : ${selectedTipoDocumento}"),
                    ]
                ),
                pw.SizedBox(height: 20),
                pw.Divider(height: 10, color: PdfColor.fromHex("#193a63")),
                pw.SizedBox(height: 20),
                pw.Text("Producto agregados al pedido", style: pw.TextStyle(color: PdfColor.fromHex("#193a63"), fontWeight: pw.FontWeight.bold, fontSize: 14),),
                pw.SizedBox(height: 10),
                for(int i = 0; i < listCompraDetail.length; i ++) ...[
                  pw.Container(width: 600,  child: pw.Padding(padding: const pw.EdgeInsets.all(5),
                      child: pw.Row(mainAxisAlignment:  pw.MainAxisAlignment.spaceBetween, children: [
                        pw.SizedBox(width: 175, child: pw.Text("Nombre producto : ${listCompraDetail[i].nombreProducto}"),),
                        pw.SizedBox(width: 75, child: pw.Text("Cantidad : ${listCompraDetail[i].cantidad}"),),
                        pw.SizedBox(width: 75, child: pw.Text("Precio : ${listCompraDetail[i].precio}"),)
                      ])), color: i%2 == 0? PdfColor.fromHex("#e7e7e7") : PdfColor.fromHex("#ffffff")),
                  pw.Divider(height: 1, color: PdfColor.fromHex("#bbbbbb")),
                ],
                pw.SizedBox(height: 10),
                pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,children: [
                  pw.Text("Productos: ${listCompraDetail.length}"),
                  pw.Text("Importe: ${importe.toString()}"),
                ]),
                pw.Divider(height: 10, color: PdfColor.fromHex("#193a63")),
              ]
          )
        ];
      }));

      String nombre = "Pedido$fecha$nombreCliente";
      String path = pathDefault;
      final file = File(path+ nombre +".pdf");
      await file.writeAsBytes(await pdf.save());

      CustomSnackBar.showSuccessSnackBar(context, "Reporte generado con exito en la ruta \"Documents/\"");
    }catch(error){
      CustomSnackBar.showErrorSnackBar(context, "Error al generar el reporte");
    }
  }

  pw.Widget _buildBox(pw.Widget widget, pw.Context context, double radiusLeft, double radiusRight) {
    return pw.Container(
      height: 80,
      width: 150,
      decoration: pw.BoxDecoration(
          border: pw.Border.all(color: PdfColor.fromHex("#193a63"), width: 1.5),
          borderRadius: pw.BorderRadius.horizontal(left: pw.Radius.circular(radiusLeft), right: pw.Radius.circular(radiusRight))
      ),
      child: pw.Center(
        child: widget,
      ),
    );
  }
  Future<List<CompraDetail>> getCompraDetail2() async {
    try {
      return listCompraDetail;
    } catch (e) {
      print('${Texts.errorGettingData} : $e');
      return [];
    }
  }
  Future <List<ClientePedido>> getClientePedidos() async {
    try {
      return listClientePedido;
    } catch (e) {
      print(e);
      return [];
    }
  }

  //////////////////////////////////////////////////////////////////////////
  //---------------llamada------al----usuario----en----cache----------------
  //////////////////////////////////////////////////////////////////////////

  //Creamos una peticion de tipo String la cual retornara un valor nombre completo usuario la cuales asincrona
  Future<String?> obtenerNombreCompletoUsuarioGuardado() async {
    // esta recupera la info que viene de Shared Preferencies ( Cache ) la cual espara la instancia de esta misma
    SharedPreferences preferences = await SharedPreferences.getInstance();
    // y retorna el nombre completo obtenido en un String
    return preferences.getString('nombreCompleto');
  }
  //metodo de promesa el cual integra el nombre obteniado de la cache para colocarlo en el controlador
  Future<void> setNombreCompletoUsuario() async {
    try {
      // Se crea una variable la cual puede o no recibir un String "NombreCompleto la cual su valor sera igual a la espera de obtener el nombre guardado"
      String? nombreCompleto = await obtenerNombreCompletoUsuarioGuardado();
      //una ves esperado el valor, si el nomber completo es diferente de vacio
      if (nombreCompleto != null) {
        //entonces el controlador del vendedor sera el nombre completo que ya se espero
        _vendedorController.text = nombreCompleto;
      } else {
        throw Exception('Problema al obtener el usuario');
      }
    } catch (e) {
      throw Exception('Error al obtener el nombre  usuario');
    }
  }
  //////////////////////////////////////////////////////////////////////
  //////////////////////////////////////////////////////////////////////
  Future<void> getPrecioProducto(String productoID) async {
    try {
      List<PrecioProducto>? precioProducto = await PrecioProvider().getPrecioProducto(productoID);
      listPrecioproducto = precioProducto;
      if (precioProducto.isNotEmpty) {
        print(precioProducto[0].precio);
        double precio = precioProducto[0].precio;
      }
    } catch (e) {
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
    }
  }
  Future<void> getAlmacenProducto(String productoID) async {
    try {
      List<AlmacenProducto>? almacenProducto = await AlmacenProductoProvider().getAlmacenamientoProducto(productoID);
      listAlmacenProducto =  almacenProducto;
      print(almacenProducto.isEmpty);
      //listAlmacenProducto = almacenProducto;
      setState(() {});
    } catch (e) {
      final connectionExcptionHandler = ConnectionExceptionHandler();
      connectionExcptionHandler.handleConnectionException(context, e);
    }
  }
  Future<bool> _mostrarDialogoDeConfirmacion(BuildContext context, Function() onPressed) async {
    return await showDialog(barrierDismissible: false, context: context,
      builder: (context) {
        return CustomAlertDialog(title: Texts.alertExit,
          content: const Text(Texts.alertRegistryExit),
          actions: <Widget>[
            OutlinedButtonIVRA(text: Texts.cancel,
              onPressed: () {Navigator.of(context).pop(false);},
            ),
            ElevatedButtonIVRA(text: Texts.accept, onPressed: onPressed,),
          ],
        );
      },
    );
  }
}