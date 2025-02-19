/*
@autor: Fabrizio Moreno
@contacto: fabriziomm2001@gmail.com
@fecha creación: 08-03-2024
*/
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'package:ivra_app/utils/color_palette.dart';
import 'package:ivra_app/widgets/ElevatedButton.dart';
import 'package:ivra_app/widgets/customAlertDialog.dart';
import 'package:ivra_app/widgets/handleException.dart';
import 'package:ivra_app/utils/texts.dart';
import 'package:ivra_app/models/InventarioModels/ubicacion.dart';
import 'package:ivra_app/widgets/outlinedButton.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../controllers/usuarioProvider.dart';
import '../../models/InventarioModels/MovilReporte.dart';
import '../../utils/icon_library.dart';
import '../../widgets/appBar_decoration.dart';
import '../../widgets/constants.dart';
import '../../widgets/customSnackBar.dart';
import '../../widgets/loadingDialog.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class TabletInventarioHistorico extends StatefulWidget {
  List<MovilReporte> listConteoUno;
  List<MovilReporte> listConteoDos;
  List<MovilReporte> listConteoTres;
  TabletInventarioHistorico({super.key, required this.listConteoTres,
    required this.listConteoUno, required this.listConteoDos});

  @override
  _TabletInventarioHistorico createState() => _TabletInventarioHistorico();
}

class _TabletInventarioHistorico extends State<TabletInventarioHistorico> {

  final connectionExceptionHandler = ConnectionExceptionHandler();
  DateTime now = DateTime.now();
  TextEditingController inputCodeManualyPrimary = TextEditingController();
  TextEditingController inputQuantityManualyPrimary = TextEditingController();
  TextEditingController inputCodePrimary = TextEditingController();
  TextEditingController inputUbicacion = TextEditingController();
  TextEditingController textEditingController = TextEditingController();
  List<String> sugerenciasFiltradas = [];
  List<Ubicacion> ubicacionesWS = [];
  List<MovilReporte> listConteoUno = [], listConteoDos = [], listConteoTres = [], tempListConteoUno = [],
      tempListConteoDos = [], tempListConteoTres = [], listDiferencias = [];
  List<bool> listDepuracionBool = [];
  String material = "", almacenNombre = "",longitud = "", fecha = "",productoID = "",locationID = "",
      almacenID = '', ubicacionSelected = "", usuario = "", folio = "";
  String? fechaInicio2, fechaFin,fechaFin2, fechaFin3;
  late int  stockTotal;
  late double width, fontSize;
  DateTime fechaConsulta = DateTime.now();
  @override
  void initState() {
    listConteoUno = widget.listConteoUno;
    listConteoDos = widget.listConteoDos;
    listConteoTres = widget.listConteoTres;
    almacenNombre = listConteoUno.first.almacen!;
    material = listConteoUno.first.material;
    fecha = listConteoUno.first.fecha!;
    fechaInicio2 = listConteoUno.first.fechaInicio2;
    fechaFin2 = listConteoUno.first.fechaFin2;
    fechaFin3 = listConteoUno.first.terminado;
    tempListConteoUno = List.from(listConteoUno);
    tempListConteoDos = List.from(listConteoDos);
    tempListConteoTres = List.from(listConteoTres);
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    width = MediaQuery.of(context).size.width;
    fontSize = 11*(width/920);
    return WillPopScope(
      onWillPop: () async{
        return await alertConfirmExit();
      },
      child:  Scaffold(
        appBar: myAppBar(Texts.inventoryHistory,
            GestureDetector(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Container(decoration: const BoxDecoration(color: ColorPalette.backgroundColor, borderRadius: BorderRadius.all(Radius.circular(10))),child:
              const Padding(padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5
              ),
                  child: Column(children: [
                    Row(children: [
                      Text(Texts.generateReport, style: TextStyle(color: ColorPalette.primaryColor),),
                      SizedBox(width: 5,),
                      Icon(IconLibrary.iconFile, color: ColorPalette.primaryColor,)
                    ],),
                  ],)),),),onTap: () async {
              showDialog(context: context, builder: (BuildContext context){
                return CustomAlertDialog(title: Texts.generateReport, content: const Text(Texts.wannaGenerateMinute), actions: [
                  OutlinedButtonIVRA(text: Texts.cancel, onPressed: (){
                    Navigator.of(context).pop();
                  }),
                  ElevatedButtonIVRA(onPressed: () async {
                    LoadingDialog.showLoadingDialog(context, Texts.generatingReport);
                    UsuarioProvider usuarioProvider = UsuarioProvider();
                    usuario = await usuarioProvider.getUsuarioNombre();
                    await generarReporte(context);
                    LoadingDialog.hideLoadingDialog(context);
                    Navigator.of(context).pop();
                  }, text: Texts.accept)
                ]);
              });

              //CustomSnackBar.showSuccessSnackBar(context, "Reporte generado con exito");
            },), context),
        body: SingleChildScrollView(
            child: Container(
              constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height,),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  //texto de información material
                  Padding(padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                      buildTextWithStyle(Texts.materials, material),
                      buildTextWithStyle(Texts.storeL, almacenNombre),
                    ],),),
                  Padding(padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                      buildTextWithStyle(Texts.startDate, fecha.split("T")[0]),
                      buildTextWithStyle(Texts.finishDate, fechaFin2.toString().split("T")[0]),
                      buildTextWithStyle(Texts.available, listConteoUno.first.stockTotal.toString()),
                    ],),),
                  Padding(padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 20),
                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                      if(listConteoDos.isEmpty)...[
                        tabla(Texts.countOne, listConteoUno,width/2-40),
                        tabla(Texts.countTwo, listConteoUno,width/2-40),
                      ] else if(listConteoTres.isEmpty && listConteoDos.isNotEmpty)...[
                        tabla(Texts.countOne, listConteoUno,width/2-40),
                        tabla(Texts.countTwo, listConteoDos,width/2-40),
                      ]else ...[
                        tabla(Texts.countOne, listConteoUno,width/3-20),
                        tabla(Texts.countTwo, listConteoDos,width/3-20),
                        tabla(Texts.countThree, listConteoTres,width/3-20),
                      ]
                      //tablaDrag()
                      //buildTextWithStyle(Texts.available, disponible),
                    ],),),
                ],
              ),
            )
        ),
      ),
    );
  }
  Widget tabla(String title, List<MovilReporte> listMovil, double width){
    return SizedBox(child: Column(children: [
      Container(width: width, padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: const BoxDecoration(borderRadius: BorderRadius.vertical(top: Radius.circular(10)), color: ColorPalette.primaryColor,),
          child: Column(children: [
            Text(title, style: const TextStyle(color: ColorPalette.backgroundColor),textAlign: TextAlign.center,),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
              const Text("  Total registrado: ", style: TextStyle(color: ColorPalette.backgroundColor),),
              Text('${listMovil.fold(0.0, (sum, movil) => sum + movil.total_Registrado!).toString()}  ', style: const TextStyle(color: ColorPalette.backgroundColor),textAlign: TextAlign.center,),
            ],),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
              const Text("  Diferencia: ", style: TextStyle(color: ColorPalette.backgroundColor),),
              Text((listMovil.fold(0.0, (sum, movil) => sum + (movil.total_Registrado?? 0.0))
                - (listMovil.first.stockTotal?? 0.0)).toStringAsFixed(2),
                style: const TextStyle(color: ColorPalette.backgroundColor),textAlign: TextAlign.center,),
            ],),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
              const Text("  Usuario: ", style: TextStyle(color: ColorPalette.backgroundColor),),
              Text('${listMovil.first.usuario.toString()}  ', style: const TextStyle(color: ColorPalette.backgroundColor),textAlign: TextAlign.center,),
            ],)
          ],)),
      Container(width: width,height: MediaQuery.of(context).size.height-230,
          decoration: const BoxDecoration(borderRadius: BorderRadius.vertical(bottom: Radius.circular(10)), color: ColorPalette.backgroundSecondaryColor,),
          child: Padding(padding: const EdgeInsets.symmetric(vertical: 1, horizontal: 3),
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                SizedBox(width: width/4-20,
                  child: Text(Texts.materials, textAlign: TextAlign.center,style: TextStyle(fontSize: fontSize),),
                ),
                SizedBox(width: width/4-20,
                  child:  Text(Texts.amountL, textAlign: TextAlign.center,style: TextStyle(fontSize: fontSize),),
                ),
                SizedBox(width: width/4-20,
                  child:  Text(Texts.length, textAlign: TextAlign.center,style: TextStyle(fontSize: fontSize),),
                ),
                SizedBox(width: width/4-20,
                  child:  Text(Texts.location, textAlign: TextAlign.center,style: TextStyle(fontSize: fontSize),),
                ),
              ],),
              SizedBox(height: MediaQuery.of(context).size.height-260,
                child: ListView.builder(itemCount: listMovil.length,
                  itemBuilder: (BuildContext context, int index){
                    return myCard(listMovil[index], width/4-20);
                  },),)
            ],
            ),
          ))
    ],)
    );
  }
  Widget myCard(MovilReporte movilReporte, double width){
    return Card(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10),),
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: Tooltip(message: movilReporte.observaciones,child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
            SizedBox(width: width,
              child: Text(movilReporte.material, textAlign: TextAlign.center, style: TextStyle(color:
              movilReporte.observaciones==""? null:ColorPalette.redColor),),
            ),
            SizedBox(width: width,
              child: Text(movilReporte.codigoUnico.toString(), textAlign: TextAlign.center,),
            ),
            SizedBox(width: width,
              child: Text(movilReporte.cantidad.toString(), textAlign: TextAlign.center,),
            ),
            SizedBox(width: width,
              child: Text(movilReporte.ubicacion, textAlign: TextAlign.center,),
            ),
          ],),),));
  }
  Widget buildTextWithStyle(String label, String value) {
    return Container(
      margin: const EdgeInsets.all(5.0),
      child: RichText(
        text: TextSpan(
          style: DefaultTextStyle.of(context).style,
          children: <TextSpan>[
            TextSpan(
              text: '$label: ',
              style: const TextStyle(
                fontSize: 15,
                decoration: TextDecoration.none,
                color: ColorPalette.primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextSpan(
              text: value,
              style: const TextStyle(
                fontSize: 14,
                decoration: TextDecoration.none,
                color: ColorPalette.secondaryColor,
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
    final month = now.month.toString().padLeft(2,'0');
    final day = now.day.toString().padLeft(2,'0');

    return '$year-$month-$day';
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
  Future<void> generarReporte(BuildContext context) async{
    try{
      if (await Permission.storage.request().isGranted) {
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
                        _buildBox(pw.Text("Reporte de Inventario", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)), context,0,0),
                        _buildBox(pw.Text("Fecha: ${fechaConsulta.year}-${fechaConsulta.month}-${fechaConsulta.day}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)), context,0,5),
                      ]
                  ),
                  pw.SizedBox(height: 30),
                  pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text("Material : ${material}"),
                        pw.Text("Almacen : ${almacenNombre}"),
                      ]
                  ),
                  pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text("Disponible : ${listConteoUno.first.stockTotal.toString()}"),
                      ]
                  ),
                  pw.SizedBox(height: 20),
                  pw.Divider(height: 10, color: PdfColor.fromHex("#193a63")),
                  pw.SizedBox(height: 20),

                  pw.Text("1° Conteo", style: pw.TextStyle(color: PdfColor.fromHex("#193a63"), fontWeight: pw.FontWeight.bold, fontSize: 14),),
                  pw.Row(mainAxisAlignment:  pw.MainAxisAlignment.spaceBetween, children: [
                    pw.Text("Total registrado : ${listConteoUno.fold(0.0, (sum, movil) => sum + movil.total_Registrado!).toString()}",
                      style: pw.TextStyle(color: PdfColor.fromHex("#193a63"), fontSize: 14),),
                    pw.Text("Diferencia : ${(listConteoUno.fold(0.0, (sum, movil) => sum + (movil.total_Registrado?? 0.0))
                      - (listConteoUno.first.stockTotal?? 0.0)).toStringAsFixed(2)}", style: pw.TextStyle(color: PdfColor.fromHex("#193a63"), fontSize: 14),),
                  ]),
                  pw.Row(mainAxisAlignment:  pw.MainAxisAlignment.spaceBetween, children: [
                    pw.Text("Fecha y hora : ${listConteoUno.first.fecha?.split("T")[0]} ${listConteoUno.first.horainicio?.split(".")[0]}",
                      style: pw.TextStyle(color: PdfColor.fromHex("#193a63"), fontSize: 14),),
                  ]),
                  pw.Row(mainAxisAlignment:  pw.MainAxisAlignment.spaceBetween, children: [
                    pw.Text("Usuario : ${listConteoUno.first.usuario.toString()}",
                      style: pw.TextStyle(color: PdfColor.fromHex("#193a63"), fontSize: 14),),
                  ]),
                  pw.SizedBox(height: 10),
                  for(int i = 0; i < listConteoUno.length; i ++) ...[
                    pw.Row(mainAxisAlignment:  pw.MainAxisAlignment.spaceBetween, children: [
                      pw.Text("Cantidad de rollos : ${listConteoUno[i].codigoUnico}"),
                      pw.Text("Longitud : ${listConteoUno[i].cantidad}"),
                    ]),
                    pw.SizedBox(height: 10),
                    pw.Row(mainAxisAlignment:  pw.MainAxisAlignment.spaceBetween, children: [
                      pw.Text("Total : ${(listConteoUno[i].cantidad*listConteoUno[i].codigoUnico!)}"),
                      pw.Text("Ubicación : ${listConteoUno[i].ubicacion}"),
                    ]),
                    pw.SizedBox(height: 10),
                    pw.Row(mainAxisAlignment:  pw.MainAxisAlignment.spaceBetween, children: [
                      pw.Text("Observaciones : ${listConteoUno[i].observaciones== ""?
                      "Sin observaciones" : listConteoUno[i].observaciones}")
                    ]),
                    pw.SizedBox(height: 10),
                    pw.Divider(height:2, color: PdfColor.fromHex("#000000")),
                  ],
                  pw.SizedBox(height: 15),

                  if(listConteoDos.isNotEmpty)...[
                    pw.Text("2° Conteo", style: pw.TextStyle(color: PdfColor.fromHex("#193a63"), fontWeight: pw.FontWeight.bold, fontSize: 14),),
                    pw.Row(mainAxisAlignment:  pw.MainAxisAlignment.spaceBetween, children: [
                      pw.Text("Total registrado : ${listConteoDos.fold(0.0, (sum, movil) => sum + movil.total_Registrado!).toString()}",
                        style: pw.TextStyle(color: PdfColor.fromHex("#193a63"), fontSize: 14),),
                      pw.Text("Diferencia : ${(listConteoDos.fold(0.0, (sum, movil) => sum + (movil.total_Registrado?? 0.0))
                          - (listConteoDos.first.stockTotal?? 0.0)).toStringAsFixed(2)}", style: pw.TextStyle(color: PdfColor.fromHex("#193a63"), fontSize: 14),),
                    ]),
                    pw.Row(mainAxisAlignment:  pw.MainAxisAlignment.spaceBetween, children: [
                      pw.Text("Fecha y hora : ${listConteoUno.first.fechaInicio2?.split("T")[0]} ${listConteoUno.first.horafin?.split(".")[0]}",
                        style: pw.TextStyle(color: PdfColor.fromHex("#193a63"), fontSize: 14),),
                    ]),
                    pw.Row(mainAxisAlignment:  pw.MainAxisAlignment.spaceBetween, children: [
                      pw.Text("Usuario : ${listConteoDos.first.usuario.toString()}",
                        style: pw.TextStyle(color: PdfColor.fromHex("#193a63"), fontSize: 14),),
                    ]),
                    pw.SizedBox(height: 10),
                    for(int i = 0; i < listConteoDos.length; i ++) ...[
                      pw.Row(mainAxisAlignment:  pw.MainAxisAlignment.spaceBetween, children: [
                        pw.Text("Cantidad de rollos : ${listConteoDos[i].codigoUnico}"),
                        pw.Text("Longitud : ${listConteoDos[i].cantidad}"),
                      ]),
                      pw.SizedBox(height: 10),
                      pw.Row(mainAxisAlignment:  pw.MainAxisAlignment.spaceBetween, children: [
                        pw.Text("Total : ${(listConteoDos[i].cantidad*listConteoDos[i].codigoUnico!)}"),
                        pw.Text("Ubicación : ${listConteoDos[i].ubicacion}"),
                      ]),
                      pw.SizedBox(height: 10),
                      pw.Row(mainAxisAlignment:  pw.MainAxisAlignment.spaceBetween, children: [
                        pw.Text("Observaciones : ${listConteoDos[i].observaciones== ""?
                        "Sin observaciones" : listConteoDos[i].observaciones}")
                      ]),
                      pw.SizedBox(height: 10),
                      pw.Divider(height: 2, color: PdfColor.fromHex("#000000")),
                    ],
                  ] else...[
                    for(int i = 0; i < listConteoUno.length; i ++) ...[
                      pw.Text("2° Conteo", style: pw.TextStyle(color: PdfColor.fromHex("#193a63"), fontWeight: pw.FontWeight.bold, fontSize: 14),),
                      pw.Row(mainAxisAlignment:  pw.MainAxisAlignment.spaceBetween, children: [
                        pw.Text("Total registrado : ${listConteoUno.fold(0.0, (sum, movil) => sum + movil.total_Registrado!).toString()}",
                          style: pw.TextStyle(color: PdfColor.fromHex("#193a63"), fontSize: 14),),
                        pw.Text("Diferencia : ${(listConteoUno.fold(0.0, (sum, movil) => sum + (movil.total_Registrado?? 0.0))
                          - (listConteoUno.first.stockTotal?? 0.0)).toStringAsFixed(2)}", style: pw.TextStyle(color: PdfColor.fromHex("#193a63"), fontSize: 14),),
                      ]),
                      pw.Row(mainAxisAlignment:  pw.MainAxisAlignment.spaceBetween, children: [
                        pw.Text("Fecha y hora : ${listConteoUno.first.fechaInicio2?.split("T")[0]} ${listConteoUno.first.horafin?.split(".")[0]}",
                          style: pw.TextStyle(color: PdfColor.fromHex("#193a63"), fontSize: 14),),
                      ]),
                      pw.Row(mainAxisAlignment:  pw.MainAxisAlignment.spaceBetween, children: [
                        pw.Text("Usuario : ${listConteoUno.first.usuario.toString()}",
                          style: pw.TextStyle(color: PdfColor.fromHex("#193a63"), fontSize: 14),),
                      ]),
                      pw.SizedBox(height: 10),
                      pw.Row(mainAxisAlignment:  pw.MainAxisAlignment.spaceBetween, children: [
                        pw.Text("Cantidad de rollos : ${listConteoUno[i].codigoUnico}"),
                        pw.Text("Longitud : ${listConteoUno[i].cantidad}"),
                      ]),
                      pw.SizedBox(height: 10),
                      pw.Row(mainAxisAlignment:  pw.MainAxisAlignment.spaceBetween, children: [
                        pw.Text("Total : ${(listConteoUno[i].cantidad*listConteoUno[i].codigoUnico!)}"),
                        pw.Text("Ubicación : ${listConteoUno[i].ubicacion}"),
                      ]),
                      pw.SizedBox(height: 10),
                      pw.Row(mainAxisAlignment:  pw.MainAxisAlignment.spaceBetween, children: [
                        pw.Text("Observaciones : ${listConteoUno[i].observaciones== ""?
                        "Sin observaciones" : listConteoUno[i].observaciones}")
                      ]),
                      pw.SizedBox(height: 10),
                      pw.Divider(height: 2, color: PdfColor.fromHex("#000000")),
                    ],
                  ],
                  if(listConteoTres.isNotEmpty)...[
                    pw.SizedBox(height: 15),
                    pw.Text("3° Conteo", style: pw.TextStyle(color: PdfColor.fromHex("#193a63"), fontWeight: pw.FontWeight.bold, fontSize: 14),),
                    pw.Row(mainAxisAlignment:  pw.MainAxisAlignment.spaceBetween, children: [
                      pw.Text("Total registrado : ${listConteoTres.fold(0.0, (sum, movil) => sum + movil.total_Registrado!).toString()}",
                        style: pw.TextStyle(color: PdfColor.fromHex("#193a63"), fontSize: 14),),
                      pw.Text("Diferencia : ${(listConteoTres.fold(0.0, (sum, movil) => sum + (movil.total_Registrado?? 0.0))
                        - (listConteoTres.first.stockTotal?? 0.0)).toStringAsFixed(2)}", style: pw.TextStyle(color: PdfColor.fromHex("#193a63"), fontSize: 14),),
                    ]),
                    pw.Row(mainAxisAlignment:  pw.MainAxisAlignment.spaceBetween, children: [
                      pw.Text("Fecha y hora : ${listConteoUno.first.fechaFin2?.split("T")[0]} ${listConteoUno.first.horaFin2?.split(".")[0]}",
                        style: pw.TextStyle(color: PdfColor.fromHex("#193a63"), fontSize: 14),),
                    ]),
                    pw.Row(mainAxisAlignment:  pw.MainAxisAlignment.spaceBetween, children: [
                      pw.Text("Usuario : ${listConteoTres.first.usuario.toString()}",
                        style: pw.TextStyle(color: PdfColor.fromHex("#193a63"), fontSize: 14),),
                    ]),
                    pw.SizedBox(height: 10),
                    for(int i = 0; i < listConteoTres.length; i ++) ...[
                      pw.Row(mainAxisAlignment:  pw.MainAxisAlignment.spaceBetween, children: [
                        pw.Text("Cantidad de rollos : ${listConteoTres[i].codigoUnico}"),
                        pw.Text("Longitud : ${listConteoTres[i].cantidad}"),
                      ]),
                      pw.SizedBox(height: 10),
                      pw.Row(mainAxisAlignment:  pw.MainAxisAlignment.spaceBetween, children: [
                        pw.Text("Total : ${(listConteoTres[i].cantidad*listConteoTres[i].codigoUnico!)}"),
                        pw.Text("Ubicación : ${listConteoTres[i].ubicacion}"),
                      ]),
                      pw.SizedBox(height: 10),
                      pw.Row(mainAxisAlignment:  pw.MainAxisAlignment.spaceBetween, children: [
                        pw.Text("Observaciones : ${listConteoTres[i].observaciones== ""?
                        "Sin observaciones" : listConteoTres[i].observaciones}")
                      ]),
                      pw.SizedBox(height: 10),
                      pw.Divider(height: 2, color: PdfColor.fromHex("#000000")),
                    ],
                  ],
                  pw.SizedBox(height: 15),
                  pw.Text("Generado por : ${usuario}", style: pw.TextStyle(color: PdfColor.fromHex("#193a63"), fontWeight: pw.FontWeight.bold, fontSize: 14),),
                ]
            )
          ];
        }));

        String nombre = "Reporte de Inventario${fechaConsulta.year}_${fechaConsulta.month}_${fechaConsulta.day}";
        String path = pathDefault;
        final file = File(path+ nombre +  listConteoUno.first.material +".pdf");
        await file.writeAsBytes(await pdf.save());
        print("Path : " + path);

        CustomSnackBar.showSuccessSnackBar(context, "Reporte generado con exito en la ruta \"Documents/\"");
      }
    }catch(error){
      print(error);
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
}
