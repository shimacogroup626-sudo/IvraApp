

import 'dart:io';

import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ivra_app/models/VentasModels/venta_detail_model.dart';
import 'package:ivra_app/utils/icon_library.dart';
import 'package:ivra_app/utils/texts.dart';
import 'package:ivra_app/views/Ventas/venta_editar_screen.dart';
import 'package:ivra_app/widgets/MyShowDialog.dart';
import 'package:ivra_app/widgets/loadingDialog.dart';
import 'package:ivra_app/widgets/myTextFormField_widwets.dart';
import 'package:pdf/pdf.dart';
import 'package:money_formatter/money_formatter.dart';

import '../../controllers/ProductosController/productoController.dart';
import '../../models/ProductosModels/producto.dart';
import '../../models/VentasModels/CompraDetail.dart';
import '../../utils/color_palette.dart';
import '../../widgets/ElevatedButton.dart';
import '../../widgets/appBar_decoration.dart';
import '../../widgets/constants.dart';
import '../../widgets/customAlertDialog.dart';
import '../../widgets/customSnackBar.dart';
import '../../widgets/handleException.dart';
import '../../widgets/my_button_decoration.dart';
import '../../widgets/outlinedButton.dart';
import 'package:pdf/widgets.dart' as pw;

class VistaCompraScreen extends StatefulWidget{
  int numero, etapa;
  double total;
  List<VentaDetails> ventasDetails;
  List<CompraDetail> listCompraDetail;
  String comprasId,usuarioId, formaPago,referencia,tipoPedido, fecha, cliente;
   VistaCompraScreen({super.key, required this.comprasId,
    required this.numero, required this.cliente, required this.referencia,
    required this.etapa, required this.fecha, required this.total, required this.listCompraDetail,
    required this.usuarioId,required this.tipoPedido, required this.formaPago, required this.ventasDetails
   });
  @override
    _VistaCompraScreen createState() => _VistaCompraScreen();
}

class _VistaCompraScreen extends State<VistaCompraScreen>{

  double width = 0, height = 0 ;
  DateTime selected = DateTime.now();

  int numero = 0;
  String  cliente = "";
  String  referencia = "";
  int     etapa = 0 ;
  String  fecha = "";
  String  hora = "";
  double  importe = 0, _total = 0.0 ;
  String usuario = "";
  String vendedorID = "";
  String usuarioID = "";

  MoneyFormatter fmfImporte = MoneyFormatter(amount: 0.00);
  String
  empresaId ="",      documentoId ="",    estapa ="",
  fechaRegistro ="",  comprasId ="",      clienteId ="",
  usuarioId ="",      tipoDocumento ="",  factura ="",
  formaPago ="",      tipoPedido ="",     observaciones ="",
  fechaEntrega ="" ,  almacenId ="",      cajaId ="",
  monedaId ="",       razonCadenaId ="",  piezas="",
  diasCredito ="",    venta ="",          razonSocial ="",
  moneda ="";


  List<CompraDetail> listCompraDetail = [];
  List<VentaDetails> ventasDetails = [];
  List<String> listProductoString = [];
  List<Producto> listProducto = [];

  final TextEditingController _serieController = TextEditingController();
  final TextEditingController _clienteController = TextEditingController();
  final TextEditingController _facturaController = TextEditingController();
  final TextEditingController _observacionesController = TextEditingController();
  final TextEditingController _tipoDocumentoController = TextEditingController();
  final TextEditingController _formaDePagoController = TextEditingController();
  final TextEditingController _tipoPedidoController = TextEditingController();
  final TextEditingController _facturaAMenoresController = TextEditingController();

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
      appBar: myAppBar("Visualizar venta", etapa==1?GestureDetector(child: Padding(padding:
      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Container(decoration: const BoxDecoration(color: ColorPalette.backgroundColor, borderRadius: BorderRadius.all(Radius.circular(10))),child:
        const Padding(padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5
        ),
            child: Column(children: [
              Row(children: [
                Text("Editar ", style: TextStyle(color: ColorPalette.primaryColor),),
                Icon(IconLibrary.iconEdit, color: ColorPalette.primaryColor,)
              ],),
            ],)),),),onTap: (){


        myShowDialog(alertDialogConfirmar("Editar pedido", () async {
          listProducto = [];
          try {
            LoadingDialog.showLoadingDialog(context, Texts.loadingData);
            await getProducto();
            LoadingDialog.hideLoadingDialog(context);
            Navigator.pop(context);
            if (listProducto.isNotEmpty) {
              Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (context) =>
                      VentaEditarScreen(comprasId: comprasId,
                        numero: numero,
                        cliente: cliente,
                        referencia: referencia,
                        etapa: etapa,
                        fecha: fecha,
                        total: _total,
                        listCompraDetail: listCompraDetail,
                        usuarioId: usuarioId,
                        tipoPedido: tipoPedido,
                        formaPago: formaPago,
                        ventasDetails: ventasDetails,
                        listProducto: listProducto,
                        listProductoString: listProductoString,)));
            }
          }catch(e){
            LoadingDialog.hideLoadingDialog(context);
            final connectionExceptionHandler = ConnectionExceptionHandler();
            connectionExceptionHandler.handleConnectionException(context, e);
          }

        }), context);
      },): null, context),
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
  Future<void> getProducto() async {
    try {
      ProductoProvider productoProvider = ProductoProvider();
      List<Producto>? producto = await productoProvider.getProducto();
      listProducto = producto;
      listProductoString = producto.map((e) => e.nombre).toList();
      setState(() {});
    } catch (e) {
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
    }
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
                MyTextFormField(labelText: 'Observaciónes', enabled: false,
                  textController: _observacionesController,
                  suffixIcon: const Icon(IconLibrary.iconCheck,
                      color: ColorPalette.primaryColor
                  ),
                  textStyle: const TextStyle(color: ColorPalette.textColor),
                  colorLine: ColorPalette.secondaryColor,
                  labelStyle: const TextStyle(color: ColorPalette.primaryColor),
                ),
                const SizedBox(height: 5,),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                ),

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
                  const SizedBox(),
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
                prefixIcon: null, onTap: () async {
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
                  }catch (e) {
                    LoadingDialog.hideLoadingDialog(context);
                    final connectionExceptionHandler = ConnectionExceptionHandler();
                    connectionExceptionHandler.handleConnectionException(context, e);
                  }
                    },),
                    context);
                },
              ),
            ],),
          const SizedBox(height: 5,),
        ],
      ),
    );
  }
  Widget myCard(CompraDetail compraDetail ){
    return Card(elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10),),
      child: Padding( padding:  const EdgeInsets.symmetric (horizontal:  10, vertical: 5),
       child: Column(crossAxisAlignment: CrossAxisAlignment.start,
         children: [
           const Row(children: [
             Text("MATERIAL: ", style: TextStyle(color: ColorPalette.primaryColor,
                 fontSize: 15, fontWeight: FontWeight.bold
             ),),
           ]),
           const SizedBox(height: 5,),
           SizedBox(width: width/3*2.5-30,// height: MediaQuery.of(context).size.width/ 4*3 -20
             child: Text(compraDetail.nombreProducto),
           ),
           const SizedBox( height: 5,),
           Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
             children: [
               Column(crossAxisAlignment: CrossAxisAlignment.start,children: [
                 const Text("CÓDIGO: ", style: TextStyle(color: ColorPalette.primaryColor, fontSize: 15,
                     fontWeight: FontWeight.bold),),
                 Text(compraDetail.codigo.toString()),
               ],),
               Column(crossAxisAlignment: CrossAxisAlignment.start,children: [
                 const Text("CANTIDAD: ", style: TextStyle(color: ColorPalette.primaryColor,
                     fontWeight: FontWeight.bold),),
                 Text(compraDetail.cantidad.toString()),
               ],),
               Column(crossAxisAlignment: CrossAxisAlignment.start,children: [
                 const Text("PRECIO: ", style: TextStyle(color: ColorPalette.primaryColor,
                     fontWeight: FontWeight.bold),),
                 Text(compraDetail.precio.toString())
               ],)
             ],),
         ],),
        ),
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
     _facturaController.text = razonSocial;
     _facturaAMenoresController.text = factura;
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
      String nombre = "reporte_de_venta${ fecha.split("T")[0]+cliente }";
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
    return pw.Container(height: 80, width: 150,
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

}