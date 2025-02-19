/*
@autor: Fabrizio Moreno Mejía
@contacto: fabriziomm2001@gmail.com
@fecha creación: 14-12-2023
 */
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:ivra_app/utils/icon_library.dart';
import 'package:ivra_app/utils/texts.dart';
import 'package:ivra_app/views/RastreoPedidos/menu_rutas.dart';
import 'package:ivra_app/views/RastreoPedidos/paginas_pedido.dart';
import 'package:ivra_app/widgets/customSnackBar.dart';
import 'package:ivra_app/widgets/elevated_button_decoration.dart';
import '../../controllers/RastreoPedidosController/guiaEntregaDetails.dart';
import '../../controllers/RastreoPedidosController/guiaIDController.dart';
import '../../controllers/RastreoPedidosController/guiaInfoBasicaController.dart';
import '../../controllers/RastreoPedidosController/guiaObtenerClienteController.dart';
import '../../controllers/RastreoPedidosController/guiaStatusEntregaController.dart';
import '../../controllers/RastreoPedidosController/referenciaEntregaController.dart';
import '../../controllers/RastreoPedidosController/rutaIDController.dart';
import '../../controllers/usuarioProvider.dart';
import '../../models/RastreoPedidosModels/RutaID.dart';
import '../../models/RastreoPedidosModels/guiaEntregaDetails.dart';
import '../../models/RastreoPedidosModels/guiaID.dart';
import '../../models/RastreoPedidosModels/guiaInfoBasica.dart';
import '../../models/RastreoPedidosModels/guiaObtenerCliente.dart';
import '../../models/RastreoPedidosModels/guiaStatusEntrega.dart';
import '../../models/RastreoPedidosModels/referenciaEntrega.dart';
import '../../models/usuario.dart';
import '../../utils/color_palette.dart';
import '../../widgets/ElevatedButton.dart';
import '../../widgets/customAlertDialog.dart';
import '../../widgets/loadingDialog.dart';
import '../../widgets/my_textfieldicon.dart';
import '../../widgets/outlinedButton.dart';
import '../../widgets/QEScanScreen.dart';

class MenuRastreoScreen extends StatefulWidget{
  MenuRastreoScreen({Key? key}) : super(key:key);
  @override
  _MenuRastreoScreen createState() => _MenuRastreoScreen();
}

class _MenuRastreoScreen extends State<MenuRastreoScreen>{

  TextEditingController textEditingController = TextEditingController();
  final guiaEntregasProvider = GuiaInfoBasicaProvider();
  final referenciaEntregaProvider = ReferenciaEntregaProvider();
  final guiaEntregaDetailsProvider = GuiaEntregaDetailsProvider();
  final guiaObtenerClienteProvider = GuiaObtenerClienteProvider();
  final guiaStatusEntregaProvider = GuiaStatusEntregaProvider();

  final guiaIDProvider = GuiaIDProvider();
  final rutaIDProvider = RutaIDProvider();
  final usuarioProvider = UsuarioProvider();
  Usuario? usuario;
  String usuarioId = "";
  double width = 0, height = 0;
  @override
  void initState(){
    super.initState();
    getUsuario();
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
        body:
        SingleChildScrollView(
          child: Container(
              color: ColorPalette.backgroundSecondaryColor,
              child: Column(
                children: [
                  Container(
                      width:width,
                      height:height/2,
                      padding: const EdgeInsets.only(top: 35),
                      decoration: const BoxDecoration(
                        color: ColorPalette.primaryColor,
                        borderRadius: BorderRadius.vertical(bottom: Radius.circular(20))
                      ),
                      child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                        Padding(padding: const EdgeInsets.symmetric(horizontal: 20,vertical: 10),child:
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                          GestureDetector(onTap: irAtras,child: const Icon(IconLibrary.iconBack, color: ColorPalette.backgroundColor),),
                          const Text(Texts.orderTracking, style: TextStyle(color: ColorPalette.backgroundColor, fontSize: 20),),
                          const SizedBox(width: 1,)
                        ],),
                        ),
                        Container(height: height/2-140, width: height/2-140,
                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(365), color: ColorPalette.backgroundColor,),
                          child: Padding(padding: const EdgeInsets.all(10),child: Container(
                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(365), color: ColorPalette.backgroundSecondaryColor,),
                            child: Image.asset("assets/delivery.png",scale: 1200/height,),),),),
                        const SizedBox(width: 1,)
                      ],)// Color del recuadro superior
                  ),
                  Container(
                      width:width,
                      height:height/2,
                      color: ColorPalette.backgroundSecondaryColor,
                      child: Column(mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 35,),
                          Padding(padding: const EdgeInsets.symmetric(horizontal: 40),
                            child: MyElevatedButtonIcon(
                              text: "  ${Texts.seeRoutes}", colorText: ColorPalette.backgroundColor,
                              colorBackground: ColorPalette.primaryColor,
                              colorForeground: ColorPalette.textColor,
                              size: 80,
                              iconL: Image.asset("assets/ruta.png", width: height/18,),
                              iconR: const Icon(IconLibrary.iconNext, color: ColorPalette.backgroundColor,),
                              onPre: () async {
                                Navigator.push(context, MaterialPageRoute(
                                    builder: (context) => const MenuRutasScreen())
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 30,),
                          if(usuarioId != "")...[
                            //Usuarios de administradores
                            if (usuarioId == "7AF42DB8-9735-475F-9163-5795C1F81F72" ||
                                usuarioId == "E220150A-CFD6-443B-98EC-5904DDA6EC7A" ||
                                usuarioId == "2835774D-8C24-443D-9AD3-2AC5CB210D5A" ||
                                usuarioId == "E4EAD7A4-DD03-47F4-8F55-A79F536A7274" ||
                                usuarioId == "EE688023-E2A2-439B-B7D5-9AE7F77AD1FB"
                            )...[
                              //Text("da")
                            ]else...[
                              if(Platform.isAndroid || Platform.isIOS)...[
                                Padding(padding: const EdgeInsets.symmetric(horizontal: 40),
                                  child: MyElevatedButtonIcon(
                                    text: "  Entregar",
                                    colorText: ColorPalette.backgroundColor,
                                    colorBackground: ColorPalette.primaryColor,
                                    colorForeground: ColorPalette.textColor,
                                    size: 80,
                                    iconL: Image.asset("assets/entrega.png", width: height/18,),
                                    iconR: const Icon(IconLibrary.iconNext, color: ColorPalette.backgroundColor),
                                    onPre: () async {
                                      await Navigator.push(context,
                                          MaterialPageRoute(builder: (context) => QRScanScreen(title: Texts.scanCode,
                                              floatingIcon: GestureDetector(onTap: (){
                                                showDialog(context: context, barrierDismissible: false,
                                                    builder:(BuildContext context){
                                                      return StatefulBuilder(
                                                          builder: (BuildContext context, StateSetter setState)
                                                          {
                                                            return ScaffoldMessenger(child: Builder(
                                                              builder: (context) => Scaffold(
                                                                  backgroundColor: Colors.transparent,
                                                                  body: alertDialogNumeroNota(setState, context)
                                                              ),
                                                            )
                                                            );
                                                          }
                                                      );
                                                    });
                                              }, child:Container(height: 80, width: 80,
                                                decoration: BoxDecoration(borderRadius: BorderRadius.circular(30), color: ColorPalette.primaryColor),
                                                child: const Icon(Icons.edit, color: ColorPalette.backgroundColor, size: 30,),),)
                                          )))
                                          .then((code) async {
                                        if(code!= null){
                                          if (code.isNotEmpty) {
                                            setState(() {
                                              print(code);
                                            });
                                            await getRuta(code);
                                          }
                                        }
                                      });
                                    },
                                  ),
                                ),
                              ]
                            ],
                          ]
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
    return Scaffold(
        body:
        SingleChildScrollView(
          child: Container(color: ColorPalette.backgroundSecondaryColor,
              child: Row(
                children: [
                  Container(width:width/2, height:height,
                      padding: const EdgeInsets.only(top: 35),
                      decoration: const BoxDecoration(
                        color: ColorPalette.primaryColor,
                        borderRadius: BorderRadius.horizontal(right: Radius.circular(20)),
                      ),
                      child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                        Padding(padding: const EdgeInsets.symmetric(horizontal: 20,vertical: 10),child:
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                          GestureDetector(onTap: irAtras,child: const Icon(IconLibrary.iconBack, color: ColorPalette.backgroundColor),),
                          const Text(Texts.orderTracking, style: TextStyle(color: ColorPalette.backgroundColor, fontSize: 20),),
                          const SizedBox(width: 1,)
                        ],),
                        ),
                        Container(height: width/2-140, width: width/2-140,
                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(365), color: ColorPalette.backgroundColor,),
                          child: Padding(padding: const EdgeInsets.all(10),child: Container(
                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(365), color: ColorPalette.backgroundSecondaryColor,),
                            child: Image.asset("assets/delivery.png",scale: 1200/width,),),),),
                        const SizedBox(width: 1,)
                      ],)// Color del recuadro superior
                  ),
                  SizedBox(width:width/2, height:height,
                      child: Column(mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 35,),
                          Padding(padding: const EdgeInsets.symmetric(horizontal: 40),
                            child: MyElevatedButtonIcon(
                              text: "  ${Texts.seeRoutes}",
                              colorText: ColorPalette.backgroundColor,
                              colorBackground: ColorPalette.primaryColor,
                              colorForeground: ColorPalette.textColor, size: 80,
                              iconL: Image.asset("assets/ruta.png", width: MediaQuery.of(context).size.height/18,),
                              iconR: const Icon(IconLibrary.iconNext, color: ColorPalette.backgroundColor,),
                              onPre: () async {
                                Navigator.push(context, MaterialPageRoute(
                                    builder: (context) => const MenuRutasScreen())
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 30,),
                          if(usuarioId != "")...[
                            //Usuarios de administradores
                            if (usuarioId == "7AF42DB8-9735-475F-9163-5795C1F81F72" ||
                                usuarioId == "E220150A-CFD6-443B-98EC-5904DDA6EC7A" ||
                                usuarioId == "2835774D-8C24-443D-9AD3-2AC5CB210D5A" ||
                                usuarioId == "E4EAD7A4-DD03-47F4-8F55-A79F536A7274" ||
                                usuarioId == "EE688023-E2A2-439B-B7D5-9AE7F77AD1FB"
                            )...[]else...[
                              if(Platform.isAndroid || Platform.isIOS)...[
                                Padding(padding: const EdgeInsets.symmetric(horizontal: 40),
                                  child: MyElevatedButtonIcon(text: "  Entregar",
                                    colorText: ColorPalette.backgroundColor,
                                    colorBackground: ColorPalette.primaryColor,
                                    colorForeground: ColorPalette.textColor, size: 80,
                                    iconL: Image.asset("assets/entrega.png", width: MediaQuery.of(context).size.height/18,),
                                    iconR: const Icon(IconLibrary.iconNext, color: ColorPalette.backgroundColor),
                                    onPre: () async {
                                      await Navigator.push(context,
                                          MaterialPageRoute(builder: (context) => QRScanScreen(title: Texts.scanCode,
                                              floatingIcon: GestureDetector(onTap: (){
                                                showDialog(context: context, barrierDismissible: false,
                                                    builder:(BuildContext context){
                                                      return StatefulBuilder(
                                                          builder: (BuildContext context, StateSetter setState)
                                                          {
                                                            return ScaffoldMessenger(child: Builder(
                                                              builder: (context) => Scaffold(
                                                                  backgroundColor: Colors.transparent,
                                                                  body: alertDialogNumeroNota(setState, context)
                                                              ),
                                                            )
                                                            );
                                                          }
                                                      );
                                                    });
                                              }, child:Container(height: 80, width: 80,
                                                decoration: BoxDecoration(borderRadius: BorderRadius.circular(30), color: ColorPalette.primaryColor),
                                                child: const Icon(Icons.edit, color: ColorPalette.backgroundColor, size: 30,),),)
                                          )))
                                          .then((code) async {
                                        if(code!= null){
                                          if (code.isNotEmpty) {
                                            setState(() {
                                              print("a");
                                              print(code);
                                              print("b");
                                            });
                                            await getRuta(code);
                                          }
                                        }
                                      });
                                    },
                                  ),
                                ),
                              ]
                            ],
                          ]
                        ],
                      )// Color del recuadro inferior
                  )
                ],
              )
          ),
        )
    );
  }
  Future<void> getUsuario () async{
    try{
      usuario = await usuarioProvider.getUsuario();
      if(usuario != null){
        if(usuario?.idUsuario != null){
          usuarioId = usuario!.idUsuario!;
          usuarioId = usuarioId.toUpperCase();
          print(usuarioId);
          setState(() {});
        }
      }
    }catch(e){
      print(e);
    }

  }
  void irAtras(){Navigator.pop(context);}
  Widget alertDialogNumeroNota(StateSetter setState, BuildContext context){
    return CustomAlertDialog(title: Texts.enterNumberNote,
      content: Padding(padding: const EdgeInsets.all(1),
        child: Form(
          child: Column(
            children: [
              const SizedBox(height: 15,),
              MyTextfieldIcon(labelText: Texts.noteNumber,
                labelStyle: const TextStyle(fontSize: 15, color: ColorPalette.primaryColor),
                textController: textEditingController, colorLine: ColorPalette.primaryColor,
                suffixIcon: const Icon(IconLibrary.iconFile, color: ColorPalette.primaryColor,),
                textStyle: const TextStyle(fontSize: 15), toUpperCase: false,
                keyboardType: TextInputType.number, ),
            ],
          ),
        ),
      ),
      actions: [
        OutlinedButtonIVRA(text: Texts.cancel,
            onPressed: () {Navigator.pop(context);}),
        ElevatedButtonIVRA(text: Texts.accept,
            onPressed: () async {
              if(textEditingController.text != ""){
                Navigator.pop(context);
                await getRuta(textEditingController.text);
              }else{
                CustomSnackBar.showInfoSnackBar(context, Texts.completeError);
              }
            }
        )
      ],
    );
  }
  Future<void> getRuta(String code)async {
    LoadingDialog.showLoadingDialog(context, Texts.loadingData);
    try{
      usuario = await usuarioProvider.getUsuario();
      if(usuario!= null){
        print(usuario!.idUsuario);
        List<RutaID> rutaId = await rutaIDProvider.getRutaID(usuario!.idUsuario!);
        print(rutaId.first.rutaID);
        List<GuiaID> guiaID = await guiaIDProvider.getGuiaID(code, rutaId.first.rutaID);
        String guiaEntregaDetailsId = await guiaID.first.guiaDeEntrega_DetailsID;

        List<GuiaInfoBasica> infoBasica = await guiaEntregasProvider.getGuiasInfoBasica(guiaEntregaDetailsId);
        List<ReferenciaEntrega> listReferencia = await referenciaEntregaProvider.getReferenciaEntrega(guiaEntregaDetailsId);
        String referencia = listReferencia.first.referencia.replaceAll("K", "");
        List<GuiaEntregaDetails> listGuiaEntregas = await guiaEntregaDetailsProvider.getGuiasEntregaInfo(referencia);
        List<GuiaObtenerCliente> guiaObtenerCliente = await guiaObtenerClienteProvider.getGuiaObtenerCliente(guiaEntregaDetailsId);
        List<GuiaStatusEntrega> guiaStatusEntrega = await guiaStatusEntregaProvider.getGuiaStatusEntrega(guiaEntregaDetailsId);

        LoadingDialog.hideLoadingDialog(context);
        if(infoBasica.isNotEmpty && listGuiaEntregas.isNotEmpty && guiaObtenerCliente.isNotEmpty){
          await Navigator.pushReplacement(context, MaterialPageRoute(
              builder: (context) => PaginasPedidoScreen(guiaEntregasID: guiaEntregaDetailsId,
                infoBasica: infoBasica, listGuiaEntregas: listGuiaEntregas, listGuiaObtenerCliente: guiaObtenerCliente, listGuiaStatusEntrega: guiaStatusEntrega,)),
          );
          textEditingController.text="";
        }else{
          CustomSnackBar.showErrorSnackBar(context, Texts.errorGettingData);
        }
      }
    }catch(e){
      LoadingDialog.hideLoadingDialog(context);
      print(e);
      CustomSnackBar.showErrorSnackBar(context, Texts.errorGettingData);
    }
  }
}

