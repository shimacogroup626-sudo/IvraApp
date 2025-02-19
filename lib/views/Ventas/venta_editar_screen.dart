import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ivra_app/controllers/VentasController/pedidosController.dart';
import 'package:ivra_app/models/VentasModels/editarPedido.dart';
import 'package:ivra_app/models/VentasModels/venta_detail_model.dart';
import 'package:ivra_app/utils/icon_library.dart';
import 'package:ivra_app/utils/texts.dart';
import 'package:ivra_app/views/Ventas/ventas_screen.dart';
import 'package:ivra_app/widgets/MyShowDialog.dart';
import 'package:ivra_app/widgets/loadingDialog.dart';
import 'package:ivra_app/widgets/myTextFormField_widwets.dart';
import 'package:pdf/pdf.dart';
import 'package:money_formatter/money_formatter.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../widgets/appBar_decoration.dart';
import '../../widgets/constants.dart';
import 'dart:io';

import '../../controllers/ProductosController/almacenProductoController.dart';
import '../../controllers/ProductosController/producto_precio_controller.dart';
import '../../controllers/VentasController/venta_detail_controller.dart';
import '../../models/ProductosModels/almacenProducto.dart';
import '../../models/ProductosModels/producto.dart';
import '../../models/ProductosModels/producto_precio_models.dart';
import '../../models/VentasModels/CompraDetail.dart';
import '../../utils/color_palette.dart';
import '../../widgets/ElevatedButton.dart';
import '../../widgets/MySwipeTileCard.dart';
import '../../widgets/autocomplete_decoration.dart';
import '../../widgets/customAlertDialog.dart';
import '../../widgets/customSnackBar.dart';
import '../../widgets/dropdown_decoration.dart';
import '../../widgets/handleException.dart';
import '../../widgets/my_button_decoration.dart';
import '../../widgets/my_textfieldicon.dart';
import '../../widgets/outlinedButton.dart';
import 'package:pdf/widgets.dart' as pw;

class VentaEditarScreen extends StatefulWidget{
  int numero, etapa;
  double total;
  List<VentaDetails> ventasDetails;
  List<CompraDetail> listCompraDetail;
  List<Producto> listProducto = [];
  List<String> listProductoString = [];
  String comprasId,usuarioId, formaPago,referencia,tipoPedido, fecha, cliente;
  VentaEditarScreen({super.key, required this.comprasId,
    required this.numero, required this.cliente, required this.referencia,
    required this.etapa, required this.fecha, required this.total, required this.listCompraDetail,
    required this.usuarioId,required this.tipoPedido, required this.formaPago, required this.ventasDetails,
    required this.listProducto, required this.listProductoString
  });
  @override
  _VentaEditarScreen createState() => _VentaEditarScreen();
}

class _VentaEditarScreen extends State<VentaEditarScreen>{

  double width = 0, height = 0, subTotal = 0.0;
  DateTime selected = DateTime.now();

  int numero = 0;
  String  cliente = "";
  String  referencia = "";
  int     etapa = 0 ;
  String  fecha = "";
  String  hora = "";
  double  importe = 0, _total = 0.0,existenciasTotales = 0.0;

  double? cantidad;

  MoneyFormatter fmfImporte = MoneyFormatter(amount: 0.00);

  String  empresaId = "", documentoId = "", estapa = "",fechaRegistro = "", comprasId = "",
      clienteId = "", usuarioId = "", tipoDocumento = "", factura = "", formaPago = "",
      tipoPedido = "", observaciones = "", fechaEntrega ="", almacenId ="", cajaId ="", monedaId ="",
      razonCadenaId ="", piezas="", diasCredito ="", venta = "", razonSocial = "", moneda = "",
      selectedTipoDocumento = "",selectedItemFormaDePago = "", selectedItemTipoPedido = "",
      selectedFactMenores = "",nombreProducto = "";

  Producto? productoEncontrado;
  List<CompraDetail> listCompraDetail = [];
  List<VentaDetails> ventasDetails = [];
  List<PrecioProducto> listPrecioproducto = [];
  List<AlmacenProducto> listAlmacenProducto = [];

  List<String> listTipoDocumento = ["NOTA CONTADO", "FACTURA CREDITO", "FACTURA CONTADO",
    "NOTA CREDITO", "MUESTRAS SIN COSTO"];
  List<String> listFormaDePago = ["01 EFECTIVO", "02 CHEQUE NOMINATIVO", "03 TRANSFERENCIA ELECTRÓNICA DE FONDOS",
    "99 POR DEFINIR", "NO APLICA", " NO SE ESPECIFICO"];
  List<String> listTipoPedido = ["ENVIAR", "R2", "R1", "R3", "C1", "M5 R1", "M5 R2",
    "M5 R3", "M5 ENVIAR", "OTROS"];
  List<String> listFactMenores = ["0", "2,000", "5,000"];
  List<Producto> listProducto = [];
  List<String> listProductoString = [];

  bool pedidoEnable = false;
  final TextEditingController _serieController = TextEditingController();
  final TextEditingController _clienteController = TextEditingController();
  final TextEditingController _facturaController = TextEditingController();
  final TextEditingController _observacionesController = TextEditingController();
  final TextEditingController _tipoDocumentoController = TextEditingController();
  final TextEditingController _formaDePagoController = TextEditingController();
  final TextEditingController _tipoPedidoController = TextEditingController();
  final TextEditingController _facturaAMenoresController = TextEditingController();
  final TextEditingController _precioController = TextEditingController();
  final TextEditingController _cantidadController = TextEditingController();
  final TextEditingController _productoController = TextEditingController();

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
  void initState() {
    getDatos();
    comprasId = widget.comprasId;
    numero = widget.numero;
    cliente = widget.cliente;
    referencia = widget.referencia;
    etapa = widget.etapa;
    fecha = widget.fecha;
    _total = widget.total;
    formaPago = widget.formaPago;
    tipoPedido = widget.tipoPedido;
    _clienteController.text = cliente;
    _serieController.text = "K${numero.toString()}";
    _formaDePagoController.text = formaPago;
    _tipoPedidoController.text = tipoPedido;
    _tipoPedidoController.text = tipoPedido;
    selectedItemFormaDePago = formaPago.toUpperCase();
    selectedItemTipoPedido = tipoPedido;
    listProducto = widget.listProducto;
    listProductoString = widget.listProductoString;

    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    width = MediaQuery.of(context).size.width;
    height = MediaQuery.of(context).size.height;

    //getDatos();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    return Scaffold(
        appBar: myAppBar("Editar venta", GestureDetector(child: Padding(padding:
        const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Container(decoration: const BoxDecoration(color: ColorPalette.backgroundColor, borderRadius: BorderRadius.all(Radius.circular(10))),child:
          const Padding(padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5
          ),
              child: Column(children: [
                Row(children: [
                  Text("Guardar ", style: TextStyle(color: ColorPalette.primaryColor),),
                  Icon(IconLibrary.iconSave, color: ColorPalette.primaryColor,)
                ],),
              ],)),),),onTap: ()  {

          try {
            myShowDialog(alertDialogConfirmar("Actualizar pedido", () async {
              LoadingDialog.showLoadingDialog(context, Texts.savingData);
              PedidosProvider pedidosProvider = PedidosProvider();
              bool vaciarPedidos = await pedidosProvider.vaciarPedido(
                  comprasId);
              String pagoSAT = selectedItemFormaDePago.substring(0, 2);
              bool subirDatos = false;
              if (vaciarPedidos) {
                for (int i = 0; i < listCompraDetail.length; i++) {
                  print(listCompraDetail[i].nombreProducto);
                  EditarPedido editarPedido = EditarPedido(comprasId: comprasId,
                      comprasDetailsId: listCompraDetail[i].comprasId,
                      codigo: listCompraDetail[i].codigo,
                      productoId: listCompraDetail[i].productoID,
                      precio: listCompraDetail[i].precio,
                      cantidad: listCompraDetail[i].cantidad,
                      total: (listCompraDetail[i].precio * listCompraDetail[i]
                          .cantidad),
                      producto: listCompraDetail[i].nombreProducto,
                      unidadId: listCompraDetail[i].unidadID,
                      renglon: i + 1,
                      totalTotal: _total,
                      tipoFactura: int.parse(selectedFactMenores),
                      tipoPedido: selectedItemTipoPedido,
                      tipoDocumento: selectedTipoDocumento,
                      pagoSat: pagoSAT,
                      observaciones: _observacionesController.text);
                  subirDatos = await pedidosProvider.editarPedido(editarPedido);
                  if (!subirDatos) {
                    break;
                  }
                }
                LoadingDialog.hideLoadingDialog(context);
                Navigator.pop(context);
               if(  listCompraDetail.isEmpty ){
                return CustomSnackBar.showErrorSnackBar(context, "Agregue productos");
              }
                else if (subirDatos) {
                  Navigator.pop(context);
                  CustomSnackBar.showSuccessSnackBar(
                      context, Texts.editSuccess);
                } else {
                  CustomSnackBar.showErrorSnackBar(
                      context, Texts.errorSavingRoute);
                }
              } else {
                LoadingDialog.hideLoadingDialog(context);
                CustomSnackBar.showErrorSnackBar(
                    context, Texts.errorSavingRoute);
              }

              LoadingDialog.hideLoadingDialog(context);
            }), context);
          } catch(e){
            LoadingDialog.hideLoadingDialog(context);
            final connectionExceptionHandler = ConnectionExceptionHandler();
            connectionExceptionHandler.handleConnectionException(context, e);
            CustomSnackBar.showErrorSnackBar(context, Texts.errorSavingRoute);
          }
        },), context),
        backgroundColor: ColorPalette.backgroundColor,
        body: SingleChildScrollView(padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const  SizedBox(height: 10,),
              cardInformacionPedido(),
              const SizedBox(height: 10,),
              cardProductos()
            ],
          ),
        )
    );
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
  Widget cardInformacionPedido(){
    return Card(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0),),
      elevation: 5.0, color: ColorPalette.backgroundSecondaryColor,
      child: Container(padding: const EdgeInsets.all(10),
          child: Column(crossAxisAlignment:  CrossAxisAlignment.start,
            children: [
              Row(mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(fecha.split("T")[0], style: const TextStyle(color: ColorPalette.primaryColor)),
                ],
              ),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: MyTextFormField(enabled: false,
                      labelText: 'Serie', textController: _serieController,
                      toUpperCase: true,colorLine: ColorPalette.secondaryColor,
                      suffixIcon: const Icon(IconLibrary.iconInfo,
                          color: ColorPalette.primaryColor
                      ),
                      textStyle: const TextStyle(color: ColorPalette.textColor),
                      labelStyle: const TextStyle(color: ColorPalette.primaryColor),
                    ),
                  ),
                ],
              ),
              MyTextFormField(labelText: 'Cliente',enabled: false,
                textController: _clienteController, toUpperCase: true,
                suffixIcon: const Icon(IconLibrary.iconPerson,
                  color: ColorPalette.primaryColor,
                ),
                textStyle: const TextStyle(color: ColorPalette.textColor),
                colorLine: ColorPalette.secondaryColor,
                labelStyle: const TextStyle(color: ColorPalette.primaryColor),
              ),
              MyTextFormField(labelText: 'Factura', enabled: false,
                textController: _facturaController,
                suffixIcon: const Icon(IconLibrary.iconDocument,
                    color: ColorPalette.primaryColor
                ),
                textStyle: const TextStyle(color: ColorPalette.textColor),
                colorLine: ColorPalette.secondaryColor,
                labelStyle: const TextStyle(color: ColorPalette.primaryColor),
              ),
              MyTextFormField(labelText: 'Observaciónes',
                textController: _observacionesController,
                suffixIcon: const Icon(IconLibrary.iconCheck,
                    color: ColorPalette.primaryColor
                ),
                textStyle: const TextStyle(color: ColorPalette.textColor),
                colorLine: ColorPalette.secondaryColor,
                labelStyle: const TextStyle(color: ColorPalette.primaryColor),
              ),
              const SizedBox(height: 10,),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                SizedBox(width: width/2-35, child: Column(children: [
                  const Row(children: [
                    Text("Tipo documento",
                      style: (TextStyle(color: ColorPalette
                          .primaryColor)),),
                  ],),
                  MyDropdown(dropdownItems: listTipoDocumento,
                      suffixIcon: const Icon(
                          IconLibrary.iconPointSale,
                          color: ColorPalette.primaryColor),
                      textStyle: const TextStyle(color: ColorPalette.textColor,
                          fontSize: 12),
                      selectedItem: selectedTipoDocumento,
                      onPressed: (newValue) {
                        print( 'New value selected: $newValue');
                        setState(() {
                          selectedTipoDocumento = newValue!;
                        });
                      }),
                ],),),
                SizedBox(width: width/2-35, child: Column(children: [
                  const Row(children: [
                Text("Forma de pago", style: (TextStyle(
                    color: ColorPalette.primaryColor)),),
              ],),
                  MyDropdown(
                  dropdownItems: listFormaDePago,
                  suffixIcon: const Icon(
                      IconLibrary.iconDpay,
                      color: ColorPalette.primaryColor),
                  textStyle: const TextStyle(color: ColorPalette.textColor,
                      fontSize: 12),
                  selectedItem: selectedItemFormaDePago,
                  onPressed: (newValue) {
                    print(
                        'New value selected: $newValue');
                    setState(() {
                      selectedItemFormaDePago = newValue!;
                    });
                  }
              ),
                ],),)
              ],),
              const SizedBox(height: 10.0),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                SizedBox(width: width/2-35, child: Column(children: [
                  const Row(children: [
                    Text("Tipo de pedido", style: (TextStyle(
                        color: ColorPalette.primaryColor)),),
                  ],),
                  MyDropdown(
                      dropdownItems: listTipoPedido,
                      suffixIcon: const Icon(IconLibrary.IconShiping,
                          color: ColorPalette.primaryColor),
                      textStyle: const TextStyle(color: ColorPalette.textColor),
                      selectedItem: selectedItemTipoPedido,
                      onPressed: (newValue) {
                        print('New value selected: $newValue');
                        setState(() {
                          selectedItemTipoPedido = newValue!;
                        });
                      }
                  ),
                ],),),
                SizedBox(width: width/2-35, child: Column(children: [
                  const Row(children: [
                Text("Fact. menores a", style: (TextStyle(
                    color: ColorPalette.primaryColor)),),
              ],),
                  MyDropdown(
                  dropdownItems: listFactMenores,
                  suffixIcon: const Icon(
                      IconLibrary.iconFile,
                      color: ColorPalette.primaryColor),
                  textStyle: const TextStyle(
                      color: ColorPalette.textColor),
                  selectedItem: selectedFactMenores,
                  onPressed: (newValue) {
                    print('New value selected: $newValue');
                    setState(() {
                      selectedFactMenores = newValue!;
                    });
                  }
            ),
                ],),)
              ],),

              /*Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(width: width/2-30,child: MyTextFormField(labelText: 'Tipo documento',
                    textController: _tipoDocumentoController,
                    toUpperCase: true,
                    suffixIcon: const Icon(IconLibrary.iconInfo,
                        color: ColorPalette.primaryColor
                    ),
                    textStyle: const TextStyle(color: ColorPalette.textColor),
                    colorLine: ColorPalette.secondaryColor,
                    labelStyle: const TextStyle(color: ColorPalette.primaryColor,fontSize: 14),
                    enabled: false,
                  ),),
                  SizedBox(width: width/2-30,child:MyTextFormField(labelText: 'Forma de pago',
                    textController: _formaDePagoController,
                    toUpperCase: true,colorLine: ColorPalette.secondaryColor,
                    suffixIcon: const Icon(IconLibrary.iconPayment,
                      color: ColorPalette.primaryColor,
                    ),
                    textStyle: const TextStyle(color: ColorPalette.textColor),
                    labelStyle: const TextStyle(color: ColorPalette.primaryColor, fontSize: 14),
                    enabled: false,
                  ),)
                ],
              ),
              const SizedBox(height: 5),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(width: width/2-30,child: MyTextFormField(labelText: 'Tipo pedido',
                    textController: _tipoPedidoController,
                    toUpperCase: true,colorLine: ColorPalette.secondaryColor,
                    suffixIcon: const Icon(IconLibrary.IconShiping,
                        color: ColorPalette.primaryColor
                    ),
                    textStyle: const TextStyle(color: ColorPalette.textColor,fontSize: 14 ),
                    labelStyle: const TextStyle(color: ColorPalette.primaryColor),
                    enabled: false,
                  ),),
                  SizedBox(width: width/2-30,child: MyTextFormField(labelText: 'Fac. menores a',
                    textController: _facturaAMenoresController,
                    toUpperCase: true,colorLine: ColorPalette.secondaryColor,
                    suffixIcon: const Icon(IconLibrary.iconPerson,
                      color: ColorPalette.primaryColor,
                    ),
                    textStyle: const TextStyle(color: ColorPalette.textColor),
                    labelStyle: const TextStyle(color: ColorPalette.primaryColor,fontSize: 14),
                    enabled: false,
                  ),)

                ],
              ),*/
            ],

          )
      ),
    );
  }
  Widget cardProductos(){
    return Padding(padding: const EdgeInsets.symmetric(horizontal: 5),
      child:Column(
        children: [
          Container(decoration: const BoxDecoration(borderRadius: BorderRadius.only(
            topRight: Radius.circular(15), topLeft: Radius.circular(15),),
            color: ColorPalette.primaryColor,), padding: const EdgeInsets.all(17.0),
            child: Center(
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(),
                  SizedBox(
                    width: width / 3 * 2,
                    child: const Text('PRODUCTOS',
                      textAlign: TextAlign.center, style: TextStyle(
                        color: Colors.white, fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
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
          Container(width: width,
            decoration: const BoxDecoration(borderRadius: BorderRadius.only(),
              color:ColorPalette.backgroundSecondaryColor,
            ),
            child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children:[
                SizedBox(height: 250,
                  child: SingleChildScrollView(
                    child: Column(children: [
                      for (int i = 0; i < listCompraDetail.length; i++) ...[
                        myCard(listCompraDetail[i]),
                      ],
                    ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(decoration: const BoxDecoration(
            color: ColorPalette.primaryColor,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(15)),),
            padding: const EdgeInsets.all(20.0),
            child:  Column( // Usa otra Column para organizar los swipeCards
              children: [
                Row(mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    const SizedBox(width: 5),
                    const Text('Productos :', style: TextStyle(color: ColorPalette.backgroundColor,)),
                    const SizedBox(width: 2,),
                    Text(listCompraDetail.length.toString() ,style: const  TextStyle(color: ColorPalette.backgroundColor,)),//TODO: warning por que ocupa const, ira una variable
                    const SizedBox(width: 40),
                    Text('Importe :', style:
                    TextStyle(color:  _total == 0 ? ColorPalette.backgroundColor:
                    ColorPalette.greenColor, fontSize: 15),
                    ),
                    const SizedBox(width: 2,),
                    Text(_total.toString() ,
                      style: TextStyle(color: _total == 0? ColorPalette.backgroundColor
                          : ColorPalette.greenColor, fontSize: 15),)
                  ],
                ),
              ],),),
          const SizedBox(height: 5,),
          Row(mainAxisAlignment: MainAxisAlignment.center,
            children: [
              MyButton(text: "Vista previa PDF  ",
                padding: 15, margin: 10, borderRadius: 10,
                colorText: ColorPalette.backgroundColor,
                colorButton: ColorPalette.primaryColor,
                suffixIcon: const Icon(IconLibrary.iconFile,
                  color: ColorPalette.backgroundColor,),
                prefixIcon: null, onTap: () async  {
                  myShowDialog(alertDialogConfirmar("Generar Vista Previa ",
                        () async {
                      try {
                        LoadingDialog.showLoadingDialog(
                            context, Texts.generatingReport);
                        await Permission.storage
                            .request()
                            .isGranted;
                        await generarReporteView(context);
                        LoadingDialog.hideLoadingDialog(context);
                        Navigator.pop(context);
                      }catch (e){
                        LoadingDialog.hideLoadingDialog(context);
                        CustomSnackBar.showErrorSnackBar(context, Texts.errorSavingRoute);
                        final connectionExceptionHandler = ConnectionExceptionHandler();
                        connectionExceptionHandler.handleConnectionException(context, e);
                      }
                    },), context);

                },
              ),
            ],),
          const SizedBox(height: 5,),
        ],
      ),
    );
  }
  Widget myCard(CompraDetail compraDetail ){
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
            productoEncontrado = await listProducto.firstWhere(
                    (element) => element.nombre == nombreProducto);
            await getAlmacenProducto(compraDetail.productoID);
            await getPrecioProducto(compraDetail.productoID);
            if(listAlmacenProducto.isNotEmpty){
              double existenciasTotales = listAlmacenProducto.fold(0.0,
                      (total, almacenProducto) => (total + almacenProducto.existencia ?? 0.0));
              this.existenciasTotales = existenciasTotales;
              _precioController.text = listPrecioproducto.first.precio.toString();
              pedidoEnable = true;
            }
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

          // }catch(e) {
            // handleException(context, error);
            // }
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

  Widget alertDialogAgregarProducto(StateSetter setState1, BuildContext context,) {
    return CustomAlertDialog(title: 'Agregar Producto',
      content: Padding(padding: const EdgeInsets.all(1),
        child: Form(autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            children: [
              const SizedBox(height: 5,),
              MyAutocomplete(
                  labelText: "Producto", text: nombreProducto,
                  labelStyle: const TextStyle(color: ColorPalette.primaryColor),
                  dropdownItems: listProductoString,
                  colorLine: ColorPalette.primaryColor,
                  suffixIcon: const Icon(IconLibrary.iconCategories, color: ColorPalette.primaryColor,),
                  textStyle: const TextStyle(color: ColorPalette.textColor),
                  onValueChanged: (String? value) async {
                    nombreProducto = value ?? "";
                    productoEncontrado = await listProducto.firstWhere(
                            (element) => element.nombre == nombreProducto);
                    if (productoEncontrado != null) {
                      LoadingDialog.showLoadingDialog(context, Texts.loadingData);
                      _productoController.text = productoEncontrado!.nombre;//
                      String productoID = productoEncontrado!.productoID;
                      print('OBTIENE IDPRODUCTO ${productoID}');
                      await getAlmacenProducto(productoID);
                      await getPrecioProducto(productoID);

                      if(listAlmacenProducto.isNotEmpty){
                        double existenciasTotales = listAlmacenProducto.fold(0.0,
                                (total, almacenProducto) => (total + almacenProducto.existencia ?? 0.0));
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
                  comprasId: comprasId,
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
                    productoEncontrado = await listProducto.firstWhere(
                            (element) => element.nombre == nombreProducto);
                    if (productoEncontrado != null) {
                      LoadingDialog.showLoadingDialog(context, Texts.loadingData);
                      _productoController.text = productoEncontrado!.nombre;//
                      String productoID = productoEncontrado!.productoID;

                      await getAlmacenProducto(productoID);
                      await getPrecioProducto(productoID);
                      if(listAlmacenProducto.isNotEmpty){
                        double existenciasTotales = listAlmacenProducto.fold(0.0,
                                (total, almacenProducto) => (total + almacenProducto.existencia ?? 0.0));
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
  Future<void> getDatos() async {
    try{
      ventasDetails = widget.ventasDetails;
      VentaDetails ventaDetails = ventasDetails.first;
      listCompraDetail = widget.listCompraDetail;
      print(listCompraDetail.first.nombreProducto);
      razonSocial = ventaDetails.razonSocial;
      tipoDocumento = ventaDetails.enviarNombre;
      observaciones = ventaDetails.enviarDireccion;
      _observacionesController.text = observaciones;
      //print(observaciones);
      factura = ventaDetails.piezas.toString();
      _tipoDocumentoController.text = tipoDocumento;
      selectedTipoDocumento = tipoDocumento;
      _facturaController.text = razonSocial;
      _facturaAMenoresController.text = factura;
      selectedFactMenores = factura;
      calcularImporte();
      setState(() {});
    }catch(e){
      print(e);
    }
  }
  Future<void> generarReporteView( BuildContext context ) async {
    try{
      final imageJpg = ( await rootBundle.load( 'assets/shimaco2.jpg' ) ).buffer.asUint8List();
      final pdf = pw.Document();
      pdf.addPage( pw.MultiPage(maxPages: 150, build: ( pw.Context context ){
        return [
          pw.Column(
              children:[
                pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.center,
                    children: [
                      _buildBox( pw.Image( pw.MemoryImage(imageJpg),width:140), context,5,0 ),
                      _buildBox( pw.Text( "Pedido", style: pw.TextStyle( fontWeight: pw.FontWeight.bold )), context,0,0),
                      _buildBox(pw.Text("Fecha: ${fecha.split("T")[0]}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)), context,0,5),
                    ]
                ),
                pw.SizedBox( height: 30 ),
                pw.Text( "Información del cliente", style: pw.TextStyle( color: PdfColor.fromHex('#193a63'),fontWeight: pw.FontWeight.bold, fontSize: 14 ),),

                pw.Row(
                    children: [
                      pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                        pw.Text( "Cliente : $cliente" ),
                        pw.Text( " Facturar: ${ventasDetails.first.razonSocial} " ),
                        if( _observacionesController.text != "" )...[
                          pw.Text( " Obsevaciones : ${ventasDetails.first.enviarDireccion}" ),
                        ]
                      ])
                    ]),
                pw.SizedBox( height: 20 ),
                pw.Divider( height: 10, color: PdfColor.fromHex('#193a63')),
                pw.SizedBox( height: 20 ),
                pw.Text( " Información general del documento ", style: pw.TextStyle( color: PdfColor.fromHex('#193a63'),fontWeight: pw.FontWeight.bold, fontSize: 14 ),),
                pw.Row( mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      // pw.SizedBox( width: 300, child: pw.Text("VendedorID : $usuarioId"), ),

                    ]),
                pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.SizedBox(width: 300, child: pw.Text("Forma de pago : $formaPago"),),

                    ]),
                pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text("Tipo de pedido : $tipoPedido"),
                    pw.Text("Tipo de documento : ${ventasDetails.first.enviarNombre}"),
                  ],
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
                pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
                    children: [
                      pw.Text("Productos: ${listCompraDetail.length}"),
                      pw.Text("Importe: ${importe.toString()}"),
                    ]),
                pw.Divider(height: 10, color: PdfColor.fromHex("#193a63")),
              ]
          )
        ];
      }));
      String nombre = "Edit_reporte_de_venta${ fecha.split("T")[0]+cliente }";
      String path = pathDefault;
      final file = File( path + nombre +".pdf"  );
      await file.writeAsBytes( await pdf.save() );
      CustomSnackBar.showSuccessSnackBar( context, "Reporte creado con extisto en la ruta \"Documents/\"" );
    }catch (error){
      print(error);
      CustomSnackBar.showErrorSnackBar( context, "Error al generear un reporte" );
    }
  }

  pw.Widget _buildBox ( pw.Widget widget, pw.Context context, double radiusLeft, double radiusRight ){
    return pw.Container(
        height: 80,
        width: 150,
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: PdfColor.fromHex("#193a63"), width: 1.5),
          borderRadius: pw.BorderRadius.horizontal(left: pw.Radius.circular(radiusLeft), right: pw.Radius.circular(radiusRight)),
        ),
        child: pw.Center(
          child: widget,
        )
    );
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
      List<AlmacenProducto>? almacenProducto = await AlmacenProductoProvider()
          .getAlmacenamientoProducto(productoID);
      listAlmacenProducto = await almacenProducto;
      print(almacenProducto.isEmpty);
      //listAlmacenProducto = almacenProducto;
      setState(() {});
    } catch (e) {
      final connectionExcptionHandler = ConnectionExceptionHandler();
      connectionExcptionHandler.handleConnectionException(context, e);
    }
  }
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
}

