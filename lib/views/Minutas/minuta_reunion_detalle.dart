/*
@autor: Fabrizio Moreno Mejía
@contacto: fabriziomm2001@gmail.com
@fecha creación: 18-10-2023
 */
import 'dart:async';

import 'package:expandable/expandable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:ivra_app/controllers/MinutasControllers/acuerdoController.dart';
import 'package:ivra_app/controllers/MinutasControllers/asistenteController.dart';
import 'package:ivra_app/controllers/MinutasControllers/temaController.dart';
import 'package:ivra_app/models/MinutasModels/acuerdo.dart';
import 'package:ivra_app/models/MinutasModels/tema.dart';
import 'package:ivra_app/utils/color_palette.dart';
import 'package:ivra_app/utils/icon_library.dart';
import 'package:ivra_app/utils/texts.dart';
import 'package:ivra_app/widgets/customExpandable.dart';

import '../../models/MinutasModels/reunionInfo.dart';
import '../../models/MinutasModels/asistenteMinuta.dart';
import '../../widgets/handleException.dart';

class MinutaReunionDetalleScreen extends StatefulWidget{
  final int reunionID;
  final String lugar;
  final String elaboro;
  final String fecha;
  final String horaI;
  final String horaF;
  const MinutaReunionDetalleScreen({Key? key,
    required this.reunionID,
    required this.lugar,
    required this.elaboro,
    required this.fecha,
    required this.horaI,
    required this.horaF
  }) : super(key:key);
  @override
  _MinutaReunionDetalleScreen createState() => _MinutaReunionDetalleScreen();
}

class _MinutaReunionDetalleScreen extends State<MinutaReunionDetalleScreen> {
  List<ReunionInfo> reunionList = [];
  List<Tema> temaList = [];
  List<Acuerdo> acuerdoList = [];
  List<AsistenteMinuta> listAsistentesMinuta = [];
  TextStyle textStyleTitulo =  const TextStyle(color: ColorPalette.textColor, fontWeight: FontWeight.bold);
  TextStyle textStyleInfo   =  const TextStyle(color: ColorPalette.primaryColor, fontSize: 16, fontWeight: FontWeight.bold);

  double width = 0;
  @override
  void initState() {
    super.initState();
    final acuerdoProvider = AcuerdoProvider();
    final asistenteProvider = AsistenteProvider();
    final temasProvider = TemaProvider();
    getDatos(asistenteProvider, widget.reunionID);
    getMinutasTema(temasProvider, widget.reunionID);
    getMinutasAcuerdos(acuerdoProvider, widget.reunionID);
  }

  @override
  Widget build(BuildContext context) {

    width = MediaQuery.of(context).size.width;
    return Scaffold(backgroundColor: ColorPalette.primaryColor,
      body: ListView(children:[
            Column(children: [
                Container(
                  color: ColorPalette.backgroundSecondaryColor,
                  child: Column(children: [
                      Container(color: ColorPalette.primaryColor,
                        child: Padding(padding: const EdgeInsets.symmetric(horizontal: 20,vertical: 15),
                          child: Column(children: [
                            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                              GestureDetector(onTap: ((){Navigator.pop(context);}),child: const Icon(IconLibrary.iconBack, color: ColorPalette.backgroundColor)),
                              const Text(Texts.detailMinute, style: TextStyle(color: ColorPalette.backgroundColor, fontSize: 20),),
                              const SizedBox(width: 10,)
                            ],),
                            const SizedBox(height: 10,),
                            Image.asset("assets/logo_minuta_detalle.png", height: 200, width: 200,),
                          ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20,),
                      Text(Texts.summoned.toUpperCase(), style: textStyleTitulo,),
                      SizedBox(width: MediaQuery.of(context).size.height,child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Row(mainAxisAlignment: MainAxisAlignment.center,children: [
                          Flexible(child: Text(widget.elaboro, style: textStyleInfo,
                            textAlign: TextAlign.center,),)
                        ],),),),
                      const SizedBox(height: 20,),
                      Text(Texts.place.toUpperCase(), style: textStyleTitulo, textAlign: TextAlign.center,),
                      Text(widget.lugar, textAlign: TextAlign.center,
                        style: textStyleInfo,),
                      const SizedBox(height: 20,),
                      Text(Texts.date.toUpperCase(), style: textStyleTitulo, textAlign: TextAlign.center,),
                      Text(widget.fecha, style: textStyleInfo, textAlign: TextAlign.center,),
                      const SizedBox(height: 20,),
                      Padding(padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: ColorPalette.primaryColor,),
                          padding:const EdgeInsets.symmetric(vertical: 5),
                          child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround,children: [
                          Row(mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              const Text("${Texts.startHour}: ", style: TextStyle(color: ColorPalette.backgroundColor), textAlign: TextAlign.center,),
                              Text(widget.horaI.substring(0,5), style: const TextStyle(color: ColorPalette.yellowColor), textAlign: TextAlign.center,),
                            ],),
                          Row(mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              const Text("${Texts.finishHour}: ", style: TextStyle(color: ColorPalette.backgroundColor), textAlign: TextAlign.center,),
                              Text(widget.horaF.substring(0,5), style: const TextStyle(color: ColorPalette.yellowColor), textAlign: TextAlign.center,),
                            ],),
                        ],)
                      ),
                      ),
                      const SizedBox(height: 20,),
                      Text(Texts.assistants.toUpperCase(), style: textStyleTitulo),
                      const SizedBox(height: 5,),
                      Padding(padding: const EdgeInsets.symmetric(horizontal: 15),
                        child: MyExpandable(header: Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                            child:Padding(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
                              child: Text("${Texts.totalAssistantsRecorded}: ${listAsistentesMinuta.length}", style: const TextStyle(fontSize: 16),),)),
                          expanded: Column(children: [
                            Container(decoration: const BoxDecoration(color: ColorPalette.primaryColor,
                              borderRadius: BorderRadius.vertical(top: Radius.circular(10))),
                              padding: const EdgeInsets.symmetric(vertical: 5),
                              child: const Row(mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  SizedBox(width: 80,child:
                                  Text(Texts.name, style: TextStyle(color: ColorPalette.backgroundColor), textAlign: TextAlign.center,),),
                                  SizedBox(width: 80,child:
                                  Text(Texts.email, style: TextStyle(color: ColorPalette.backgroundColor), textAlign: TextAlign.center,),),
                                  SizedBox(width: 80,child:
                                  Text(Texts.attendance, style: TextStyle(color: ColorPalette.backgroundColor),textAlign: TextAlign.center,)),
                                ],
                              ),
                            ),
                            Container(height: 150, decoration: const BoxDecoration(color: ColorPalette.backgroundColor,
                                borderRadius: BorderRadius.vertical(bottom: Radius.circular(10))
                            ),child: ListView.builder(
                              itemBuilder: (context, position) {
                                return Column(
                                  children: <Widget>[Container(color: ColorPalette.backgroundColor,child:
                                  Row(mainAxisAlignment: MainAxisAlignment.spaceAround,
                                    children: <Widget>[
                                      SizedBox(width:100,
                                          child: Text(listAsistentesMinuta[position].nombreCompleto,
                                            textAlign: TextAlign.center,)
                                      ),
                                      SizedBox(width:100, child:
                                      Text(textAlign: TextAlign.center,
                                          listAsistentesMinuta[position].correo != null? listAsistentesMinuta[position].correo! : "", style: const TextStyle(fontSize: 12),),
                                      ),
                                      SizedBox(width:100, height: 33, child:
                                      listAsistentesMinuta[position].asistencia != null && listAsistentesMinuta[position].asistencia == true?
                                      const Icon(IconLibrary.iconCheck, color: ColorPalette.greenColor,) : const Icon(IconLibrary.iconX, color: ColorPalette.redColor,),
                                      ),
                                    ],
                                  ),),
                                    const Divider(height: 1.5,color: ColorPalette.backgroundSecondaryColor,)
                                  ],
                                );
                              },
                              itemCount: listAsistentesMinuta.length,
                            ),
                            ),
                          ],),
                          theme: const ExpandableThemeData(iconColor: ColorPalette.backgroundColor,),
                          backgroundColor: ColorPalette.thirdColor,
                        ),),
                      const SizedBox(height: 30,),
                      Text(Texts.agreements.toUpperCase(), style: textStyleTitulo,),
                      const SizedBox(height: 5,),
                      Padding(padding: const EdgeInsets.symmetric(horizontal: 15),
                        child: MyExpandable(header:  Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                            child:Padding(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
                              child: Text("${Texts.totalAgreementsRecorded}: ${acuerdoList.length}", style: const TextStyle(fontSize: 16),),)),
                          expanded:
                          Column(children: [
                            Container(decoration: const BoxDecoration(color: ColorPalette.primaryColor,
                              borderRadius: BorderRadius.vertical(top: Radius.circular(10))),
                              child: const Padding(padding: EdgeInsets.symmetric(vertical: 5),
                                child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  children: [
                                    SizedBox(width: 100,child:
                                    Text(Texts.agreement, style: TextStyle(color: ColorPalette.backgroundColor), textAlign: TextAlign.center,),),
                                    SizedBox(width: 100,child:
                                    Text(Texts.responsible, style: TextStyle(color: ColorPalette.backgroundColor), textAlign: TextAlign.center,),),
                                    SizedBox(width: 100,child:
                                    Text(Texts.dateString, style: TextStyle(color: ColorPalette.backgroundColor),textAlign: TextAlign.center,)),
                                  ],
                                ),
                              ),
                            ),
                            Container(height: 150, decoration: const BoxDecoration(color: ColorPalette.backgroundColor,
                                borderRadius: BorderRadius.vertical(bottom: Radius.circular(10))
                            ),child: ListView.builder(
                              itemBuilder: (context, position) {
                                return Column(
                                  children: <Widget>[

                                    SizedBox(width: width,),
                                    Container(color: ColorPalette.backgroundColor,child:
                                    Row(mainAxisAlignment: MainAxisAlignment.spaceAround,
                                      children: <Widget>[
                                        SizedBox(width:80,
                                            child: Text(acuerdoList[position].acuerdo,
                                              textAlign: TextAlign.center,)
                                        ),
                                        SizedBox(width:80,
                                          child: Text(acuerdoList[position].nombreCompleto!,
                                              style: const TextStyle(fontSize: 12),
                                              textAlign: TextAlign.center
                                          ),
                                        ),
                                        SizedBox(width:80, height: 33,
                                          child: Text(acuerdoList[position].fechaCompromiso,
                                              style: const TextStyle(fontSize: 12), textAlign: TextAlign.center
                                          ),
                                        ),
                                      ],
                                    ),),
                                    const Divider(height: 1.5,color: ColorPalette.backgroundSecondaryColor,)
                                  ],
                                );
                              },
                              itemCount: acuerdoList.length,
                            ),
                            ),
                          ],),
                          theme: const ExpandableThemeData(
                            iconColor: ColorPalette.backgroundColor, // Cambia el color del icono aquí
                          ),
                          backgroundColor: ColorPalette.thirdColor,
                        ),),
                      const SizedBox(height: 30,),
                      Text(Texts.topics.toUpperCase(), style: textStyleTitulo,),
                      const SizedBox(height: 5,),
                      Padding(padding:  const EdgeInsets.symmetric(horizontal: 15),
                        child: MyExpandable(header:  Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                            child:Padding(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
                              child: Text("${Texts.totalTopicsRecorded}: ${temaList.length}", style: const TextStyle(fontSize: 16),),)),
                          expanded:
                          Column(children: [
                            Container(decoration: const BoxDecoration(color: ColorPalette.primaryColor,
                                borderRadius: BorderRadius.vertical(top: Radius.circular(10))),
                              padding: const EdgeInsets.symmetric(vertical: 5),
                              child: const Row(mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  SizedBox(width: 150,child:
                                  Text(Texts.topic, style: TextStyle(color: ColorPalette.backgroundColor), textAlign: TextAlign.center,),),
                                  SizedBox(width: 150,child:
                                  Text(Texts.estimatedTime, style: TextStyle(color: ColorPalette.backgroundColor), textAlign: TextAlign.center,),),
                                ],
                              ),
                            ),
                            Container(height: 150, decoration: const BoxDecoration(color: ColorPalette.backgroundColor,
                                borderRadius: BorderRadius.vertical(bottom: Radius.circular(10))
                            ),child: ListView.builder(
                              itemBuilder: (context, position) {
                                return Column(
                                  children: <Widget>[
                                    SizedBox(width: width,),
                                    Container(color: ColorPalette.backgroundColor,child:
                                    Row(mainAxisAlignment: MainAxisAlignment.spaceAround,
                                      children: <Widget>[
                                        SizedBox(width:150,
                                            child: Text(temaList[position].tema!,
                                              textAlign: TextAlign.center,
                                            )
                                        ),
                                        SizedBox(width:150,
                                          child: Text(temaList[position].tiempoEstimado != null? (temaList[position].tiempoEstimado != "" ? temaList[position].tiempoEstimado! : "N/D") : "N/D", style: const TextStyle(fontSize: 12),
                                              textAlign: TextAlign.center
                                          ),
                                        ),
                                      ],
                                    ),),
                                    const Divider(height: 1.5,color: ColorPalette.backgroundSecondaryColor,)
                                  ],
                                );
                              },
                              itemCount: temaList.length,
                            ),
                            ),
                          ],),
                          theme: const ExpandableThemeData(iconColor: ColorPalette.backgroundColor,),
                          backgroundColor: ColorPalette.thirdColor,
                        ),),
                      const SizedBox(height: 40,),
                    ],
                  ),
                )
              ],
            )
          ]
      ),
    );
  }
  Future<void> getDatos(AsistenteProvider asistenteProvider, int reunionID) async {
    try {
      List<AsistenteMinuta>? asistentes = await asistenteProvider.getAsistentesMinuta(reunionID);
      listAsistentesMinuta = await asistentes;
      setState(() {});
    } catch (e) {
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
      print('Error al obtener permisos: $e');
    }
  }
  Future<void> getMinutasTema(TemaProvider temaProvider, int reunionID) async {
    try {
      List<Tema> reunion = await temaProvider.getTemasMinuta(reunionID);
      temaList = await reunion;
      setState(() {});
      print(temaList.first.tema);
      print(temaList.length);
    } catch (e) {
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
      print('Error al obtener permisos: $e');
    }
  }
  Future<void> getMinutasAcuerdos(AcuerdoProvider acuerdoProvider, int reunionID) async {
    try {
      List<Acuerdo> reunion = await acuerdoProvider.getAcuerdosMinuta(reunionID);
      acuerdoList = await reunion;
      setState(() {});
      print(acuerdoList.first.acuerdo);
      print(acuerdoList.length);
    } catch (e) {
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
      print('Error al obtener permisos: $e');
    }
  }
}