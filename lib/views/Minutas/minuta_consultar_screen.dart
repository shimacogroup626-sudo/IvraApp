/*
@autor: Fabrizio Moreno Mejía
@contacto: fabriziomm2001@gmail.com
@fecha creación: 18-10-2023
 */
import 'dart:async';
import 'dart:io';

import 'package:animations/animations.dart';
import 'package:expandable/expandable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:ivra_app/controllers/MinutasControllers/acuerdoController.dart';
import 'package:ivra_app/controllers/MinutasControllers/asistenteController.dart';
import 'package:ivra_app/controllers/MinutasControllers/temaController.dart';
import 'package:ivra_app/controllers/usuarioProvider.dart';
import 'package:ivra_app/models/MinutasModels/acuerdo.dart';
import 'package:ivra_app/models/MinutasModels/asistenteMinuta.dart';
import 'package:ivra_app/models/MinutasModels/tema.dart';
import 'package:ivra_app/widgets/constants.dart';
import 'package:ivra_app/widgets/customAlertDialog.dart';
import 'package:ivra_app/widgets/customSnackBar.dart';
import 'package:ivra_app/widgets/header_decoration.dart';
import 'package:ivra_app/widgets/loadingDialog.dart';
import 'package:flutter/material.dart';
import 'package:ivra_app/controllers/MinutasControllers/reunionInfoController.dart';
import 'package:ivra_app/utils/color_palette.dart';
import 'package:ivra_app/utils/icon_library.dart';
import 'package:ivra_app/views/Minutas/minuta_reunion_detalle.dart';
import 'package:ivra_app/widgets/MyDateUtils.dart';
import 'package:ivra_app/widgets/customExpandable.dart';
import 'package:ivra_app/widgets/my_button_decoration.dart';
import 'package:ivra_app/widgets/my_textfieldicon.dart';
import 'package:ivra_app/widgets/outlinedButton.dart';
import 'package:shimmer/shimmer.dart';

import '../../models/MinutasModels/reunionInfo.dart';
import '../../utils/texts.dart';
import '../../widgets/ElevatedButton.dart';
import '../../widgets/customNoData.dart';
import '../../widgets/handleException.dart';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class MinutaConsultarScreen extends StatefulWidget{
  const MinutaConsultarScreen({Key? key,
  }) : super(key:key);
  @override
  _MinutaConsultarScreen createState() => _MinutaConsultarScreen();
}

class _MinutaConsultarScreen extends State<MinutaConsultarScreen> {
  final transitionType = ContainerTransitionType.fade;
  final fechaController1 = TextEditingController();
  final fechaController2 = TextEditingController();
  final buscadorController = TextEditingController();

  List<ReunionInfo> reunionList = [];
  List<ReunionInfo> tempReunionList = [];

  ///Date
  DateTime selected = DateTime.now();
  DateTime initial = DateTime(2000);
  DateTime last = DateTime(2025);
  bool expand = true;
  int registros = 0;
  bool _isLoading = true;
  UsuarioProvider usuarioProvider = UsuarioProvider();
  String usuario = "";

  final reunionProvider = ReunionInfoProvider();

  DateTime fechaConsulta = DateTime.now();
  @override
  void initState() {
    super.initState();
    getMinutasReunion(reunionProvider);
    const timeLimit = Duration(seconds: 10);
    Timer(timeLimit, () {
      if(reunionList.isEmpty){
        setState(() {
          _isLoading = false;
        });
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
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    return Scaffold(
      backgroundColor: ColorPalette.primaryColor,
      body: RefreshIndicator(onRefresh: (() async {
        await getMinutasReunion(reunionProvider);
      }),color: ColorPalette.primaryColor, child: ListView(
          children:[
            Column(children: [
                Container(color: ColorPalette.backgroundSecondaryColor,
                  child: Column(
                    children: [HeaderDecoration(width: MediaQuery.of(context).size.width, title: Texts.existingMinute, top: 10,),
                      Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
                        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("${Texts.records}: $registros"),
                            MyButton(colorButton: ColorPalette.primaryColor,
                              colorText: ColorPalette.backgroundColor, borderRadius: 15,
                              prefixIcon: null, suffixIcon:const Icon(Icons.picture_as_pdf_outlined, color: ColorPalette.backgroundColor,),margin: 5,
                              onTap: (() async {
                                if(tempReunionList.isNotEmpty){
                                  showDialog(context: context, builder: (BuildContext context){
                                    return CustomAlertDialog(title: Texts.generateReport, content: const Text(Texts.wannaGenerateMinute), actions: [
                                      OutlinedButtonIVRA(text: Texts.cancel, onPressed: (){
                                        Navigator.of(context).pop();
                                      }),
                                      ElevatedButtonIVRA(onPressed: () async {
                                        LoadingDialog.showLoadingDialog(context, Texts.generatingReport);
                                        await generarReporte();
                                        LoadingDialog.hideLoadingDialog(context);
                                        Navigator.of(context).pop();
                                      }, text: Texts.accept)
                                    ]);
                                  });
                                }else{
                                  CustomSnackBar.showInfoSnackBar(context, Texts.notFindRegistryReport);
                                }
                              }),padding: 10,text: Texts.generateReport,)
                          ],
                        ),
                      ),

                      Padding(padding: const EdgeInsets.symmetric(horizontal: 15), child:
                      MyExpandable(header: const Padding(padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10), child:
                          Row(children: [
                            Icon(IconLibrary.iconSearch, color: ColorPalette.backgroundColor,),
                            SizedBox(width: 10,),
                            Text(Texts.searchL, style: TextStyle(color: ColorPalette.backgroundColor),),
                          ],)),
                        expanded: Padding(padding: const EdgeInsets.only(left: 10, bottom: 10),
                          child: Column(mainAxisSize: MainAxisSize.max,
                            children: [
                              Row(children: [
                                const Text('${Texts.date}: ', style: TextStyle(color: ColorPalette.backgroundColor),),
                                SizedBox(width: 200,child:
                                MyTextfieldIcon(labelText: Texts.datesRange, textStyle: const TextStyle(color: ColorPalette.backgroundColor),
                                  labelStyle: const TextStyle(color: ColorPalette.backgroundColor), textController: fechaController1,
                                  colorLineBase: ColorPalette.thirdColor, suffixIcon: const Icon(IconLibrary.iconCalendar, color: ColorPalette.thirdColor,),
                                  colorLine: ColorPalette.backgroundColor, enabled: false, toUpperCase: false, onTap: () async {
                                    fechaController1.text = "";fechaController2.text = "";
                                    await MyDateUtils.displayDatePicker(context, fechaController1, selected, initial, last);
                                    if(fechaController1.text != ""){
                                      await MyDateUtils.displayDatePicker(context, fechaController2, selected, initial, last);
                                      if(fechaController2.text != ""){
                                        getMinutasPorFecha("");
                                        //getMinutasPorFecha(fechaController1.text, fechaController2.text);
                                        fechaController1.text = "${fechaController1.text} / ${fechaController2.text}";
                                        getMinutasPorFecha(fechaController1.text);
                                        setState(() {});
                                      }else{
                                        getMinutasPorFecha("");
                                        fechaController1.text = "";fechaController2.text = "";
                                        getMinutasKey(buscadorController.text.toLowerCase());
                                      }
                                    }else{
                                      getMinutasPorFecha("");
                                      fechaController1.text = "";fechaController2.text = "";
                                      getMinutasKey(buscadorController.text.toLowerCase());
                                      setState(() {});
                                    }
                                  },
                                ),
                                )
                              ]),
                              Row(children: [
                                const Text('${Texts.seeker}: ', style: TextStyle(color: ColorPalette.backgroundColor),),
                                SizedBox(width: 200,child:
                                MyTextfieldIcon(labelText: Texts.searchL,
                                  labelStyle: const TextStyle(color: ColorPalette.backgroundColor), textController: buscadorController,colorLineBase: ColorPalette.thirdColor,
                                  colorLine: ColorPalette.backgroundColor, enabled: true, toUpperCase: false, textStyle:  const TextStyle(color: ColorPalette.backgroundColor),
                                  suffixIcon: const Icon(IconLibrary.iconFilter , color: ColorPalette.thirdColor,),
                                  onChanged: ((String cadena){
                                    getMinutasKey(cadena.toLowerCase());
                                    setState(() {});
                                    if(cadena == "" && fechaController1.text != ""){
                                      getMinutasPorFecha(fechaController1.text);
                                      setState(() {});
                                    }
                                  }),
                                ),
                                )
                              ]),
                            ],
                          ),
                        ),
                        backgroundColor:  ColorPalette.primaryColor,
                        theme: const ExpandableThemeData(iconColor: ColorPalette.backgroundColor,),
                      )
                      ),
                      const SizedBox(height: 10,),
                      Container(color: ColorPalette.primaryColor,
                        child: Row(children:[Padding(padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 5),
                            child: Text(Texts.minutes.toUpperCase(), style: const TextStyle(color: ColorPalette.backgroundColor),),)
                        ]),
                      ),
                      SizedBox(height: MediaQuery.of(context).size.height-150,
                        child: FutureBuilder<List<ReunionInfo>>(
                          future: getDatos(),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState == ConnectionState.waiting) {
                              return Center(child: _buildLoadingIndicator(10));
                            } else {
                              final reunionLista = snapshot.data ?? [];
                              if (reunionLista.isEmpty) {
                                if(_isLoading){
                                  return Center(child: _buildLoadingIndicator(10));
                                }else{
                                  return Center(child: NoDataWidget());
                                }
                              } else {
                                if(tempReunionList.isNotEmpty && (buscadorController.text != "" || fechaController1.text != "")){
                                  return list(context, tempReunionList);
                                }else if(tempReunionList.isEmpty && (buscadorController.text != "" || fechaController1.text != "")){
                                  return list(context, tempReunionList);
                                }
                                return list(context, reunionLista);
                              }
                            }
                          },
                        ),
                      )
                    ],
                  ),
                )
              ],
            )
          ]
      ),)
    );
  }
  Widget list(BuildContext context, List<ReunionInfo> reunionList){
    return ListView.builder(
      itemCount: reunionList.length,
      itemBuilder: (context, index) => Padding(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child:OpenContainer(
            closedShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)
            ),
            transitionType: transitionType,
            transitionDuration: const Duration(seconds: 2),
            openBuilder: (context, _) => MinutaReunionDetalleScreen(reunionID: reunionList[index].reunionID,
                lugar: reunionList[index].lugar, elaboro: reunionList[index].nombreCompleto,
                fecha: reunionList[index].fecha, horaI:  reunionList[index].horaInicio, horaF:  reunionList[index].horaFin
            ),
            closedBuilder: (context, VoidCallback openContainer) => Padding(padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
              child: myCard(reunionList[index]),
            )
        ))
    );
  }
  Widget myCard(ReunionInfo reunionList){
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
          Row(children: [
            const Text("${Texts.num}: ",
              style: TextStyle(color: ColorPalette.primaryColor, fontSize: 15, fontWeight: FontWeight.bold),),
            Text(reunionList.reunionID.toString(),)
          ],),
          Row(children: [
            const Text("${Texts.date}: ",
              style: TextStyle(color: ColorPalette.secondaryColor, fontSize: 15, fontWeight: FontWeight.bold),),
            Text(reunionList.fecha,)
          ],),
        ],),
        const Row(children: [
          Text("${Texts.summoned}:", style: TextStyle(color: ColorPalette.primaryColor,fontWeight: FontWeight.bold),),
        ],),
        Row(children: [
          Flexible(child: Text(reunionList.nombreCompleto)),
        ]),
        Row(children: [
          const Text("${Texts.place}: ", style: TextStyle(color: ColorPalette.primaryColor,fontWeight: FontWeight.bold)),
          Text(reunionList.lugar),
        ],),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Row(children: [
            const Text("${Texts.startHour}: ", style: TextStyle(color: ColorPalette.primaryColor,fontWeight: FontWeight.bold)),
            Text(reunionList.horaInicio.substring(0,5)),
          ],),
          Row(children: [
            const Text("${Texts.finishHour}: ", style: TextStyle(color: ColorPalette.primaryColor,fontWeight: FontWeight.bold)),
            Text(reunionList.horaFin.substring(0,5)),
          ],)
        ],)
      ],
    );
  }
  Widget _buildLoadingIndicator(int n) {
    List<Widget> buttonList = List.generate(n, (index) {
      return Card(
          color: Colors.white,
          borderOnForeground: true,
          elevation: 10,
          child: Padding(padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
              Shimmer.fromColors(
              baseColor: Colors.grey.shade300,
                highlightColor: Colors.grey.shade100,
                enabled: true,
                child: Column(children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                    Container(
                      height: 14, margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
                      width: 100, decoration:
                    BoxDecoration(
                      color: Colors.grey,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    ),
                    Container(
                      height: 14, margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
                      width: 110, decoration:
                    BoxDecoration(
                      color: Colors.grey,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    )
                  ],),
                  Row(children: [
                    Container(
                      height: 14, margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
                      width: 80, decoration:
                    BoxDecoration(
                      color: Colors.grey,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    ),
                  ],),
                  Row(children: [
                    Container(
                      height: 14, margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
                      width: 270, decoration:
                    BoxDecoration(
                      color: Colors.grey,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    ),
                  ],),
                  Row(children: [
                    Container(
                      height: 14, margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
                      width: 150, decoration:
                    BoxDecoration(
                      color: Colors.grey,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    ),
                  ],),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                    Container(
                      height: 14, margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
                      width: 120, decoration:
                    BoxDecoration(
                      color: Colors.grey,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    ),
                    Container(
                      height: 14, margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
                      width: 120, decoration:
                    BoxDecoration(
                      color: Colors.grey,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    )
                  ],
                  ),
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
  void getMinutasKey(String cadena){
    List<ReunionInfo> list = [];
    if(cadena != ""){
      if(tempReunionList.isEmpty){
        for(int i = 0; i < reunionList.length; i++){
          if(reunionList[i].nombreCompleto.toLowerCase().contains(cadena) || reunionList[i].lugar.toLowerCase().contains(cadena)
              || reunionList[i].fecha.toLowerCase().contains(cadena)
          ){
            list.add(reunionList[i]);
          }
        }
        tempReunionList = list;
        registros = tempReunionList.length;
      }else{
        for(int i = 0; i < tempReunionList.length; i++){
          if(tempReunionList[i].nombreCompleto.toLowerCase().contains(cadena) || tempReunionList[i].lugar.toLowerCase().contains(cadena)
              || tempReunionList[i].fecha.toLowerCase().contains(cadena)
          ){
            list.add(tempReunionList[i]);
          }
        }
        tempReunionList = list;
        registros = tempReunionList.length;
      }
    }else{
      tempReunionList = reunionList;
      registros = tempReunionList.length;
    }
  }
  void getMinutasPorFecha(String cadena1){
    List<ReunionInfo> list = [];
    if(cadena1 != ""){
      List<String> fechas = cadena1.split(" / ");
      DateTime? fechaBusqueda1 = DateTime.tryParse(fechas[0]);
      DateTime? fechaBusqueda2 = DateTime.tryParse(fechas[1]);
      if(fechaBusqueda1 != null && fechaBusqueda2 != null){
        if(tempReunionList.isEmpty){
          for(int i = 0; i < reunionList.length; i++){
            DateTime? fechaReunion = DateTime.tryParse(reunionList[i].fecha);
            if(fechaReunion != null){
              if ((fechaReunion.isAtSameMomentAs(fechaBusqueda1) || fechaReunion.isAfter(fechaBusqueda1))
                  && (fechaReunion.isAtSameMomentAs(fechaBusqueda2) || fechaReunion.isBefore(fechaBusqueda2))
              ) {
                list.add(reunionList[i]);
              }
            }
          }
          tempReunionList = list;
          registros = tempReunionList.length;
        }else{
          for(int i = 0; i < tempReunionList.length; i++){
            DateTime? fechaReunion = DateTime.tryParse(tempReunionList[i].fecha);
            if(fechaReunion != null){
              if ((fechaReunion.isAtSameMomentAs(fechaBusqueda1) || fechaReunion.isAfter(fechaBusqueda1))
                  && (fechaReunion.isAtSameMomentAs(fechaBusqueda2) || fechaReunion.isBefore(fechaBusqueda2))
              ) {
                list.add(tempReunionList[i]);
              }
            }
          }
          tempReunionList = list;
          registros = tempReunionList.length;
        }
      }
    }else{
      tempReunionList = reunionList;
      registros = tempReunionList.length;
    }
  }
  Future<void> getMinutasReunion(ReunionInfoProvider reunionInfoProvider) async {
    try {

      List<ReunionInfo>? reunion = await reunionInfoProvider.getReunionInfo();
      reunionList = await reunion;
      registros = await reunionList.length;
      usuario = await usuarioProvider.getUsuarioNombre();
      print(registros);
      setState(() {});
    } catch (e) {
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
      print('Error al obtener permisos: $e');
    }
  }
  Future<List<ReunionInfo>> getDatos() async {
    try {
      return reunionList;
    } catch (e) {
      print('Error al obtener permisos: $e');
      return [];
    }
  }
  Future<void> generarReporte() async{
    try{
      //await Future.delayed(const Duration(seconds: 1));
      final imageJpg = (await rootBundle.load('assets/shimaco2.jpg')).buffer.asUint8List();
      final pdf = pw.Document();

      List<List<AsistenteMinuta>> listAsistentesMinuta = [];
      List<List<Acuerdo>> listAcuerdos = [];
      List<List<Tema>> listTemas = [];

      final acuerdoProvider = AcuerdoProvider();
      final asistenteProvider = AsistenteProvider();
      final temasProvider = TemaProvider();

      List<ReunionInfo> reporteList = [];

      if(tempReunionList.isNotEmpty){
        reporteList = tempReunionList;
      }else{
        reporteList = reunionList;
      }

      for(int i = 0; i < reporteList.length; i++){
        listAsistentesMinuta.add(await asistenteProvider.getAsistentesMinuta(reporteList[i].reunionID));
        listAcuerdos.add(await acuerdoProvider.getAcuerdosMinuta(reporteList[i].reunionID));
        listTemas.add(await temasProvider.getTemasMinuta(reporteList[i].reunionID));
      }

      pdf.addPage(pw.MultiPage(maxPages: 150, build: (pw.Context context) {
        return [
          pw.Column(
              children:[
                pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.center,
                    children: [
                      _buildBox(pw.Image(pw.MemoryImage(imageJpg), width: 140), context,5,0),
                      _buildBox(pw.Text("Reporte minutas", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)), context,0,0),
                      _buildBox(pw.Text("Fecha: ${fechaConsulta.year}-${fechaConsulta.month}-${fechaConsulta.day}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)), context,0,5),
                    ]
                ),
                pw.SizedBox(height: 30),
                pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text("Registros : ${registros}"),
                      pw.Text("Filtros por fecha : ${fechaController1.text}")
                    ]
                ),
                pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text("Generado por : ${usuario}"),
                      pw.Text("Filtros por Busqueda : ${buscadorController.text}")
                    ]
                ),
                pw.SizedBox(height: 20),
                pw.Divider(height: 10, color: PdfColor.fromHex("#193a63")),
                pw.SizedBox(height: 20),
                for(int i = 0; i < reporteList.length; i ++) ...[

                  pw.Row(mainAxisAlignment:  pw.MainAxisAlignment.spaceBetween, children: [
                    pw.Text("Num : ${reporteList[i].reunionID}"),
                    pw.Text("Fecha : ${reporteList[i].fecha}"),
                  ]),
                  pw.SizedBox(height: 10),
                  pw.Row(mainAxisAlignment:  pw.MainAxisAlignment.spaceBetween, children: [
                    pw.Text("Convocó : ${reporteList[i].nombreCompleto}"),
                    pw.Text("Hora : ${reporteList[i].horaInicio}"),
                  ]),
                  pw.SizedBox(height: 10),
                  pw.Row(mainAxisAlignment:  pw.MainAxisAlignment.spaceBetween, children: [
                    pw.Text("Lugar : ${reporteList[i].lugar}")
                  ]),
                  pw.SizedBox(height: 10),
                  pw.Divider(height: 5, color: PdfColor.fromHex("#000000")),
                  pw.SizedBox(height: 10),
                  pw.Text("TEMA", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
                  pw.SizedBox(height: 10),
                  for (int j = 0; j < listTemas[i].length; j++) ...[
                    pw.Container(width: 600,  child: pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Flexible(child: pw.Text(listTemas[i][j].tema != null? listTemas[i][j].tema! : "N/D",
                        style: const pw.TextStyle(fontSize: 10)))), color: j%2 == 0? PdfColor.fromHex("#e7e7e7") : PdfColor.fromHex("#ffffff")),
                    pw.Divider(height: 1, color: PdfColor.fromHex("#bbbbbb")),
                  ],
                  pw.SizedBox(height: 10),
                  pw.Text("PARTICIPANTES", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
                  pw.SizedBox(height: 10),
                  for (int j = 0; j < listAsistentesMinuta[i].length; j++) ...[
                    pw.Container(width: 600,  child: pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Flexible(child: pw.Text(listAsistentesMinuta[i][j].nombreCompleto,
                        style: const pw.TextStyle(fontSize: 10)))), color: j%2 == 0? PdfColor.fromHex("#e7e7e7") : PdfColor.fromHex("#ffffff")),
                    pw.Divider(height: 1, color: PdfColor.fromHex("#bbbbbb")),
                  ],
                  pw.SizedBox(height: 10),
                  pw.Divider(height: 5, color: PdfColor.fromHex("#000000")),
                  pw.SizedBox(height: 10),
                  pw.Text("ACUERDOS", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
                  pw.SizedBox(height: 10),
                  for (int j = 0; j < listAcuerdos[i].length; j++) ...[
                    pw.Container(width: 550,  child: pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Flexible(child: pw.Text(listAcuerdos[i][j].acuerdo,
                    style: const pw.TextStyle(fontSize: 10)))), color: j%2 == 0? PdfColor.fromHex("#e7e7e7") : PdfColor.fromHex("#ffffff")),
                    pw.Divider(height: 1, color: PdfColor.fromHex("#bbbbbb")),
                  ],
                  pw.SizedBox(height: 10),
                  pw.Divider(height: 1, color: PdfColor.fromHex("#1155a2")),
                  pw.SizedBox(height: 15),
                ],
              ]
          )
        ];
      }));

      String nombre = "Reporte de Minutas${fechaConsulta.year}_${fechaConsulta.month}_${fechaConsulta.day}";
      String path = pathDefault;
      final file = File(path+ nombre +".pdf");
      await file.writeAsBytes(await pdf.save());
      print("Path : " + path);

      CustomSnackBar.showSuccessSnackBar(context, Texts.successReportGenerate);
    }catch(error){
      print(error);
      CustomSnackBar.showErrorSnackBar(context, Texts.errorReportGenerate);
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
  Widget cardWidget(){
    return Container(color: ColorPalette.backgroundColor,);
  }
}
