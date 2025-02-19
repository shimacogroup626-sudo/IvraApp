/*
@autor: Fabrizio Moreno Mejía
@contacto: fabriziomm2001@gmail.com
@fecha creación: 18-10-2023
 */
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ivra_app/models/MinutasModels/asistente.dart';
import 'package:ivra_app/models/MinutasModels/lugar.dart';
import 'package:ivra_app/controllers/MinutasControllers/asistenteController.dart';
import 'package:ivra_app/controllers/MinutasControllers/lugarController.dart';
import 'package:ivra_app/utils/icon_library.dart';
import 'package:ivra_app/utils/texts.dart';
import 'package:ivra_app/views/Minutas/minuta_a_reunion_registro_screen.dart';
import 'package:ivra_app/views/Minutas/minuta_consultar_screen.dart';
import 'package:ivra_app/widgets/autocomplete_decoration.dart';
import 'package:ivra_app/widgets/customSnackBar.dart';
import 'package:ivra_app/widgets/elevated_button_decoration.dart';
import 'package:ivra_app/widgets/handleException.dart';
import 'package:ivra_app/widgets/header_decoration.dart';
import '../../utils/color_palette.dart';
import '../../widgets/ElevatedButton.dart';
import '../../widgets/customAlertDialog.dart';
import '../../widgets/loadingDialog.dart';
import '../../widgets/outlinedButton.dart';

class MinutaMenuScreen extends StatefulWidget{
  MinutaMenuScreen({Key? key}) : super(key:key);
  @override
  _MinutaMenuScreen createState() => _MinutaMenuScreen();
}

class _MinutaMenuScreen extends State<MinutaMenuScreen>{
  final lugarController = TextEditingController();
  final asistenteController = TextEditingController();

  String? selectedValueLugar;
  String? selectedValuePersona;
  List<String> dropdownItemsAsistentes = [];
  List<String> dropdownItemsLugares = [];
  List<Asistente> listAsistentes = [];
  List<Lugar> listLugares = [];
  bool errorGet = false;

  double width = 0, height = 0;
  final asistenteProvider = AsistenteProvider();
  final lugarProvider = LugarProvider();

  @override
  void init(){
    super.initState();
  }
  @override
  Widget build(BuildContext context){
    width = MediaQuery.of(context).size.width;
    height = MediaQuery.of(context).size.height;
    return OrientationBuilder(
      builder: (context, orientation){
        return orientation == Orientation.portrait?
        portraitMenu() :
        landscapeMenu();
      },
    );
  }
  Widget portraitMenu(){
    return Scaffold(
        body:SingleChildScrollView(
          child: Container(
              color: ColorPalette.backgroundSecondaryColor,
              child: Column(children: [
                  Container(width:width, height:height/2,
                      padding: const EdgeInsets.only(top: 35),
                      decoration: const BoxDecoration(color: ColorPalette.primaryColor,
                        borderRadius: BorderRadius.vertical(bottom: Radius.circular(20))
                      ),
                      child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                        HeaderDecoration(width: MediaQuery.of(context).size.width, title: Texts.minutesButton, top: 0,),
                        Image.asset("assets/logo_minutas.png",scale: 1200/height,),
                        const SizedBox()
                      ],)// Color del recuadro superior
                  ),
                  Container(
                      width:width,
                      height:height/2,
                      color: ColorPalette.backgroundSecondaryColor,
                      child: Column(mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Padding(padding: const EdgeInsets.symmetric(horizontal: 40),
                            child: MyElevatedButtonIcon(
                              text: Texts.newMinute,
                              colorText: ColorPalette.backgroundColor,
                              colorBackground: ColorPalette.primaryColor,
                              colorForeground: ColorPalette.textColor,
                              size: 80,
                              iconL: Image.asset("assets/logo_minuta_nueva.png", ),
                              iconR: const Icon(IconLibrary.iconNext, color: ColorPalette.backgroundColor,),
                              onPre: () async {
                                LoadingDialog.showLoadingDialog(context, Texts.loadingData);
                                await getDatos(asistenteProvider, lugarProvider);
                                LoadingDialog.hideLoadingDialog(context);
                                if(!errorGet){
                                  showDialog(context: context, barrierDismissible: false,
                                      builder:(BuildContext context){
                                        return StatefulBuilder(
                                            builder: (BuildContext context, StateSetter setState)
                                            {
                                              return ScaffoldMessenger(child: Builder(
                                                builder: (context) => Scaffold(
                                                    backgroundColor: Colors.transparent,
                                                    body: CustomAlertDialog(title: Texts.minuteRecord,
                                                      content: Padding(
                                                        padding: EdgeInsets.all(1),
                                                        child: Form(
                                                          child: Column(
                                                            children: [
                                                              MyAutocomplete(
                                                                onValueChange: handleValueChangedLugar,
                                                                labelText: Texts.meetingPlace,
                                                                labelStyle: TextStyle(color: ColorPalette.primaryColor),
                                                                dropdownItems: dropdownItemsLugares,
                                                                textController: lugarController,
                                                                colorLine: ColorPalette.primaryColor,
                                                                suffixIcon: Icon(IconLibrary.iconHome,
                                                                    color: ColorPalette.primaryColor),
                                                                textStyle: TextStyle(color: ColorPalette.primaryColor),
                                                                onValueChanged: handleAutocompleteValueChangedLugar,
                                                                toUppercase: false,
                                                              ),
                                                              SizedBox(height: 15,),
                                                              MyAutocomplete(
                                                                onValueChange: handleValueChangedPersona,
                                                                labelText: Texts.summoned,
                                                                labelStyle: TextStyle(
                                                                    color: ColorPalette.primaryColor),
                                                                dropdownItems: dropdownItemsAsistentes,
                                                                textController: asistenteController,
                                                                colorLine: ColorPalette.primaryColor,
                                                                suffixIcon: Icon(IconLibrary.iconPerson,
                                                                    color: ColorPalette.primaryColor),
                                                                textStyle: TextStyle(color: ColorPalette.primaryColor),
                                                                onValueChanged: handleAutocompleteValueChangedPersona,
                                                                toUppercase: true,
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                      actions: [
                                                        OutlinedButtonIVRA(
                                                            text: Texts.cancel,
                                                            onPressed: () {
                                                              selectedValueLugar = null;
                                                              selectedValuePersona = null;
                                                              Navigator.pop(context);
                                                            }),
                                                        ElevatedButtonIVRA(
                                                            text: Texts.accept,
                                                            onPressed: () async {
                                                              if((selectedValueLugar != null) && selectedValuePersona != null){
                                                                print(selectedValueLugar);
                                                                print(selectedValuePersona);
                                                                String lugar, convoco;
                                                                int lugarID;
                                                                String? empleadoID;
                                                                lugar = selectedValueLugar!;
                                                                convoco = selectedValuePersona!;
                                                                Asistente? asistenteEncontrado = listAsistentes.firstWhere(
                                                                        (asistente) => asistente.nombreCompleto == convoco,
                                                                    orElse: () => Asistente(personaID: 0, nombreCompleto: "", correo: "", empleadoID: "", asistencia: 0, estatus: 0)
                                                                );
                                                                empleadoID = asistenteEncontrado.empleadoID;
                                                                Lugar? lugarEncontrado = listLugares.firstWhere(
                                                                        (lugar) => lugar.lugar.toUpperCase() == selectedValueLugar?.toUpperCase(),
                                                                    orElse: () => Lugar(estado: true, lugar: selectedValueLugar!, lugarID: 0)
                                                                );
                                                                lugarID = lugarEncontrado.lugarID;
                                                                if(asistenteEncontrado.personaID != 0){
                                                                  if(lugarEncontrado.lugarID == 0){
                                                                    print(lugarEncontrado.lugar);
                                                                    print(lugarEncontrado.estado);
                                                                    bool lugarPost = await lugarProvider.postAcuerdo(lugarEncontrado);
                                                                    print(lugarPost);
                                                                    print(lugarEncontrado.lugarID);
                                                                    if(lugarPost){
                                                                      int lugarID = await lugarProvider.getLugarID();
                                                                      lugarEncontrado.lugarID = lugarID;
                                                                      selectedValueLugar = null;
                                                                      selectedValuePersona = null;
                                                                      SystemChrome.setPreferredOrientations([
                                                                        DeviceOrientation.portraitUp,
                                                                        DeviceOrientation.portraitDown,
                                                                        DeviceOrientation.landscapeLeft,
                                                                        DeviceOrientation.landscapeRight,
                                                                      ]);
                                                                      Navigator.pushReplacement(context, MaterialPageRoute(
                                                                          builder: (context) => MinutaReunionRegistroScreen(
                                                                            lugar: lugar,
                                                                            convoco: convoco, empleadoID: empleadoID!, lugarID: lugarID,))
                                                                      );
                                                                    }
                                                                  }else{
                                                                    selectedValueLugar = null;
                                                                    selectedValuePersona = null;
                                                                    Navigator.pushReplacement(context, MaterialPageRoute(
                                                                        builder: (context) => MinutaReunionRegistroScreen(lugar: lugar,
                                                                          convoco: convoco, empleadoID: empleadoID!, lugarID: lugarID,))
                                                                    );
                                                                  }
                                                                }else{
                                                                  CustomSnackBar.showInfoSnackBar(context, Texts.selectValidName);
                                                                }
                                                              }else{
                                                                CustomSnackBar.showInfoSnackBar(context, Texts.completeError);
                                                              }
                                                            })
                                                      ],
                                                    )
                                                ),
                                              )
                                              );
                                            }
                                        );
                                      });
                                }
                              },
                            ),
                          ),
                          const SizedBox(height: 30,),
                          Padding(padding: const EdgeInsets.symmetric(horizontal: 40),
                            child: MyElevatedButtonIcon(text: Texts.consultMinute,
                              colorText: ColorPalette.backgroundColor,
                              colorBackground: ColorPalette.primaryColor,
                              colorForeground: ColorPalette.textColor, size: 80,
                              iconL: Image.asset("assets/logo_minuta_consultar.png", ),
                              iconR: const Icon(IconLibrary.iconNext, color: ColorPalette.backgroundColor),
                              onPre: (){
                                Navigator.push(context, MaterialPageRoute(
                                    builder: (context) => const MinutaConsultarScreen())
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 30,),
                        ],
                      )// Color del recuadro inferior
                  )
                ],
              )
          ),
        )
    );
  }
  Widget landscapeMenu(){
    return Scaffold(body: SingleChildScrollView(
          child: Container(color: ColorPalette.backgroundSecondaryColor,
              child: Row(children: [
                  Container(width:width/2, height:height,
                      padding: const EdgeInsets.only(top: 35),
                      decoration: const BoxDecoration(color: ColorPalette.primaryColor,
                        borderRadius: BorderRadius.horizontal(right: Radius.circular(20))
                      ),
                      child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        Padding(padding: const EdgeInsets.symmetric(horizontal: 20,vertical: 10),child:
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                          GestureDetector(onTap: irAtras,child: const Icon(IconLibrary.iconBack, color: ColorPalette.backgroundColor),),
                          const Text(Texts.minutesButton, style: TextStyle(color: ColorPalette.backgroundColor, fontSize: 20),),
                          const SizedBox()
                        ],
                        ),
                        ),
                        Image.asset("assets/logo_minutas.png",scale: 1200/width,),
                        const SizedBox(width: 1,)
                      ],)// Color del recuadro superior
                  ),
                  Container(
                      width:width/2,
                      height:height,
                      color: ColorPalette.backgroundSecondaryColor,
                      child: Column(mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Padding(padding: const EdgeInsets.symmetric(horizontal: 40),
                            child: MyElevatedButtonIcon(
                              text: Texts.newMinute, colorText: ColorPalette.backgroundColor,
                              colorBackground: ColorPalette.primaryColor,
                              colorForeground: ColorPalette.textColor, size: 80,
                              iconL: Image.asset("assets/logo_minuta_nueva.png", ),
                              iconR: const Icon(IconLibrary.iconNext, color: ColorPalette.backgroundColor,),
                              onPre: () async {
                                LoadingDialog.showLoadingDialog(context, Texts.loadingData);
                                await getDatos(asistenteProvider, lugarProvider);
                                LoadingDialog.hideLoadingDialog(context);
                                if(!errorGet){
                                  showDialog(context: context, barrierDismissible: false,
                                      builder:(BuildContext context){
                                        return StatefulBuilder(
                                            builder: (BuildContext context, StateSetter setState)
                                            {
                                              return ScaffoldMessenger(child: Builder(
                                                builder: (context) => Scaffold(
                                                    backgroundColor: Colors.transparent,
                                                    body: CustomAlertDialog(
                                                      title: Texts.minuteRecord,
                                                      content: Padding(
                                                        padding: EdgeInsets.all(1),
                                                        child: Form(
                                                          child: Column(
                                                            children: [
                                                              MyAutocomplete(
                                                                onValueChange: handleValueChangedLugar,
                                                                labelText: Texts.meetingPlace,
                                                                labelStyle: TextStyle(
                                                                    color: ColorPalette.primaryColor),
                                                                dropdownItems: dropdownItemsLugares,
                                                                textController: lugarController,
                                                                colorLine: ColorPalette.primaryColor,
                                                                suffixIcon: Icon(IconLibrary.iconHome,
                                                                    color: ColorPalette.primaryColor),
                                                                textStyle: TextStyle(color: ColorPalette.primaryColor),
                                                                onValueChanged: handleAutocompleteValueChangedLugar,
                                                                toUppercase: false,
                                                              ),
                                                              SizedBox(height: 15,),
                                                              MyAutocomplete(
                                                                onValueChange: handleValueChangedPersona,
                                                                labelText: Texts.summoned,
                                                                labelStyle: TextStyle(
                                                                    color: ColorPalette.primaryColor),
                                                                dropdownItems: dropdownItemsAsistentes,
                                                                textController: asistenteController,
                                                                colorLine: ColorPalette.primaryColor,
                                                                suffixIcon: Icon(IconLibrary.iconPerson,
                                                                    color: ColorPalette.primaryColor),
                                                                textStyle: TextStyle(color: ColorPalette.primaryColor),
                                                                onValueChanged: handleAutocompleteValueChangedPersona,
                                                                toUppercase: true,
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                      actions: [
                                                        OutlinedButtonIVRA(
                                                            text: Texts.cancel,
                                                            onPressed: () {
                                                              selectedValueLugar = null;
                                                              selectedValuePersona = null;
                                                              Navigator.pop(context);
                                                            }),
                                                        ElevatedButtonIVRA(
                                                            text: Texts.accept,
                                                            onPressed: () async {
                                                              if((selectedValueLugar != null) && selectedValuePersona != null){
                                                                print(selectedValueLugar);
                                                                print(selectedValuePersona);
                                                                String lugar, convoco;
                                                                int lugarID;
                                                                String? empleadoID;

                                                                lugar = selectedValueLugar!;
                                                                convoco = selectedValuePersona!;
                                                                Asistente? asistenteEncontrado = listAsistentes.firstWhere(
                                                                        (asistente) => asistente.nombreCompleto == convoco,
                                                                    orElse: () => Asistente(personaID: 0, nombreCompleto: "", correo: "", empleadoID: "", asistencia: 0, estatus: 0)
                                                                );
                                                                empleadoID = asistenteEncontrado.empleadoID;
                                                                Lugar? lugarEncontrado = listLugares.firstWhere(
                                                                        (lugar) => lugar.lugar.toUpperCase() == selectedValueLugar?.toUpperCase(),
                                                                    orElse: () => Lugar(estado: true, lugar: selectedValueLugar!, lugarID: 0)
                                                                );
                                                                lugarID = lugarEncontrado.lugarID;
                                                                if(asistenteEncontrado.personaID != 0){
                                                                  if(lugarEncontrado.lugarID == 0){
                                                                    print(lugarEncontrado.lugar);
                                                                    print(lugarEncontrado.estado);
                                                                    bool lugarPost = await lugarProvider.postAcuerdo(lugarEncontrado);
                                                                    print(lugarPost);
                                                                    print(lugarEncontrado.lugarID);
                                                                    if(lugarPost){
                                                                      int lugarID = await lugarProvider.getLugarID();
                                                                      lugarEncontrado.lugarID = lugarID;
                                                                      selectedValueLugar = null;
                                                                      selectedValuePersona = null;
                                                                      Navigator.pushReplacement(context, MaterialPageRoute(
                                                                          builder: (context) => MinutaReunionRegistroScreen(
                                                                            lugar: lugar,
                                                                            convoco: convoco,
                                                                            empleadoID: empleadoID!,
                                                                            lugarID: lugarID,))
                                                                      );
                                                                    }
                                                                  }else{
                                                                    selectedValueLugar = null;
                                                                    selectedValuePersona = null;
                                                                    Navigator.pushReplacement(context, MaterialPageRoute(
                                                                        builder: (context) => MinutaReunionRegistroScreen(lugar: lugar,
                                                                          convoco: convoco, empleadoID: empleadoID!, lugarID: lugarID,))
                                                                    );
                                                                  }
                                                                }else{
                                                                  CustomSnackBar.showInfoSnackBar(context, Texts.selectValidName);
                                                                }
                                                              }else{
                                                                CustomSnackBar.showInfoSnackBar(context, Texts.completeError);
                                                              }
                                                            })
                                                      ],
                                                    )
                                                ),
                                              )
                                              );
                                            }
                                        );
                                      });
                                }
                              },
                            ),
                          ),
                          const SizedBox(height: 30,),
                          Padding(padding: const EdgeInsets.symmetric(horizontal: 40),
                            child: MyElevatedButtonIcon(text: Texts.consultMinute,
                              colorText: ColorPalette.backgroundColor,
                              colorBackground: ColorPalette.primaryColor,
                              colorForeground: ColorPalette.textColor, size: 80,
                              iconL: Image.asset("assets/logo_minuta_consultar.png", ),
                              iconR: const Icon(IconLibrary.iconNext, color: ColorPalette.backgroundColor),
                              onPre: (){
                                Navigator.push(context, MaterialPageRoute(
                                    builder: (context) => const MinutaConsultarScreen())
                                );
                              },
                            ),
                          ),
                        ],
                      )// Color del recuadro inferior
                  )
                ],
              )

          ),
        )
    );
  }
  void irAtras(){Navigator.pop(context);}

  Future<void> getDatos(AsistenteProvider asistenteProvider, LugarProvider lugarProvider) async {
    try{
      List<Asistente> asistentes = await asistenteProvider.getAsistentes();
      List<Lugar> lugares = await lugarProvider.lugares;
      listAsistentes = await asistentes;
      listLugares = await lugares;
      dropdownItemsAsistentes =  await asistentes.map((asistente) => asistente.nombreCompleto).toList();
      dropdownItemsLugares = await lugares.map((lugar) => lugar.lugar).toList();

      await Future.delayed(const Duration(seconds: 1));
    }catch (error){
      errorGet = true;
      ConnectionExceptionHandler().handleConnectionException(context, error);
    }
  }// Variable para almacenar el valor seleccionado

  void handleAutocompleteValueChangedLugar(String? value) {
    setState(() {selectedValueLugar = value;});
  }
  void handleValueChangedLugar(String? value) {
    setState(() {selectedValueLugar = value;});
  }
  void handleAutocompleteValueChangedPersona(String? value) {
    setState(() {selectedValuePersona = value;});
  }
  void handleValueChangedPersona(String? value) {
    setState(() {selectedValuePersona = value;});
  }
}

