/*
@autor: Fabrizio Moreno Mejía
@contacto: fabriziomm2001@gmail.com
@fecha creación: 18-10-2023
 */

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ivra_app/controllers/MinutasControllers/acuerdoController.dart';
import 'package:ivra_app/controllers/MinutasControllers/reunionController.dart';
import 'package:ivra_app/controllers/MinutasControllers/reunionPersonaController.dart';
import 'package:ivra_app/controllers/MinutasControllers/temaController.dart';
import 'package:ivra_app/models/MinutasModels/asistente.dart';
import 'package:ivra_app/utils/color_palette.dart';
import 'package:ivra_app/utils/icon_library.dart';
import 'package:ivra_app/utils/texts.dart';
import 'package:ivra_app/widgets/MySwipeTileCard.dart';
import 'package:ivra_app/widgets/MyDateUtils.dart';
import 'package:ivra_app/widgets/autocomplete_decoration.dart';
import 'package:ivra_app/widgets/customAlertDialog.dart';
import 'package:ivra_app/widgets/customSnackBar.dart';
import 'package:ivra_app/widgets/dropdown_decoration.dart';
import 'package:ivra_app/widgets/my_button_decoration.dart';
import 'package:ivra_app/widgets/my_textfieldicon.dart';
import '../../controllers/MinutasControllers/asistenteController.dart';
import '../../models/MinutasModels/ReunionPersona.dart';
import '../../models/MinutasModels/acuerdo.dart';
import '../../models/MinutasModels/reunion.dart';
import '../../models/MinutasModels/tema.dart';
import '../../widgets/ElevatedButton.dart';
import '../../widgets/appBar_decoration.dart';
import '../../widgets/constants.dart';
import '../../widgets/handleException.dart';
import '../../widgets/loadingDialog.dart';
import '../../widgets/outlinedButton.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

class MinutaReunionRegistroScreen extends StatefulWidget{
  final String convoco;
  final String lugar;
  final String empleadoID;
  final int lugarID;
  const MinutaReunionRegistroScreen({Key? key,
    required this.convoco,
    required this.lugar,
    required this.empleadoID,
    required this.lugarID
  }) : super(key:key);
  @override
  _MinutaReunionRegistroScreen createState() => _MinutaReunionRegistroScreen();
}

class _MinutaReunionRegistroScreen extends State<MinutaReunionRegistroScreen>{
  final asistenteController = TextEditingController();
  final emailController = TextEditingController();
  final temaController = TextEditingController();
  final tiempoEstimadoController = TextEditingController();
  final acuerdoController = TextEditingController();
  final responsableController = TextEditingController();

  final _dateC = TextEditingController();
  final _timeC = TextEditingController();
  final _dateA = TextEditingController();
  final _datePR = TextEditingController();
  final _timeT = TextEditingController();

  ///Date
  DateTime selected = DateTime.now();
  DateTime initial = DateTime(2000);
  DateTime last = DateTime(2025);
  int asistencia = -1;
  String fechaAcuerdo = Texts.select;

  String fechaProximaReunion = Texts.nextMeetingDate;

  TimeOfDay timeOfDay = TimeOfDay.now();
  TimeOfDay? timeOfDay2 = null;

  List<Asistente> listAsistentesAutocomplete = [];
  List<String> dropdownItemsAsistentes = [];
  List<String> autocompleteAsistentes = [];

  List<Asistente> listAsistentes = [];
  List<Tema> listTemas = [];
  List<Acuerdo> listAcuerdos = [];

  String? selectedValue;
  String? writeValue;
  String? _character = "";// Variable para almacenar el valor seleccionado
  String selectedItem = '';
  bool errorMinuta = true;
  double width = 0;
  @override
  void init() async{
    super.initState();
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
  Widget build(BuildContext context){
    width = MediaQuery.of(context).size.width;
    final asistenteProvider = AsistenteProvider();
    final reunionProvider = ReunionProvider();
    final reunionPersonaProvider = ReunionPersonaProvider();
    final acuerdoProvider = AcuerdoProvider();
    final temaProvider = TemaProvider();
    getDatos(asistenteProvider);
    _dateC.text = "${selected.year}-${selected.month.toString().padLeft(2, '0')}-${selected.day.toString().padLeft(2, '0')}";
    _timeC.text = "${timeOfDay.hour.toString().padLeft(2, '0')}:${timeOfDay.minute.toString().padLeft(2, '0')}";
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    return Scaffold(
      backgroundColor: ColorPalette.backgroundSecondaryColor,
        appBar: myAppBar(Texts.record, null, context),
        body: WillPopScope(
          onWillPop: () async {
            bool confirmacion = await mostrarDialogoDeConfirmacion(context);
            return confirmacion;
          },
          child: SingleChildScrollView(child: Column(
            children: [
              Container(color: ColorPalette.backgroundSecondaryColor,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                    children: [Padding(padding: const EdgeInsets.symmetric(horizontal: 15,vertical: 10),
                        child:
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(width: width/2-50,child:
                            MyTextfieldIcon(textController: _dateC, labelText: Texts.dateString,
                              labelStyle: const TextStyle(fontSize: 14, color: ColorPalette.primaryColor),
                              suffixIcon: const Icon(IconLibrary.iconCalendar, color: ColorPalette.primaryColor),
                              textStyle: const TextStyle(fontSize: 14),
                              colorLine: ColorPalette.primaryColor, enabled: false,
                              onTap: () async{
                                await MyDateUtils.displayDatePicker(context, _dateC, selected, initial, last);
                              },
                              toUpperCase: false,
                            ),),
                            SizedBox(width: width/2-50,child:
                            MyTextfieldIcon(textController: _timeC, labelText: Texts.hourString,
                              labelStyle: const TextStyle(fontSize: 14, color: ColorPalette.primaryColor),
                              suffixIcon: const Icon(IconLibrary.iconWatch, color: ColorPalette.primaryColor,),
                              textStyle: const TextStyle(fontSize: 14, color: ColorPalette.textColor),
                              colorLine: ColorPalette.primaryColor, enabled: false,
                              onTap: () async {
                                await MyDateUtils.displayTimePicker(context, _timeC, timeOfDay, true);
                              }, toUpperCase: false,
                            ),)
                          ],
                        ),
                      ),
                      Padding(padding: const EdgeInsets.symmetric(horizontal: 15,vertical: 10), child:
                      Text("${Texts.place}: ${widget.lugar}", style: const TextStyle(fontSize: 15))
                      ),
                      const Row(mainAxisAlignment: MainAxisAlignment.center,
                        children: [Text(Texts.summoned, style: TextStyle(fontSize: 16))],
                      ),
                      Row(mainAxisAlignment: MainAxisAlignment.center,
                        children: [Text(widget.convoco, style: const TextStyle(fontSize: 13, color: ColorPalette.redColor))],
                      ),
                      const SizedBox(height: 20,),
                      const Row(mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(Texts.assistants, style: TextStyle(fontSize: 16))
                        ],
                      ),
                      Padding(padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(children: [
                        Container(decoration: const BoxDecoration(borderRadius:
                            BorderRadius.vertical(top: Radius.circular(10)), color: ColorPalette.primaryColor,),
                            child: const Padding(padding: EdgeInsets.symmetric(horizontal: 10),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                SizedBox(width: 80,child:
                Text(Texts.name, style: TextStyle(color: ColorPalette.backgroundColor), textAlign: TextAlign.center,),),
                SizedBox(width: 80,child:
                Text(Texts.email, style: TextStyle(color: ColorPalette.backgroundColor), textAlign: TextAlign.center,),),
                SizedBox(width: 80,child:
                Text(Texts.attendance, style: TextStyle(color: ColorPalette.backgroundColor),textAlign: TextAlign.center,)),
              ],
            ),
          ),),
                          Container(height: 100,decoration: const BoxDecoration(color: ColorPalette.backgroundColor,
                              borderRadius: BorderRadius.vertical(bottom: Radius.circular(10))
                          ),child: SingleChildScrollView(child: Column(
                            children: [
                              SizedBox(width: width,),
                              for (int position = 0; position < listAsistentes.length; position++)
                                cardAsistentes(listAsistentes[position])
                            ],
                          ))
                          ),
                        ],
                        ),
                      ),

                      const SizedBox(height: 20,),
                      MyButton(onTap: () async {
                        showDialog(context: context, barrierDismissible: false,
                            builder:(BuildContext context){
                              return StatefulBuilder(
                                  builder: (BuildContext context, StateSetter setState)
                                  {return ScaffoldMessenger(child: Builder(
                                      builder: (context) => Scaffold(
                                          backgroundColor: Colors.transparent,
                                          body: alertDialogAgregarAsistente(setState, context)
                                      ),
                                    )
                                    );
                                  }
                              );
                            });
                      }, text: Texts.newString, padding: 10, margin: 75, borderRadius: 15,
                        colorText: ColorPalette.backgroundColor, colorButton: ColorPalette.primaryColor,
                        suffixIcon: const Icon(IconLibrary.iconAdd, color: ColorPalette.backgroundColor,),
                        prefixIcon: null,
                      ),
                      const SizedBox(height: 30,),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [Text(Texts.topic, style: TextStyle(fontSize: 16))],
                      ),

                      Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child:
                        Column(children: [
                          Container(decoration: const BoxDecoration(borderRadius:
                          BorderRadius.vertical(top: Radius.circular(10)), color: ColorPalette.primaryColor,),
                            child: const Padding(padding: EdgeInsets.symmetric(horizontal: 10),
                              child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  SizedBox(width: 80,child:
                                  Text(Texts.topic, style: TextStyle(color: Colors.white), textAlign: TextAlign.center,),),
                                  SizedBox(width: 80,child:
                                  Text(Texts.estimatedTime, style: TextStyle(color: Colors.white), textAlign: TextAlign.center,),),
                                ],
                              ),
                            ),
                          ),
                          Container(height: 100,decoration: const BoxDecoration(color: ColorPalette.backgroundColor,
                              borderRadius: BorderRadius.vertical(bottom: Radius.circular(10))
                          ),child: SingleChildScrollView(child: Column(
                            children: [
                              SizedBox(width: width,),
                              for (int position = 0; position < listTemas.length; position++)...[
                                cardTema(listTemas[position])
                              ],
                            ],
                          ),))
                        ],)
                      ),
                      const SizedBox(height: 20,),
                      MyButton(onTap: (){
                        showDialog(context: context, barrierDismissible: false, builder: (BuildContext context2){
                          return StatefulBuilder(
                              builder: (BuildContext context, StateSetter setState)
                              {return ScaffoldMessenger(child: Builder(
                                  builder: (context) => Scaffold(
                                      backgroundColor: Colors.transparent,
                                      body: alertDialogAgregarTema(context)
                                  )
                              ));}
                          );
                        });
                      }, text: Texts.newString, padding: 10, margin: 75, borderRadius: 15,
                        colorText: ColorPalette.backgroundColor, colorButton: ColorPalette.primaryColor,
                        suffixIcon: const Icon(IconLibrary.iconAdd, color: ColorPalette.backgroundSecondaryColor),
                        prefixIcon: null,
                      ),
                      const SizedBox(height: 30,),
                      const Row(mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(Texts.agreement, style: TextStyle(fontSize: 16))
                        ],
                      ),
                      Padding(padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(children: [
                          Container(decoration: const BoxDecoration(borderRadius:
                          BorderRadius.vertical(top: Radius.circular(10)), color: ColorPalette.primaryColor,),
                            child: const Padding(padding: EdgeInsets.symmetric(horizontal: 10),
                              child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  SizedBox(width: 80,child:
                                  Text(Texts.agreement, style: TextStyle(color: ColorPalette.backgroundColor), textAlign: TextAlign.center,),),
                                  SizedBox(width: 80,child:
                                  Text(Texts.responsible, style: TextStyle(color: ColorPalette.backgroundColor), textAlign: TextAlign.center,),),
                                  SizedBox(width: 80,child:
                                  Text(Texts.commitmentDate, style: TextStyle(color: ColorPalette.backgroundColor, fontSize: 11), textAlign: TextAlign.center),),
                                ],
                              ),
                            ),
                          ),
                          Container(height: 100,decoration: const BoxDecoration(color: ColorPalette.backgroundColor,
                              borderRadius: BorderRadius.vertical(bottom: Radius.circular(10))
                          ),child: SingleChildScrollView(
                              child: Column(
                                children: [
                                  SizedBox(width: width,),
                                  for (int position = 0; position < listAcuerdos.length; position++)
                                    cardAcuerdo(listAcuerdos[position])
                                ],
                              )
                          ))
                        ],)
                      ),
                      const SizedBox(height: 20,),
                      MyButton(onTap: () async {
                        if(listAsistentes.isNotEmpty){
                          await getDatosDropDownAsistentes();
                          showDialog(context: context, barrierDismissible: false, builder: (BuildContext context2){
                            return StatefulBuilder(
                                builder: (BuildContext context, StateSetter setState)
                                {return ScaffoldMessenger(child: Builder(
                                    builder: (context) => Scaffold(
                                        backgroundColor: Colors.transparent,
                                        body: alertDialogAgregarAcuerdo(setState, context)
                                    )
                                )
                                );
                                }
                            );
                          });
                        }else{
                          CustomSnackBar.showInfoSnackBar(context, Texts.errorSelectAssistant);
                        }
                      }, text: Texts.newString, padding: 10, margin: 75, borderRadius: 15,
                        colorText: ColorPalette.backgroundColor, colorButton: ColorPalette.primaryColor,
                        suffixIcon: const Icon(IconLibrary.iconAdd, color: ColorPalette.backgroundColor,),
                        prefixIcon: null,
                      ),

                      const SizedBox(height: 30,),
                      MyButton(onTap: () async {
                        await MyDateUtils.displayDatePicker(context, _datePR, selected, initial, last);
                        setState(() {fechaProximaReunion = _datePR.text;});
                      }, text: fechaProximaReunion, padding: 20, margin: 35, borderRadius: 15,
                        colorText: ColorPalette.backgroundColor, colorButton: ColorPalette.orangeColor,
                        suffixIcon: const Icon(IconLibrary.iconCalendar, color: ColorPalette.backgroundColor),
                        prefixIcon: null,
                      ),
                      const SizedBox(height: 30,),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly,children: [
                        MyButton(onTap: () async {
                          if(_dateC.text != "" && _timeC.text !="" && listAsistentes.isNotEmpty
                              && listTemas.isNotEmpty && listAcuerdos.isNotEmpty){
                            await showDialog(barrierDismissible: false,context: context, builder: (BuildContext context1){
                              return CustomAlertDialog(title: Texts.saveMinutes, content: const Text(Texts.wannaContinue), actions: [
                                OutlinedButtonIVRA(text: Texts.cancel, onPressed: (){
                                  Navigator.of(context1).pop();
                                }),
                                ElevatedButtonIVRA(onPressed: () async {
                                  LoadingDialog.showLoadingDialog(context, Texts.savingData);
                                  timeOfDay2 = TimeOfDay.now();
                                  await postMinuta(reunionProvider, asistenteProvider, reunionPersonaProvider, acuerdoProvider, temaProvider, context);
                                  LoadingDialog.hideLoadingDialog(context);
                                  if(!errorMinuta){
                                    await showDialog(barrierDismissible: false,context: context1, builder: (BuildContext context2){
                                      return CustomAlertDialog(title: Texts.successAddMinuta, content: const Text(Texts.wannaShareReport), actions: [
                                        OutlinedButtonIVRA(text: Texts.cancel, onPressed: (){
                                          Navigator.of(context2).pop();
                                        }),
                                        ElevatedButtonIVRA(onPressed: () async {
                                          LoadingDialog.showLoadingDialog(context2, Texts.savingReport);
                                          await generarReporte();
                                          LoadingDialog.hideLoadingDialog(context2);
                                          Navigator.of(context2).pop();
                                        }, text: Texts.send)
                                      ]);
                                    });
                                    Navigator.of(context1).pop();
                                    Navigator.of(context).pop();
                                  }else{
                                    Navigator.of(context1).pop();
                                    CustomSnackBar.showErrorSnackBar(context, Texts.errorGeneratingMinutes);
                                  }
                                }, text: Texts.accept)
                              ]);
                            });
                          }else{
                            CustomSnackBar.showInfoSnackBar(context, Texts.completeError);
                          }
                        }, text: Texts.accept, padding: 20, margin: 10, borderRadius: 15,
                          colorText: ColorPalette.backgroundColor, colorButton: ColorPalette.greenColor, suffixIcon: const Icon(IconLibrary.iconCheck,
                            color: ColorPalette.backgroundColor,), prefixIcon: null,
                        ),
                      ],
                      ),
                      const SizedBox(height: 30,),
                    ],
                  )// Color del recuadro superior
              )
            ],
          ),)
        )
    );
  }

  void irAtras() async {
    bool confirmacion = await mostrarDialogoDeConfirmacion(context);
    if(confirmacion){Navigator.of(context).pop();}
  }
  void handleAutocompleteValueChanged(String? value) {
    setState(() {
      selectedValue = value;
      String? correoDelAsistente;
      Asistente? asistenteEncontrado = listAsistentesAutocomplete.firstWhere(
            (asistente) => asistente.nombreCompleto == value);
      correoDelAsistente = asistenteEncontrado.correo;
      if(correoDelAsistente != null){emailController.text = correoDelAsistente;}

      if(value != null){asistenteController.text = value;}
    });
  }
  void handleValueChanged(String? value) {
    setState(() {writeValue = value;});
  }
  void agregarAsistente(String nombre, String correo, int asistencia) {
    setState(() {
      print(nombre);
      Asistente? asistenteEncontrado;

      for(var element in listAsistentesAutocomplete){
        if(element.nombreCompleto == nombre){
          asistenteEncontrado = element;
        }
      }
      if(asistenteEncontrado != null){
        asistenteEncontrado.asistencia = asistencia;
        asistenteEncontrado.correo ??= correo;
        listAsistentes.add(asistenteEncontrado);
      }else{
        Asistente asistente = Asistente(personaID: 0, nombreCompleto: nombre.toUpperCase(), correo: correo.toLowerCase(), empleadoID: "", asistencia: asistencia, estatus: 0);
        listAsistentes.add(asistente);
      }
    });
  }
  void agregarTema(String temas, String tiempoEstimado){
    setState(() {
      Tema tema = Tema(reunionID: null, temaID: null, isSelected: 0, tiempoEstimado: tiempoEstimado, tema: temas);
      listTemas.add(tema);
    });
  }
  void agregarAcuerdo(String acuerdos, String nombreAsistente, int personaID, String fechaCompromiso){
    setState(() {
      Acuerdo acuerdo = Acuerdo(reunionID: null, acuerdoID: null, isSelected: 0, acuerdo: acuerdos, empleado: nombreAsistente, personaID: personaID, fechaCompromiso: fechaCompromiso);
      listAcuerdos.add(acuerdo);
    });
  }
  Future<void> getDatosAutocomplete() async {
    autocompleteAsistentes =  await listAsistentesAutocomplete.map((asistente) => asistente.nombreCompleto).toList();
  }
  Future<void> getDatosDropDownAsistentes() async {
    dropdownItemsAsistentes =  await listAsistentes.map((asistente) => asistente.nombreCompleto).toList();
    selectedItem =await dropdownItemsAsistentes.first;
  }
  Widget cardAsistentes(Asistente asistente){
    return MySwipeTileCard(colorBasico: ColorPalette.backgroundColor,
        colorFondo: ColorPalette.backgroundSecondaryColor, radius: 10,
        containerB:  Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: <Widget>[
            SizedBox(width:80,
                child: Text(textAlign: TextAlign.center,
                  asistente.nombreCompleto,
                )
            ),
            SizedBox(width:80,
              child: Text(textAlign: TextAlign.center,
                asistente.correo!, style: const TextStyle(fontSize: 12),
              ),
            ),
            SizedBox(width:80, height: 33,
              child:
              asistente.asistencia != null && asistente.asistencia != 0?
              const Icon(IconLibrary.iconCheck, color: ColorPalette.greenColor,) : const Icon(IconLibrary.iconX, color: ColorPalette.redColor,),
            ),
          ],
        ),
        onTapLR: (){
          asistenteController.text = asistente.nombreCompleto;
          emailController.text = asistente.correo!;
          _character = asistente.asistencia == 1? "Asistió" : "No asistió";
          showDialog(context: context, barrierDismissible: false,
              builder:(BuildContext context){
                return StatefulBuilder(
                    builder: (BuildContext context, StateSetter setState1)
                    {
                      return alertDialogEditarAsistente(setState1, asistente);
                    }
                );
              });
        },
        onTapRL: (){
          showDialog(context: context, barrierDismissible: false,
              builder:(BuildContext context){
                return StatefulBuilder(
                    builder: (BuildContext context, StateSetter setState1)
                    {
                      return ScaffoldMessenger(child: Builder(
                        builder: (context) => Scaffold(
                            backgroundColor: Colors.transparent,
                            body: alertDialogConfirmar(Texts.deleteAssistant, (){
                              bool asistenteEncontrado = false;
                              for(var element in listAcuerdos){
                                if(element.empleado == asistente.nombreCompleto){
                                  asistenteEncontrado = true;
                                }
                              }
                              if(!asistenteEncontrado){
                                listAsistentes.remove(asistente);
                                setState(() {});
                                Navigator.of(context).pop();
                              }else{
                                CustomSnackBar.showErrorSnackBar(context, Texts.errorDelete);
                              }
                            })
                        ),
                      )
                      );
                    }
                );
              });
        },
        containerRL: const Row(children: [
          Icon(IconLibrary.iconDelete, color: ColorPalette.textColor,)
        ],),
        containerLR: const Row(children: [
          Icon(IconLibrary.iconEdit, color: ColorPalette.textColor,)
        ],)
    );
  }
  Widget cardTema(Tema tema){
    return  MySwipeTileCard(colorBasico: ColorPalette.backgroundColor,
        colorFondo: ColorPalette.backgroundSecondaryColor, radius: 10,
        containerB:  Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: <Widget>[
            Padding(padding: const EdgeInsets.symmetric(vertical: 5),
                child: SizedBox(width:80,
                    child: Text(tema.tema!,
                      textAlign: TextAlign.center,
                    )
                )
            ),
            Padding(padding: const EdgeInsets.symmetric(vertical: 5),
                child: SizedBox(width:80,
                  child: Text(textAlign: TextAlign.center,
                    tema.tiempoEstimado != null ? (tema.tiempoEstimado != ""? tema.tiempoEstimado! : "N/D") : "",
                  ),
                )
            ),
          ],
        ),
        onTapLR: (){
          temaController.text = tema.tema!;
          _timeT.text = tema.tiempoEstimado!;
          showDialog(context: context, barrierDismissible: false, builder: (BuildContext context2){
            return StatefulBuilder(
                builder: (BuildContext context, StateSetter setState)
                {return ScaffoldMessenger(child: Builder(
                    builder: (context) => Scaffold(
                        backgroundColor: Colors.transparent,
                        body: alertDialogEditarTema(setState, tema)
                    )
                ));}
            );
          });
        },
        onTapRL: (){
          showDialog(
              context: context, barrierDismissible: true, // Pasar el contexto actual
              builder: (BuildContext context) {
                return alertDialogConfirmar(Texts.deleteTopic, () {
                  listTemas.remove(tema);
                  setState(() {});
                  Navigator.of(context).pop();
                });
              }
          );
        },
        containerRL: const Row(children: [
          Icon(IconLibrary.iconDelete, color: ColorPalette.textColor,)
        ],),
        containerLR: const Row(children: [
          Icon(IconLibrary.iconEdit, color: ColorPalette.textColor,)
        ],)
    );
  }
  Widget cardAcuerdo(Acuerdo acuerdo){
    return MySwipeTileCard(colorBasico: ColorPalette.backgroundColor,
        colorFondo: ColorPalette.backgroundSecondaryColor, radius: 10,
        containerB:  Row(mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: <Widget>[
            Padding(padding: const EdgeInsets.symmetric(vertical: 5),
              child:SizedBox(width:80,
                  child: Text(
                    acuerdo.acuerdo,
                    textAlign: TextAlign.center,
                  )
              ),
            ),
            Padding(padding: const EdgeInsets.symmetric(vertical: 5),
              child:SizedBox(width:80,
                child: Text(acuerdo.empleado!,
                    textAlign: TextAlign.center
                ),
              ),
            ),
            Padding(padding: const EdgeInsets.symmetric(vertical: 5),
              child:SizedBox(width:80,
                child: Text(acuerdo.fechaCompromiso,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12)
                ),
              ),
            ),
          ],
        ),
        onTapLR: (){
          acuerdoController.text = acuerdo.acuerdo;
          selectedItem = acuerdo.empleado!;
          fechaAcuerdo = acuerdo.fechaCompromiso;
          showDialog(context: context, barrierDismissible: false,
              builder:(BuildContext context){
                return StatefulBuilder(
                    builder: (BuildContext context, StateSetter setState1)
                    {
                      return alertDialogEditarAcuerdo(setState1, acuerdo);
                    }
                );
              });
        },
        onTapRL: (){
          showDialog(
              context: context, barrierDismissible: true, // Pasar el contexto actual
              builder: (BuildContext context) {
                return alertDialogConfirmar(Texts.deleteAgreement, () {
                  listAcuerdos.remove(acuerdo);
                  setState(() {});
                  Navigator.of(context).pop();
                });
              }
          );

        },
        containerRL: const Row(children: [
          Icon(IconLibrary.iconDelete, color: ColorPalette.textColor,)
        ],),
        containerLR: const Row(children: [
          Icon(IconLibrary.iconEdit, color: ColorPalette.textColor,)
        ],)
    );
  }
  Widget alertDialogConfirmar(String title,Function() onPressed) {
    return CustomAlertDialog(title: title,
      content: const Text(Texts.askConfirm),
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
  Widget alertDialogAgregarAsistente(StateSetter setState, BuildContext context){
    return CustomAlertDialog(
      title: Texts.newAssistant,
      content: Padding(padding: const EdgeInsets.all(1),
        child: Form(
          child: Column(
            children: [
              MyAutocomplete(
                onValueChange: handleValueChanged,
                labelText: Texts.name,
                labelStyle: const TextStyle(color: ColorPalette.primaryColor),
                dropdownItems: autocompleteAsistentes, textController: asistenteController,
                colorLine: ColorPalette.primaryColor,
                suffixIcon: const Icon(Icons.person_3_rounded, color: ColorPalette.primaryColor),
                textStyle: const TextStyle(fontSize: 15),
                onValueChanged: handleAutocompleteValueChanged, toUppercase: true,
              ),
              const SizedBox(height: 15,),
              MyTextfieldIcon(labelText: 'Correo',
                  labelStyle: const TextStyle(fontSize: 15, color: ColorPalette.primaryColor),
                  textController: emailController, colorLine: ColorPalette.primaryColor,
                  suffixIcon: const Icon(IconLibrary.iconEmail, color: ColorPalette.primaryColor,),
                  textStyle: const TextStyle(fontSize: 15), enabled: true, onTap: (){}, toUpperCase: false,
                  keyboardType: null, onChanged: null,),
              const SizedBox(height: 10,),
              const Row(mainAxisAlignment: MainAxisAlignment.center,
                children: [Text(Texts.attendance)],),
              Row(mainAxisAlignment: MainAxisAlignment.center,
                children: [SizedBox(width: 100,child:
                  ListTile(horizontalTitleGap: 0,contentPadding:const EdgeInsets.all(0),minLeadingWidth: 0,
                    title: const Text(Texts.attended, style: TextStyle(fontSize: 13),),
                    leading: Radio<String>(
                      value: Texts.attended, groupValue: _character,
                      onChanged: (String? value) {
                        setState(() {
                          _character = value;
                          asistencia = 1;
                        });
                      }, activeColor: ColorPalette.primaryColor,
                    ),
                  ),
                  ),
                  SizedBox(width: 100,child:
                  ListTile(horizontalTitleGap: 0,contentPadding:EdgeInsets.zero,minLeadingWidth: 0,
                    title: const Text(Texts.noAttended,style: TextStyle(fontSize: 13),),
                    leading: Radio<String>(
                      value: Texts.noAttended, groupValue: _character,
                      onChanged: (String? value) {
                        setState(() {
                          _character = value;
                          asistencia = 0;
                        });
                      }, activeColor: ColorPalette.primaryColor,
                    ),
                  )
                  )
                ],
              )
            ],
          ),
        ),
      ),
      actions: [
        OutlinedButtonIVRA(text: Texts.cancel,
            onPressed: () {
              asistenteController.text = "";
              emailController.text = "";
              selectedValue = "";
              writeValue ="";
              _character = "";
              asistencia = -1;
              Navigator.pop(context);
            }),
        ElevatedButtonIVRA(text: Texts.accept,
            onPressed: () {
              if(((selectedValue != null || selectedValue != "") || (writeValue != null || writeValue != ""))
                  && (asistencia >= 0 ) && (emailController.text != "")){
                Asistente? asistenteRepetido;
                for(var element in listAsistentes){
                  if(element.nombreCompleto == (selectedValue != null && selectedValue != ""? selectedValue! : writeValue!)){
                    asistenteRepetido = element;
                  }
                }
                if(asistenteRepetido != null){
                  CustomSnackBar.showErrorSnackBar(context, Texts.repeatError);
                }else{
                  agregarAsistente(selectedValue != null && selectedValue != ""? selectedValue! : writeValue!, emailController.text.toLowerCase(), asistencia);
                  asistenteController.text = "";
                  _character = "";
                  emailController.text = "";
                  selectedValue = "";
                  writeValue ="";
                  asistencia = -1;
                  Navigator.pop(context);
                }
              }else{
                CustomSnackBar.showInfoSnackBar(context, Texts.completeError);
              }
            }
        )
      ],
    );
  }
  Widget alertDialogEditarAsistente(StateSetter setState1 ,Asistente asistente2){
    return AlertDialog(
      scrollable: true,
      title: const Text(Texts.editAssistant),
      content: Padding(padding: const EdgeInsets.all(1),
        child: Form(
          child: Column(
            children: [
              MyTextfieldIcon(
                labelText: Texts.name,
                labelStyle: const TextStyle(color: ColorPalette.primaryColor),
                textController: asistenteController,
                colorLine: ColorPalette.primaryColor,
                suffixIcon: const Icon(Icons.person_3_rounded, color: ColorPalette.primaryColor),
                textStyle: const TextStyle(fontSize: 15), onTap: ((){}), toUpperCase: false,
              ),
              const SizedBox(height: 15,),
              MyTextfieldIcon(labelText: 'Correo',
                labelStyle: const TextStyle(fontSize: 15, color: ColorPalette.primaryColor),
                textController: emailController, colorLine: ColorPalette.primaryColor,
                suffixIcon: const Icon(IconLibrary.iconEmail, color: ColorPalette.primaryColor,),
                textStyle: const TextStyle(fontSize: 15), enabled: false, toUpperCase: false,),
              const SizedBox(height: 10,),
              const Row(mainAxisAlignment: MainAxisAlignment.center,
                children: [Text(Texts.attendance)],),
              Row(mainAxisAlignment: MainAxisAlignment.center,
                children: [SizedBox(width: 100,child:
                  ListTile(horizontalTitleGap: 0,contentPadding:const EdgeInsets.all(0),minLeadingWidth: 0,
                    title: const Text(Texts.attended, style: TextStyle(fontSize: 13),),
                    leading: Radio<String>(
                      value: Texts.attended, groupValue: _character,
                      onChanged: (String? value) {
                        setState1(() {
                          _character = value;
                          asistencia = 1;
                        });
                      }, activeColor: ColorPalette.primaryColor,
                    ),
                  ),
                  ),
                  SizedBox(width: 100,child:
                  ListTile(horizontalTitleGap: 0,contentPadding:EdgeInsets.zero,minLeadingWidth: 0,
                    title: const Text(Texts.noAttended,style: TextStyle(fontSize: 13),),
                    leading: Radio<String>(value: Texts.noAttended, groupValue: _character,
                      onChanged: (String? value) {
                        setState1(() {
                          _character = value;
                          asistencia = 0;
                        });
                      }, activeColor: ColorPalette.primaryColor,
                    ),
                  )
                  )
                ],
              )
            ],
          ),
        ),
      ),
      actions: [
        OutlinedButtonIVRA(
          text: Texts.cancel,
          onPressed: () {
            asistenteController.text = "";
            emailController.text = "";
            selectedValue = "";
            writeValue ="";
            _character = "";
            asistencia = -1;
            Navigator.pop(context); // Cierra el diálogo
          },
        ),
        ElevatedButtonIVRA(
          text: Texts.accept,
          onPressed: () {
            Asistente asistente = asistente2;
            asistente.asistencia = asistencia;
            setState((){
              asistente2 =  asistente;
            });
            asistenteController.text = "";
            emailController.text = "";
            selectedValue = "";
            writeValue ="";
            _character = "";
            asistencia = -1;
            Navigator.pop(context);
            }, // Botón de Aceptar
        ),
      ],
    );
  }
  Widget alertDialogAgregarTema(BuildContext context){
    return CustomAlertDialog(
      title: Texts.newTopic,
      content: Padding(padding: const EdgeInsets.all(1),
        child: Form(
          child: Column(
            children: [
              const SizedBox(height: 15,),
              MyTextfieldIcon(labelText: Texts.topic,
                labelStyle: const TextStyle(fontSize: 15, color: ColorPalette.primaryColor),
                  textController: temaController, colorLine: ColorPalette.primaryColor,
                  suffixIcon: const Icon(IconLibrary.iconFile, color: ColorPalette.primaryColor,),
                  textStyle: const TextStyle(fontSize: 15), enabled: true, toUpperCase: false,),
              const SizedBox(height: 20,),
              MyTextfieldIcon(textController: _timeT,
                labelText: Texts.estimatedTime,
                labelStyle: const TextStyle(fontSize: 14, color: ColorPalette.primaryColor),
                suffixIcon: const Icon(IconLibrary.iconWatch, color: ColorPalette.primaryColor,),
                textStyle: const TextStyle(fontSize: 14), colorLine: ColorPalette.primaryColor,
                enabled: false, toUpperCase: false,
                onTap: () async {
                  await MyDateUtils.displayTimePicker(context, _timeT, timeOfDay, false);
                },keyboardType: null, onChanged: null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        OutlinedButtonIVRA(text: Texts.cancel,
          onPressed: () {
            temaController.text = "";
            _timeT.text = "";
            Navigator.of(context).pop();
          },
        ),
        ElevatedButtonIVRA(text: Texts.accept,
          onPressed: () {
            if(temaController.text != ""){
              String time = "";
              if(_timeT.text != ""){
                time = _timeT.text;
                time = time.replaceAll("PM", "");
              }
              agregarTema(temaController.text,time);

              temaController.text = "";
              time= "";
              _timeT.text = "";
              Navigator.pop(context);
            }else{
              CustomSnackBar.showInfoSnackBar(context, Texts.completeError);
            }
          },
        ),
      ],
    );
  }
  Widget alertDialogEditarTema(StateSetter setState1 ,Tema tema2){
    return CustomAlertDialog(
      title: Texts.editTopic,
      content: Padding(
        padding: const EdgeInsets.all(1),
        child: Form(
          child: Column(
            children: [
              const SizedBox(height: 15,),
              MyTextfieldIcon(labelText: Texts.topic,
                labelStyle: const TextStyle(fontSize: 15, color: ColorPalette.primaryColor),
                textController: temaController, colorLine: ColorPalette.primaryColor,
                suffixIcon: const Icon(IconLibrary.iconFile, color: ColorPalette.primaryColor,),
                textStyle: const TextStyle(fontSize: 15), toUpperCase: false,),
              const SizedBox(height: 20,),
              MyTextfieldIcon(textController: _timeT,
                labelText: Texts.estimatedTime,
                labelStyle: const TextStyle(fontSize: 14, color: ColorPalette.primaryColor),
                suffixIcon: const Icon(IconLibrary.iconWatch, color: ColorPalette.primaryColor,),
                textStyle: const TextStyle(fontSize: 14), colorLine: ColorPalette.primaryColor,
                enabled: false, toUpperCase: false,
                onTap: () async {
                  await MyDateUtils.displayTimePicker(context, _timeT, timeOfDay, false);
                },keyboardType: null, onChanged: null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        OutlinedButtonIVRA(text: Texts.cancel,
          onPressed: () {
            temaController.text = "";
            _timeT.text = "";
            Navigator.of(context).pop();
          },
        ),
        ElevatedButtonIVRA(text: Texts.accept,
          onPressed: () {
            if(temaController.text != ""){
              String time = "";
              if(_timeT.text != ""){
                time = _timeT.text;
                time = time.replaceAll("PM", "");
              }
              setState(() {
                tema2.tema = temaController.text;
                tema2.tiempoEstimado = time;
              });
              temaController.text = "";
              time= "";
              _timeT.text = "";
              Navigator.pop(context);
            }else{
              CustomSnackBar.showInfoSnackBar(context, Texts.completeError);
            }
          },
        ),
      ],
    );
  }
  Widget alertDialogAgregarAcuerdo(StateSetter setState,BuildContext context){
    return CustomAlertDialog(
      title: Texts.newAgreement,
      content: Padding(
        padding: const EdgeInsets.all(1),
        child: Form(
          child: Column(
            children: [
              MyTextfieldIcon(labelText: Texts.agreement, labelStyle: const TextStyle(fontSize: 15, color: ColorPalette.primaryColor),
                  textController: acuerdoController, colorLine: ColorPalette.primaryColor,
                  suffixIcon: const Icon(IconLibrary.iconFile, color: ColorPalette.primaryColor,),
                  textStyle: const TextStyle(fontSize: 15),toUpperCase: false,),
              const SizedBox(height: 10,),
              MyDropdown(dropdownItems: dropdownItemsAsistentes,
                lugarController: responsableController,
                suffixIcon: const Icon(IconLibrary.iconPerson,
                    color: ColorPalette.primaryColor),
                textStyle: const TextStyle(fontSize: 12),
                selectedItem: selectedItem,
                onPressed: (newValue) {
                  setState(() {selectedItem = newValue!;});
                },
              ),
              const SizedBox(height: 10,),
              const Text(Texts.commitmentDate),
              const SizedBox(height: 5),
              MyButton(onTap: () async {
                await MyDateUtils.displayDatePicker(context, _dateA, selected, initial, last);
                setState(() {fechaAcuerdo = _dateA.text;});
              }, text: fechaAcuerdo, padding: 15, margin: 10, borderRadius: 15,
                  colorText: ColorPalette.backgroundColor, colorButton: ColorPalette.primaryColor,
                  suffixIcon: const Icon(IconLibrary.iconCalendar, color: ColorPalette.backgroundColor,),
                  prefixIcon: null
              ),
            ],
          ),
        ),
      ),

      actions: [
        OutlinedButtonIVRA(text: Texts.cancel,
          onPressed: () {
            acuerdoController.text = "";
            fechaAcuerdo = Texts.select;
            Navigator.pop(context);
          },
        ),

        ElevatedButtonIVRA(text: Texts.accept,
            onPressed: () {
              Asistente? asistenteEncontrado;
              for(var element in listAsistentes){
                print(element.nombreCompleto);
                if(element.nombreCompleto == selectedItem){
                  asistenteEncontrado = element;
                }
              }
              if(asistenteEncontrado != null && acuerdoController.text != "" && fechaAcuerdo !="Seleccionar"){
                agregarAcuerdo(acuerdoController.text, selectedItem, asistenteEncontrado.personaID, fechaAcuerdo);
                print(selectedValue);
                acuerdoController.text = "";
                fechaAcuerdo = Texts.select;
                Navigator.pop(context);
              }else{
                CustomSnackBar.showInfoSnackBar(context, Texts.completeError);
              }
            })
      ],
    );
  }
  Widget alertDialogEditarAcuerdo(StateSetter setState1 ,Acuerdo acuerdo2){
    return CustomAlertDialog(
      title: Texts.editAgreement,
      content: Padding(
        padding: const EdgeInsets.all(1),
        child: Form(
          child: Column(
            children: [
              MyTextfieldIcon(labelText: Texts.agreement, labelStyle: const TextStyle(fontSize: 15, color: ColorPalette.primaryColor),
                textController: acuerdoController, colorLine: ColorPalette.primaryColor,
                suffixIcon: const Icon(IconLibrary.iconFile, color: ColorPalette.primaryColor,),
                textStyle: const TextStyle(fontSize: 15), enabled: true, toUpperCase: false,),
              const SizedBox(height: 10,),
              MyDropdown(dropdownItems: dropdownItemsAsistentes,
                lugarController: responsableController,
                suffixIcon: const Icon(IconLibrary.iconPerson, color: ColorPalette.primaryColor),
                textStyle: const TextStyle(fontSize: 12), selectedItem: selectedItem,
                onPressed: (newValue) {
                  setState1(() {selectedItem = newValue!;});
                },
              ),
              const SizedBox(height: 10,),
              const Text(Texts.commitmentDate),
              const SizedBox(height: 5),
              MyButton(onTap: () async {
                await MyDateUtils.displayDatePicker(context, _dateA, selected, initial, last);
                setState1(() {fechaAcuerdo = _dateA.text;});
              }, text: fechaAcuerdo, padding: 15, margin: 10, borderRadius: 15,
                  colorText: ColorPalette.backgroundColor, colorButton: ColorPalette.primaryColor,
                  suffixIcon: const Icon(IconLibrary.iconCalendar, color: ColorPalette.backgroundColor,),
                  prefixIcon: null
              ),
            ],
          ),
        ),
      ),
      actions: [
        OutlinedButtonIVRA(text: Texts.cancel,
          onPressed: () {
            acuerdoController.text = "";
            fechaAcuerdo = Texts.select;
            Navigator.pop(context);
          },
        ),
        ElevatedButtonIVRA(text: Texts.accept,
            onPressed: () {
              Asistente? asistenteEncontrado;
              for(var element in listAsistentes){
                print(element.nombreCompleto);
                if(element.nombreCompleto == selectedItem){
                  asistenteEncontrado = element;
                }
              }
              if(asistenteEncontrado != null && acuerdoController.text != "" && fechaAcuerdo !="Seleccionar"){
                setState(() {
                  acuerdo2.acuerdo = acuerdoController.text;
                  acuerdo2.empleado = selectedItem;
                  acuerdo2.personaID = asistenteEncontrado!.personaID;
                  acuerdo2.fechaCompromiso = fechaAcuerdo;
                });
                acuerdoController.text = "";
                fechaAcuerdo = Texts.select;
                Navigator.pop(context);
              }else{
                CustomSnackBar.showInfoSnackBar(context, Texts.completeError);
              }
            })
      ],
    );
  }

  Future<void> getDatos(AsistenteProvider asistenteProvider) async {
    List<Asistente>? asistentes = await asistenteProvider.getPersonas();
    autocompleteAsistentes =  await asistentes!.map((asistente) => asistente.nombreCompleto).toList();
    listAsistentesAutocomplete = await asistentes;
  }
  Future<void> postMinuta(ReunionProvider reunionProvider, AsistenteProvider asistenteProvider,
      ReunionPersonaProvider reunionPersonaProvider, AcuerdoProvider acuerdoProvider, TemaProvider temaProvider, BuildContext context)  async {
    try{
      String proximaFecha = "";
      bool error = false;
      if(fechaProximaReunion != "Fecha proxima reunión"){
        proximaFecha = fechaProximaReunion;
      }
      //print(proximaFecha);
      Reunion reunion = Reunion(horaInicio: "${_timeC.text}:00",
          horaFin: "${timeOfDay2?.hour}:${timeOfDay2?.minute.toString().padLeft(2, '0')}:00",
          empleadoID: widget.empleadoID,
          fecha: _dateC.text,
          proximaFecha: proximaFecha,
          lugarID: widget.lugarID,
          reunionID: 0
      );
      //int reunionID = await reunionProvider.getReunionID();
      bool reunionInsertada = await reunionProvider.postReunion(reunion, context);
      if (reunionInsertada) {
        int reunionID = await reunionProvider.getReunionID();
        if (reunionID > 0){
          for(int i = 0; i < listTemas.length; i++){
            listTemas[i].reunionID =reunionID;
            bool temaInsertado = await temaProvider.postTema(listTemas[i]);
            if (!temaInsertado) {
              // Ocurrió un error al insertar el acuerdo
              print('Error al insertar tema');
              error = true;
            }
          }
          for(int i = 0; i < listAsistentes.length; i++){
            if(listAsistentes[i].personaID == 0){
              //print(listAsistentes[i].nombreCompleto + " post");
              bool asistenteInsertado = await asistenteProvider.postAsistente(listAsistentes[i]);
              if (asistenteInsertado){
                int personaNuevaID = await asistenteProvider.getPersonaId(listAsistentes[i].nombreCompleto);
                if (personaNuevaID > 0) {
                  listAsistentes[i].personaID = personaNuevaID;
                  setState(() {});
                  ReunionPersona reunionPersona = ReunionPersona(reunionID: reunionID,
                      asistencia: listAsistentes[i].asistencia==1? true : false, personaID: listAsistentes[i].personaID);
                  bool reunionPersonaInsertada = await reunionPersonaProvider.postReunionPersona(reunionPersona);
                  if (!reunionPersonaInsertada) {
                    // Ocurrió un error al insertar ReunionPersona
                    print('Error al insertar ReunionPersona');
                    error = true;
                  }
                } else {
                  // No se pudo obtener el ID del nuevo asistente
                  print('Error al obtener el ID del asistente');
                  error = true;
                }
              }else {
                // Ocurrió un error al insertar el nuevo asistente
                print('Error al insertar asistente');
                error = true;
              }
            }else{
              ReunionPersona reunionPersona = ReunionPersona(reunionID: reunionID,
                  asistencia: listAsistentes[i].asistencia==1? true : false, personaID: listAsistentes[i].personaID);

              bool reunionPersonaInsertada = await reunionPersonaProvider.postReunionPersona(reunionPersona);
              if (!reunionPersonaInsertada) {
                // Ocurrió un error al insertar ReunionPersona
                print('Error al insertar ReunionPersona');
                error = true;
              }
            }
          }
          for(int i = 0; i < listAcuerdos.length; i++){
            print(listAcuerdos[i].personaID);
            Asistente? personaID;
            if(listAcuerdos[i].personaID == 0){
              print(listAcuerdos[i].empleado);
              personaID = listAsistentes.firstWhere(
                      (asistente) => asistente.nombreCompleto == listAcuerdos[i].empleado);
              listAcuerdos[i].personaID = personaID.personaID;
              print(listAcuerdos[i].personaID);
            }
            listAcuerdos[i].reunionID = reunionID;
            bool acuerdoInsertado = await acuerdoProvider.postAcuerdo(listAcuerdos[i]);
            if (!acuerdoInsertado) {
              // Ocurrió un error al insertar el acuerdo
              print('Error al insertar acuerdo');
              error = true;
            }
          }

        }else {
          // No se obtuvo un ID válido para la reunión
          print('Error al obtener el ID de la reunión');
          error = true;
        }
      }else {
        // Ocurrió un error al insertar la reunión
        print('Error al insertar la reunión');
        error = true;
      }
      if(!error){
        errorMinuta = false;
        //CustomSnackBar.showSuccessSnackBar(context, Texts.successAddMinuta);
      }else{
        errorMinuta = true;
      }
    }catch(e){
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
      print('Error al inserta minuta: $e');
      errorMinuta = true;
    }
  }
  Future<void> generarReporte() async{
    try{
      //await Future.delayed(const Duration(seconds: 1));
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
                      _buildBox(pw.Text("Reporte minutas", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)), context,0,0),
                      _buildBox(pw.Text("Fecha: ${selected.year}-${selected.month}-${selected.day}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)), context,0,5),
                    ]
                ),
                pw.SizedBox(height: 30),

                pw.Row(mainAxisAlignment:  pw.MainAxisAlignment.spaceBetween, children: [
                  pw.Text("Convocó : ${widget.convoco}"),
                  pw.Text("Hora inicio : ${_timeC.text}"),
                ]),
                pw.SizedBox(height: 10),
                pw.Row(mainAxisAlignment:  pw.MainAxisAlignment.spaceBetween, children: [
                  pw.Text("Lugar : ${widget.lugar}"),
                  pw.Text("Hora fin : ${timeOfDay2?.hour}:${timeOfDay2?.minute.toString().padLeft(2, '0')}"),
                ]),
                pw.SizedBox(height: 10),
                pw.Divider(height: 5, color: PdfColor.fromHex("#000000")),
                pw.SizedBox(height: 10),
                pw.Text("TEMAS", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
                pw.SizedBox(height: 10),
                pw.Container(width: 600,  child: pw.Padding(padding: const pw.EdgeInsets.all(5),
                    child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceAround,children: [
                      pw.Container(width: 350,child: pw.Flexible(child: pw.Text("Tema",
                          style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold,)))),
                      pw.Container(width: 100,child: pw.Flexible(child: pw.Text("Tiempo Estimado",
                          style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold,), textAlign: pw.TextAlign.center))),
                    ]))),
                for (int j = 0; j < listTemas.length; j++) ...[
                  pw.Container(width: 600,  child: pw.Padding(padding: const pw.EdgeInsets.all(5),
                      child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceAround,children: [
                        pw.SizedBox(width: 350,child: pw.Flexible(child: pw.Text(listTemas[j].tema != null? listTemas[j].tema! : "N/D",
                            style: const pw.TextStyle(fontSize: 10)))),
                        pw.SizedBox(width: 100,child: pw.Flexible(child: pw.Text(listTemas[j].tiempoEstimado != null? (listTemas[j].tiempoEstimado != ""? listTemas[j].tiempoEstimado!  : "N/D") : "N/D",
                            style: const pw.TextStyle(fontSize: 10), textAlign: pw.TextAlign.center))),
                      ])), color: j%2 == 0? PdfColor.fromHex("#e7e7e7") : PdfColor.fromHex("#ffffff")),
                  pw.Divider(height: 1, color: PdfColor.fromHex("#bbbbbb")),
                ],
                pw.SizedBox(height: 10),
                pw.Text("PARTICIPANTES", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
                pw.SizedBox(height: 10),
                pw.Container(width: 600,  child: pw.Padding(padding: const pw.EdgeInsets.all(5),
                    child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceAround,children: [
                      pw.Container(width: 80,child: pw.Flexible(child: pw.Text("Nombre",
                          style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold,)))),
                      pw.Container(width: 80,child: pw.Flexible(child: pw.Text("Email",
                          style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold,), textAlign: pw.TextAlign.center))),
                      pw.Container(width: 55,child: pw.Flexible(child: pw.Text("Asistencia",
                          style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold,), textAlign: pw.TextAlign.center))),
                    ]))),
                for (int j = 0; j < listAsistentes.length; j++) ...[
                  pw.Container(width: 600,  child: pw.Padding(padding: const pw.EdgeInsets.all(5),
                      child: pw.Row(children: [
                        pw.Container(width: 150,child: pw.Flexible(child: pw.Text(listAsistentes[j].nombreCompleto,
                            style: const pw.TextStyle(fontSize: 10)))),
                        pw.Container(width: 200,child: pw.Flexible(child: pw.Text(listAsistentes[j].correo!,
                            style: const pw.TextStyle(fontSize: 10), textAlign: pw.TextAlign.center))),
                        pw.Container(width: 90,child: pw.Flexible(child: pw.Text(listAsistentes[j].asistencia == 1? "Asistió" : "No asistió",
                            style: const pw.TextStyle(fontSize: 10), textAlign: pw.TextAlign.center))),
                      ])), color: j%2 == 0? PdfColor.fromHex("#e7e7e7") : PdfColor.fromHex("#ffffff")),
                  pw.Divider(height: 1, color: PdfColor.fromHex("#bbbbbb")),
                ],
                pw.SizedBox(height: 10),
                pw.Divider(height: 5, color: PdfColor.fromHex("#000000")),
                pw.SizedBox(height: 10),
                pw.Text("ACUERDOS", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
                pw.Container(width: 600,  child: pw.Padding(padding: const pw.EdgeInsets.all(5),
                    child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceAround,children: [
                      pw.Container(width: 120,child: pw.Flexible(child: pw.Text("Acuerdo",
                          style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold,)))),
                      pw.Container(width: 70,child: pw.Flexible(child: pw.Text("Responsable",
                          style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold,), textAlign: pw.TextAlign.center))),
                      pw.Container(width: 45,child: pw.Flexible(child: pw.Text("Fecha entrega",
                          style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold,), textAlign: pw.TextAlign.center))),
                    ]))),
                for (int j = 0; j < listAcuerdos.length; j++) ...[
                  pw.Container(width: 550,  child: pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Row(children: [
                    pw.Container(width: 200, child: pw.Flexible(child: pw.Text(listAcuerdos[j].acuerdo,
                        style: const pw.TextStyle(fontSize: 10)))),
                    pw.Container(width: 150, child: pw.Flexible(child: pw.Text(listAcuerdos[j].empleado != null? listAcuerdos[j].empleado! : "N/D",
                        style: const pw.TextStyle(fontSize: 10), textAlign: pw.TextAlign.center))),
                    pw.Container(width: 120, child: pw.Flexible(child: pw.Text(listAcuerdos[j].fechaCompromiso,
                        style: const pw.TextStyle(fontSize: 10), textAlign: pw.TextAlign.center)))
                  ])), color: j%2 == 0? PdfColor.fromHex("#e7e7e7") : PdfColor.fromHex("#ffffff")),
                  pw.Divider(height: 1, color: PdfColor.fromHex("#bbbbbb")),
                ],
              ],
          )
        ];
      }));

      String nombre = "Reporte de Minutas${selected.year}_${selected.month}_${selected.day}";
      String path = pathDefault;
      final file = File(path+ nombre +".pdf");
      await file.writeAsBytes(await pdf.save());
      print("Path : " + path);


      //CustomSnackBar.showSuccessSnackBar(context, "Reporte generado con exito");
      final result = await Share.shareXFiles([XFile(path+ nombre +".pdf")], text: 'Reporte de minuta');

      if (result.status == ShareResultStatus.success) {
        print('Thank you for sharing the picture!');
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
  Future<bool> mostrarDialogoDeConfirmacion(BuildContext context) async {
    return await showDialog(
      barrierDismissible: false,
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(Texts.alertExit),
          content: const Text(Texts.alertRegistryExit),
          actions: <Widget>[
            OutlinedButtonIVRA(
              onPressed: () {Navigator.of(context).pop(false);},
              text: Texts.no,
            ),
            ElevatedButtonIVRA(
              onPressed: () {Navigator.of(context).pop(true);},
              text: Texts.yes,
            ),
          ],
        );
      },
    );
  }
}
