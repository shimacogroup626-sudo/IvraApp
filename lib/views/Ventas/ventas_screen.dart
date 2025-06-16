/*
@autor: Fabrizio Moreno Mejía
@contacto: fabriziomm2001@gmail.com
@fecha creación: 24-01-2023
 */
import 'dart:async';
import 'dart:core';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:ivra_app/controllers/VentasController/crear_compra_controller.dart';
import 'package:ivra_app/controllers/VentasController/pedidosController.dart';
import 'package:ivra_app/controllers/VentasController/venta_detail_controller.dart';
import 'package:ivra_app/controllers/usuarioProvider.dart';
import 'package:ivra_app/models/VentasModels/formaPago.dart';
import 'package:ivra_app/models/VentasModels/pedidos.dart';
import 'package:ivra_app/models/VentasModels/venta_detail_model.dart';
import 'package:ivra_app/models/usuario.dart';
import 'package:ivra_app/utils/color_palette.dart';
import 'package:ivra_app/utils/icon_library.dart';
import 'package:ivra_app/utils/texts.dart';
import 'package:ivra_app/views/Ventas/venta_editar_screen.dart';
import 'package:ivra_app/views/Ventas/venta_registrar_screen.dart';
import 'package:ivra_app/widgets/MyShowDialog.dart';
import 'package:ivra_app/views/Ventas/vista_compra_screen.dart';
import 'package:ivra_app/widgets/MySwipeTileCard.dart';
import 'package:ivra_app/widgets/customSnackBar.dart';
import 'package:ivra_app/widgets/my_textfieldicon.dart';
import 'package:money_formatter/money_formatter.dart';
import 'package:shimmer/shimmer.dart';
import '../../controllers/ProductosController/productoController.dart';
import '../../controllers/VentasController/clientePedido_controller.dart';
import '../../controllers/VentasController/vendedorIDController.dart';
import '../../models/ProductosModels/producto.dart';
import '../../models/VentasModels/CompraDetail.dart';
import '../../models/VentasModels/cliente_pedido_models.dart';
import '../../widgets/ElevatedButton.dart';
import '../../widgets/MyDateUtils.dart';
import '../../widgets/appBar_decoration.dart';
import '../../widgets/customAlertDialog.dart';
import '../../widgets/customNoData.dart';
import '../../widgets/handleException.dart';
import '../../widgets/loadingDialog.dart';
import '../../widgets/outlinedButton.dart';

class VentasScreen extends StatefulWidget{
   const VentasScreen({Key? key,
  }) : super(key:key);
  @override
  _VentasScreen createState() => _VentasScreen();
}

class _VentasScreen extends State<VentasScreen> {
  final navigatorKey = GlobalKey<NavigatorState>();

  TextEditingController _searchController = TextEditingController();
  TextEditingController _dateInitial = TextEditingController();
  TextEditingController _dateFinal = TextEditingController();

  DateTime selected = DateTime.now();
  DateTime initial = DateTime(2000);
  DateTime last = DateTime(2025);

  List<Pedidos> listPedidos = [];
  List<Pedidos> filteredPedido = [];
  List<Producto> listProducto = [];
  List<String> listProductoString = [];
  List<ClientePedido> listClientePedido = [];
  List<String> listClientePedidoString = [];
  bool _isLoading = true;
  int registros = 0;
  String usuario = "", vendedorID = "", usuarioID = "";
  bool listVacia = false;
  double width = 0, height = 0;
  int numero = 0 ;

  CrearCompraProvider crearCompraProvider = CrearCompraProvider();
  void _searchPedidos(){
    final searchterm = _searchController.text.toUpperCase();
    final  filteredPedidos = listPedidos.where((pedido) =>
    (pedido.cliente.toUpperCase().contains(searchterm)) ||
        (pedido.numero.toString().toUpperCase().contains(searchterm))).toList();
    setState(() {filteredPedido = filteredPedidos;});
  }

  final pedidosProvider = PedidosProvider();

  @override
  void initState() {
    super.initState();
    getPedidos(pedidosProvider);
    const timeLimit = Duration(seconds: 10);

    Timer(timeLimit, () {
      if(listPedidos.isEmpty){
        if(!listVacia){
          setState(() {
            _isLoading = false;
          });}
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
    width = MediaQuery.of(context).size.width;height = MediaQuery.of(context).size.height;
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    return Scaffold(
      appBar: myAppBar("Pedidos", IconButton(
        icon: const Icon(IconLibrary.iconAdd),
        onPressed: () async {
          irNuevoPedido();
        },
      ), context),
        backgroundColor: ColorPalette.backgroundSecondaryColor,
        body: RefreshIndicator(
            onRefresh: (() async {
          await getPedidos(pedidosProvider);
          _dateInitial.text = "";
        }), color: ColorPalette.primaryColor,
            child: SingleChildScrollView(child:
            Column(children: [
                Container(padding:const EdgeInsets.symmetric(vertical: 10,horizontal: 10),
                    child: Column(children: [
                      MyTextfieldIcon(labelText: Texts.datesRange, textStyle: const TextStyle(color: ColorPalette.primaryColor),
                        labelStyle: const TextStyle(color: ColorPalette.primaryColor), textController: _dateInitial,
                        colorLineBase: ColorPalette.primaryColor, suffixIcon: const Icon(IconLibrary.iconCalendar, color: ColorPalette.primaryColor,),
                        colorLine: ColorPalette.primaryColor, enabled: false, toUpperCase: false, onTap: () async {
                          _dateInitial.text = "";_dateFinal.text = "";
                          await MyDateUtils.displayDatePicker(context, _dateInitial, selected, initial, last);
                          if(_dateInitial.text != ""){
                            await MyDateUtils.displayDatePicker(context, _dateFinal, selected, initial, last);
                            if(_dateFinal.text != ""){
                              _getDatosByDate(pedidosProvider,_dateInitial.text, _dateFinal.text);
                              _dateInitial.text = "${_dateInitial.text} / ${_dateFinal.text}";
                              setState(() {});
                            }else{
                              getPedidos(pedidosProvider);
                              _dateInitial.text = "";_dateFinal.text = "";
                              setState(() {});
                            }
                          }else{
                            getPedidos(pedidosProvider);
                            _dateInitial.text = "";_dateFinal.text = "";
                            setState(() {});
                          }
                        },
                      ),
                      MyTextfieldIcon(labelText: Texts.searchL, textController:  _searchController,
                        labelStyle: const TextStyle(fontSize: 14, color: ColorPalette.primaryColor),
                        colorLineBase: ColorPalette.primaryColor, suffixIcon: const Icon(IconLibrary.iconSearch,
                          color: ColorPalette.primaryColor,),
                        colorLine: ColorPalette.primaryColor,
                        enabled: true, toUpperCase: true,
                        onChanged: ((String cadena){
                          _searchPedidos();
                        }),)
                    ],)
                ),
                FutureBuilder<List<Pedidos>>(
                  future: getDatos(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: _buildLoadingIndicator(10));
                    } else {
                      final pedidoLista = snapshot.data ?? [];
                      if(listVacia){
                        return Center(child:
                        NoDataWidget(text: Texts.noRoutesAssigned,));
                      }else{
                        if (pedidoLista.isEmpty) {
                          if (_isLoading) {
                            return Center(
                                child: _buildLoadingIndicator(10));
                          } else {
                            return Center(child: NoDataWidget());
                          }
                        } else {
                          return list(context, filteredPedido);
                        }
                      }
                    }
                  },
                ),
                SizedBox(height: MediaQuery.of(context).size.height/3*2, width: MediaQuery.of(context).size.width,)
              ],
            ),)
        )
    );
  }
  Widget list(BuildContext context, List<Pedidos> pedidoList) {
    return SizedBox(height: MediaQuery.of(context).size.height-220,child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: ListView.builder(itemCount: pedidoList.length,itemBuilder:(BuildContext context, int index) {
        return Row(children: [
          myCard(pedidoList[index])
        ],);
      }),));
  }
  Widget myCard(Pedidos pedido){
    return GestureDetector(
      onTap: () async {
          try{
          if(vendedorID=="AFA9C7BE-6741-45CF-BD88-60F53E42E9BD"){
            CustomSnackBar.showWarningSnackBar(context, Texts.noPermissions);
          }else{
            LoadingDialog.showLoadingDialog(context, Texts.loadingData);
            VentaDetailsProvider ventaDetailsProvider = VentaDetailsProvider();
            List<FormaPago> formaPago = await ventaDetailsProvider.getFormaPago(pedido.comprasID);
            String formaPagoString = "${formaPago.first.cFormaPago} ${formaPago.first.descripcion}";

            List<VentaDetails> ventasDetails = await ventaDetailsProvider.getVentaDetail(pedido.comprasID);
            print(formaPagoString);
            List<CompraDetail> listCompraDetail = [];
            for(int i = 0; i<ventasDetails.length; i++){
              listCompraDetail.add(CompraDetail(comprasId: ventasDetails[i].comprasDetailsId, codigo: ventasDetails[i].codigo,
                  productoID: ventasDetails[i].productoId,
                  nombreProducto: ventasDetails[i].nombre, unidadID: ventasDetails[i].unidadId, unidad: ventasDetails[i].unidadMedida,
                  fCaptura: ventasDetails[i].fCaptura,
                  renglon: i, precio: ventasDetails[i].precio, cantidad: ventasDetails[i].p1));
            }
            LoadingDialog.hideLoadingDialog(context);
            Navigator.of(context).push(MaterialPageRoute(builder: (context) => VistaCompraScreen(
              numero: pedido.numero,cliente: pedido.cliente,etapa: pedido.etapa,fecha: pedido.fecha, comprasId: pedido.comprasID,
              referencia: pedido.referencia, total: pedido.total, tipoPedido: pedido.referencia,usuarioId: usuarioID,
              formaPago: formaPagoString, ventasDetails: ventasDetails, listCompraDetail: listCompraDetail,
            )));
          }
          } catch ( e ){
            LoadingDialog.hideLoadingDialog(context);
            CustomSnackBar.showErrorSnackBar(context, Texts.errorGettingData);
            final connectionExceptionHandler = ConnectionExceptionHandler();
            connectionExceptionHandler.handleConnectionException(context, e);
          }
        },
        onLongPress: () async {
        try{
          if (vendedorID == "06E7A12F-EE57-416E-BA69-440A36B2BCD5") {
            if (pedido.etapa == 1) {
              myShowDialog(alertDialogConfirmar(
                  "Liberar pedido", Texts.askReleaseConfirm,
                  "Folio: K${pedido.numero}", () {
                liberarPedido(pedido.comprasID);
                getPedidos(pedidosProvider);
              }), context);
            } else {
              CustomSnackBar.showInfoSnackBar(
                  context, "Este pedido ya fue liberado");
            }
          } else {
            CustomSnackBar.showWarningSnackBar(context, Texts.noPermissions);
          }
        }catch (e){
            CustomSnackBar.showErrorSnackBar(context, Texts.errorGettingData);
            final connectionExceptionHandler = ConnectionExceptionHandler();
            connectionExceptionHandler.handleConnectionException(context, e);
          }
        },
        child: MySwipeTileCard(
            colorBasico: ColorPalette.backgroundColor, colorFondo: ColorPalette.backgroundColor,
            radius: 10, verticalPadding: 5, blur: 1, opacity: 0.35, offset: 1,
            containerB:
            Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              width: width-10,
              child: Column(
                children: <Widget>[
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(crossAxisAlignment: CrossAxisAlignment.start,children: [
                        Row(children: [
                          Row(children: [
                            const Text("Pedido: K",
                              style: TextStyle(color: ColorPalette.primaryColor,
                                  fontSize: 15, fontWeight: FontWeight.bold),),
                            Text(pedido.numero.toString(),)
                          ],),
                          if(pedido.etapa == 5)...[
                            Row(children: [
                              Text("  I(${pedido.nota})", style: TextStyle(fontSize: 10),)
                            ],)
                          ]
                        ],),
                        Row(children: [
                          const Text("Cliente: ", style: TextStyle(
                              color: ColorPalette.primaryColor, fontWeight: FontWeight.bold),),
                          SizedBox(width: width/2-50,child: Text(pedido.cliente),)
                        ],),
                        Row(children: [
                          const Text("Tipo de venta: ", style: TextStyle(
                              color: ColorPalette.primaryColor,
                              fontWeight: FontWeight.bold)),
                          SizedBox(width: width/2-110,child: Text(pedido.referencia),)
                        ],),
                        Row(children: [
                          const Text("Status: ", style:
                          TextStyle(color: ColorPalette.primaryColor, fontWeight: FontWeight.bold)),
                          Container(width: 60,height: 25, decoration:
                          BoxDecoration(color: pedido.etapa == 1? ColorPalette.backgroundColor :
                          pedido.etapa == 2? ColorPalette.greenColor :
                          pedido.etapa == 3? ColorPalette.yellowColor :
                          pedido.etapa == 4? ColorPalette.pinkColor :
                          pedido.etapa == 5? ColorPalette.blueColor2 :
                          pedido.etapa == -1? ColorPalette.redColor : ColorPalette.primaryColor,
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(color: ColorPalette.textColor)
                          ),)
                        ],),
                      ],),
                      Column(crossAxisAlignment: CrossAxisAlignment.start,children: [
                        Row(children: [
                          const Text("Fecha: ", style: TextStyle(color: ColorPalette.primaryColor,
                              fontWeight: FontWeight.bold),),
                          SizedBox(width: width/2-105,child: Text(pedido.fecha.split("T")[0]),)
                        ],),
                        Row(children: [
                          const Text("Hora: ", style: TextStyle(color: ColorPalette.primaryColor,
                              fontWeight: FontWeight.bold),),
                          SizedBox(width: width/2-105,child: Text(pedido.fecha.split("T")[1].substring(0,5)),)
                        ],),
                        Row(children: [
                          const Text("Importe:", style: TextStyle(color: ColorPalette.primaryColor,
                              fontWeight: FontWeight.bold, fontSize: 12)),
                          SizedBox(width: width/2-110,child: Text(MoneyFormatter(amount: pedido.total).output.symbolOnLeft),)
                        ],)
                      ],)
                    ],),
                  const SizedBox(height: 10,),
                ],
              ),
            ),
            onTapLR: () {
              if(vendedorID == "AFA9C7BE-6741-45CF-BD88-60F53E42E9BD"){
                CustomSnackBar.showWarningSnackBar(context, Texts.noPermissions);
              }else{
                //TODO try catch
                if(pedido.etapa == 1){
                  myShowDialog(alertDialogConfirmar("Editar Pedido", Texts.askEditConfirm,"Cliente: ${pedido.cliente}",() async {
                    if(usuario != "" && vendedorID != ""){
                      try {
                        LoadingDialog.showLoadingDialog(context, Texts.loadingData);
                        VentaDetailsProvider ventaDetailsProvider = VentaDetailsProvider();
                        List<FormaPago> formaPago = await ventaDetailsProvider
                            .getFormaPago(pedido.comprasID);
                        String formaPagoString = "${formaPago.first
                            .cFormaPago} ${formaPago.first.descripcion}";
                        List<
                            VentaDetails> ventasDetails = await ventaDetailsProvider
                            .getVentaDetail(pedido.comprasID);
                        List<CompraDetail> listCompraDetail = [];
                        for (int i = 0; i < ventasDetails.length; i++) {
                          listCompraDetail.add(CompraDetail(comprasId: pedido
                              .comprasID,
                              codigo: ventasDetails[i].codigo,
                              productoID: ventasDetails[i].productoId,
                              nombreProducto: ventasDetails[i].nombre,
                              unidadID: ventasDetails[i].unidadId,
                              unidad: ventasDetails[i].unidadMedida,
                              fCaptura: ventasDetails[i].fCaptura,
                              renglon: i,
                              precio: 10,
                              cantidad: 5));
                        }
                        listProducto = [];
                        await getProducto();
                        LoadingDialog.hideLoadingDialog(context);
                        Navigator.pop(context);
                        Navigator.of(context).push(MaterialPageRoute(builder: (
                            context) =>
                            VentaEditarScreen(
                              numero: pedido.numero,
                              cliente: pedido.cliente,
                              etapa: pedido.etapa,
                              fecha: pedido.fecha,
                              comprasId: pedido.comprasID,
                              referencia: pedido.referencia,
                              total: pedido.total,
                              tipoPedido: pedido.referencia,
                              usuarioId: usuarioID,
                              formaPago: formaPagoString,
                              ventasDetails: ventasDetails,
                              listCompraDetail: listCompraDetail,
                              listProducto: listProducto,
                              listProductoString: listProductoString,
                            )));
                      }catch (e) {
                        LoadingDialog.hideLoadingDialog(context);
                        CustomSnackBar.showErrorSnackBar(context, Texts.errorGettingData);
                        final connectionExceptionHandler = ConnectionExceptionHandler();
                        connectionExceptionHandler.handleConnectionException(context, e);
                      }

                    }else{
                      getUsuario();
                    }
                  }), context);
                }else{
                  CustomSnackBar.showWarningSnackBar(context, "No es posible editar este registro");
                }
              }
            }, onTapRL: () {
          if(vendedorID == "AFA9C7BE-6741-45CF-BD88-60F53E42E9BD"){
            CustomSnackBar.showInfoSnackBar(context, Texts.noPermissions);
          }else{
            if(vendedorID== "8DD4D549-28F8-4492-8674-FD6C5AACC8FB" && pedido.etapa == 2){
              myShowDialog(alertDialogConfirmar("Eliminar Pedido", Texts.askConfirm,"Cliente: ${pedido.cliente}",() async {
                eliminarPedido(pedido.comprasID, pedido.etapa.toString());
              }), context);
            }else if(pedido.etapa == 1){
              myShowDialog(alertDialogConfirmar("Eliminar Pedido", Texts.askConfirm,"Cliente: ${pedido.cliente}",() async {
                eliminarPedido(pedido.comprasID, pedido.etapa.toString());
              }), context);
            }else{
              String nombreEtapa = "";
              switch (pedido.etapa){
                case -1:
                  nombreEtapa = "CANCELADO";
                  break;
                case 2:
                  nombreEtapa = "AUTORIZAR CREDITO";
                  break;
                case 3:
                  nombreEtapa = "SURTIR PEDIDO";
                  break;
                case 4:
                  nombreEtapa = "VENDER PEDIDO";
                  break;
                case 5:
                  nombreEtapa = "VENDIDO";
                  break;
                case 6:
                  nombreEtapa = "POR ENTREGAR";
                  break;
                case 7:
                  nombreEtapa = "ENTREGADO";
                  break;
              }
              CustomSnackBar.showWarningSnackBar(context, "No se puede eliminar en status: $nombreEtapa");
            }
          }
        }, containerRL: const Row(children: [
          Icon(IconLibrary.iconDelete, color: ColorPalette.textColor,)
        ],), containerLR: const Row(children: [
          Icon(IconLibrary.iconEdit, color: ColorPalette.textColor,)
        ],)
        ));
  }

  Widget alertDialogConfirmar(String title, String ask, String text,Function() onPressed) {
    return CustomAlertDialog(title: title,
      content: Column(children: [
        Text(ask),
        Text(text)
      ],),
      actions: <Widget>[
        OutlinedButtonIVRA(text: Texts.cancel,
          onPressed: () {Navigator.of(context).pop();},
        ),
        ElevatedButtonIVRA(text: Texts.accept,
          onPressed:onPressed, // Botón de Aceptar
        ),
      ],
    );
  }
  Widget _buildLoadingIndicator(int n) {
    List<Widget> buttonList = List.generate(n, (index) {
      return Card(color: Colors.white,
          borderOnForeground: true, elevation: 10,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Shimmer.fromColors(baseColor: Colors.grey.shade300,
                    highlightColor: Colors.grey.shade100, enabled: true,
                    child: Column(children: [
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(height: 16, margin: const EdgeInsets.fromLTRB(
                              8, 3, 8, 0), width: width/2-30,
                            decoration: BoxDecoration(color: Colors.grey,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ],),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                        Container(height: 16, margin: const EdgeInsets.fromLTRB(
                            8, 3, 8, 0), width: width/2-35, decoration:
                        BoxDecoration(color: Colors.grey, borderRadius: BorderRadius.circular(10),),
                        ),
                        Container(height: 16, margin: const EdgeInsets.fromLTRB(
                            8, 3, 8, 0), width: width/2-35, decoration:
                        BoxDecoration(color: Colors.grey, borderRadius: BorderRadius.circular(10),),
                        ),
                      ],),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(height: 18, margin: const EdgeInsets.fromLTRB(
                              8, 3, 8, 0), width: width/2-35, decoration:
                          BoxDecoration(color: Colors.grey, borderRadius: BorderRadius.circular(10),),
                          ),
                          Container(height: 18, margin: const EdgeInsets.fromLTRB(
                              8, 3, 8, 0), width: width/2-35, decoration:
                          BoxDecoration(color: Colors.grey, borderRadius: BorderRadius.circular(10),),
                          ),
                        ],),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(height: 20, margin: const EdgeInsets.fromLTRB(
                              8, 3, 8, 0), width: width/2-35, decoration:
                          BoxDecoration(color: Colors.grey, borderRadius: BorderRadius.circular(10),),
                          ),
                          Container(height: 20, margin: const EdgeInsets.fromLTRB(
                              8, 3, 8, 0), width: width/2-35, decoration:
                          BoxDecoration(color: Colors.grey, borderRadius: BorderRadius.circular(10),),
                          ),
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
      child: Column(crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.max, children: buttonList,
      ),
    );
  }
  void irAtras() async {Navigator.of(context).pop();}
  Future<bool> mostrarDialogoDeConfirmacion(BuildContext context) async {
    return await showDialog(barrierDismissible: false, context: context,
      builder: (context) {
        return AlertDialog(title: const Text(Texts.alertExit),
          content: const Text(Texts.alertRegistryExit),
          actions: <Widget>[
            OutlinedButtonIVRA(onPressed: () {Navigator.of(context).pop(false);},
              text: "No",
            ),
            ElevatedButtonIVRA(onPressed: () {Navigator.of(context).pop(true);},
              text: "Sí",
            ),
          ],
        );
      },
    );
  }
  Future<List<Pedidos>> getDatos() async {
    try {
      return listPedidos;
    } catch (e) {
      print('${Texts.errorGettingData} : $e');
      return [];
    }
  }
  Future<void> _getDatosByDate(PedidosProvider pedidosProvider,String date1, String date2)async {
    try{
      DateTime fechaBusqueda1 = DateTime.tryParse(date1)!;
      DateTime fechaBusqueda2 = DateTime.tryParse(date2)!;
      List<Pedidos> listPedido  = await pedidosProvider.getPedidosByDate(vendedorID,
        "${fechaBusqueda1.day}-${(fechaBusqueda1.month)}-${fechaBusqueda1.year}",
          "${fechaBusqueda2.day}-${fechaBusqueda2.month}-${fechaBusqueda2.year}");
      listPedidos = listPedido;
      filteredPedido = listPedidos;
      setState(() {});
    }catch(e){
      CustomSnackBar.showErrorSnackBar(context, Texts.errorGettingData);
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
    }
  }
  Future<void> getPedidos(PedidosProvider pedidosProvider) async {
    try {
      await getUsuario();
      if(usuario != "" && vendedorID != ""){
        List<Pedidos> listPedido = await pedidosProvider.getPedidos(vendedorID);
        if(listPedido.isNotEmpty){
          listPedidos = listPedido;
          filteredPedido = listPedidos;
          setState(() {});
        }else{
          listVacia = true;
          setState(() {});
        }
      }
    } catch (e) {
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
    }
  }
  Future<void> getUsuario() async {
    UsuarioProvider usuarioProvider = UsuarioProvider();
    VendedorIDProvider vendedorProvider = VendedorIDProvider();
    Usuario? user = await usuarioProvider.getUsuario();
    vendedorID = await vendedorProvider.getVendedorID(user!.idUsuario!);
    vendedorID = vendedorID.toUpperCase();
    usuario = user.usuario;
    usuarioID = user.idUsuario!;
  }
  Future<void> eliminarPedido(String comprasID, String etapa) async {

    try {
      LoadingDialog.showLoadingDialog(context, Texts.savingData);
      if (usuario != "" && vendedorID != "") {
        bool pedidoCancelado = await crearCompraProvider.postCancelarPedido(
            comprasID, etapa,
            usuario, vendedorID);
        LoadingDialog.hideLoadingDialog(context);
        Navigator.of(context).pop();
        if (pedidoCancelado) {
          CustomSnackBar.showSuccessSnackBar(
              context, "Registro cancelado exitosamente");
          await getPedidos(pedidosProvider);
        } else {
          CustomSnackBar.showErrorSnackBar(
              context, "Error al cancelar el registro");
        }
      } else {
        await getUsuario();
        if (usuario != "" && vendedorID != "") {
          bool pedidoCancelado = await crearCompraProvider.postCancelarPedido(
              comprasID, etapa,
              usuario, vendedorID);
          LoadingDialog.hideLoadingDialog(context);
          Navigator.of(context).pop();
          if (pedidoCancelado) {
            CustomSnackBar.showSuccessSnackBar(
                context, "Registro cancelado exitosamente");
            await getPedidos(pedidosProvider);
          } else {
            CustomSnackBar.showErrorSnackBar(
                context, "Error al cancelar el registro");
          }
        } else {
          CustomSnackBar.showErrorSnackBar(
              context, "Error al cancelar el registro");
        }
      }
    }catch (e){
      Navigator.pop(context); //TODO
      LoadingDialog.hideLoadingDialog(context);
      CustomSnackBar.showErrorSnackBar(context, Texts.errorSavingRoute);
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
    }
  }

  Future<void> liberarPedido(String comprasID) async {

      LoadingDialog.showLoadingDialog(context, Texts.savingData);
      if(usuario != "" && vendedorID != ""){
        bool pedidoLiberado = await pedidosProvider.liberarPedido(comprasID, usuario);
        LoadingDialog.hideLoadingDialog(context);
        Navigator.of(context).pop();
        if(pedidoLiberado){
          CustomSnackBar.showSuccessSnackBar(context, "Registro liberado exitosamente");
        }else{
          CustomSnackBar.showErrorSnackBar(context, "Error al liberar el registro");
        }
      }else{
        await getUsuario();
        if(usuario != ""){
          bool pedidoLiberado = await pedidosProvider.liberarPedido(comprasID, usuario);
          LoadingDialog.hideLoadingDialog(context);
          Navigator.of(context).pop();
          if(pedidoLiberado){
            CustomSnackBar.showSuccessSnackBar(context, "Registro liberado exitosamente");
          }else{
            CustomSnackBar.showErrorSnackBar(context, "Error al liberar el registro");
          }
        }else{
          CustomSnackBar.showErrorSnackBar(context, "Error al liberar el registro");
        }
      }

  }
  Future<void> getProducto() async {
    try {
      ProductoProvider productoProvider = ProductoProvider();
      List<Producto>? producto = await productoProvider.getProducto();
      listProducto = producto;
      listProductoString = producto.map((e) => e.nombre).toList();
      listProductoString.sort((a, b) => a.length.compareTo(b.length));
      listProductoString.remove("");
      setState(() {});
    } catch (e) {
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
    }
  }

  Future<void> getClientePedido() async {
    try {
      ClientePedidoProvider clientePedidoProvider = ClientePedidoProvider();
      listClientePedido = await clientePedidoProvider.getClientePedido(vendedorID);
      listClientePedidoString = listClientePedido.map((e) => e.nombre).toList();
      setState(() {});
    } catch (e) {
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
    }
  }
  Future<void> irNuevoPedido() async {
    try{
      listProducto = []; listClientePedido = [];
      if(usuarioID != "" && vendedorID != "" && usuario != ""){
        LoadingDialog.showLoadingDialog(context, Texts.loadingData);
        await getProducto();
        if(listProducto.isNotEmpty){
          await getClientePedido();
        }
        LoadingDialog.hideLoadingDialog(context);
        if(listProducto.isNotEmpty && listClientePedido.isNotEmpty){
          await Navigator.push(context,MaterialPageRoute(builder:
              (context) =>  VentaRegistrarScreen(
                usuario: usuario,
                vendedorID: vendedorID,
                usuarioID: usuarioID,
                listProducto: listProducto,
                listProductoString: listProductoString,
                listClientePedido: listClientePedido,
                listClientePedidoString: listClientePedidoString,
              )
            )
          );
          await getPedidos(pedidosProvider);
        }else{
          CustomSnackBar.showErrorSnackBar(context, Texts.errorGettingData);
        }
      }else{
        LoadingDialog.showLoadingDialog(context, Texts.loadingData);
        await getUsuario();
        if(usuarioID != "" && vendedorID != "" && usuario != ""){
          await getProducto();
          if(listProducto.isNotEmpty){
            await getClientePedido();
          }
          LoadingDialog.hideLoadingDialog(context);
          if(listProducto.isNotEmpty && listClientePedido.isNotEmpty){
            await Navigator.push(context,MaterialPageRoute(builder:
                (context) =>  VentaRegistrarScreen(usuario: usuario, vendedorID: vendedorID, usuarioID: usuarioID,
              listProducto: listProducto, listProductoString: listProductoString,listClientePedido: listClientePedido,
              listClientePedidoString: listClientePedidoString,)));
            await getPedidos(pedidosProvider);
          }else{
            CustomSnackBar.showErrorSnackBar(context, Texts.errorGettingData);
          }
        }else{
          LoadingDialog.hideLoadingDialog(context);
          CustomSnackBar.showErrorSnackBar(context, Texts.errorGettingData);
        }
      }
    }catch(e){
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
    }
  }

}
