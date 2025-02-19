/*
@autor: Fabrizio Moreno Mejía
@contacto: fabriziomm2001@gmail.com
@fecha creación: 18-12-2023
 */
import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:getwidget/components/tabs/gf_segment_tabs.dart';
import 'package:ivra_app/controllers/RastreoPedidosController/guiaStatusEntregaController.dart';
import 'package:ivra_app/controllers/RastreoPedidosController/insercionEntregaController.dart';
import 'package:ivra_app/controllers/RastreoPedidosController/rastreoPedidosController.dart';
import 'package:flutter/material.dart';
import 'package:ivra_app/models/RastreoPedidosModels/guiaEntregaDetails.dart';
import 'package:ivra_app/models/RastreoPedidosModels/guiaInfoBasica.dart';
import 'package:ivra_app/models/RastreoPedidosModels/guiaObtenerCliente.dart';
import 'package:ivra_app/models/RastreoPedidosModels/guiaStatusEntrega.dart';
import 'package:ivra_app/models/RastreoPedidosModels/insercionEntrega.dart';
import 'package:ivra_app/utils/color_palette.dart';
import 'package:ivra_app/utils/icon_library.dart';
import 'package:ivra_app/utils/texts.dart';
import 'package:ivra_app/widgets/dropdown_decoration.dart';
import 'package:ivra_app/widgets/loadingDialog.dart';
import 'package:ivra_app/widgets/my_button_decoration.dart';
import 'package:ivra_app/widgets/my_textfieldicon.dart';
import 'package:shimmer/shimmer.dart';
import 'package:signature/signature.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';
import '../../models/RastreoPedidosModels/guiasEntregas.dart';
import '../../widgets/ElevatedButton.dart';
import '../../widgets/appBar_decoration.dart';
import '../../widgets/customAlertDialog.dart';
import '../../widgets/customNoData.dart';
import '../../widgets/customSnackBar.dart';
import '../../widgets/handleException.dart';
import '../../widgets/outlinedButton.dart';

class PaginasPedidoScreen extends StatefulWidget{
  String guiaEntregasID;
  List<GuiaInfoBasica> infoBasica;
  List<GuiaEntregaDetails> listGuiaEntregas;
  List<GuiaObtenerCliente> listGuiaObtenerCliente;
  List<GuiaStatusEntrega> listGuiaStatusEntrega;
  PaginasPedidoScreen({Key? key, required this.guiaEntregasID, required this.infoBasica, required this.listGuiaEntregas,
    required this.listGuiaObtenerCliente, required this.listGuiaStatusEntrega
  }) : super(key:key);
  @override
  _PaginasPedidoScreenScreen createState() => _PaginasPedidoScreenScreen();
}

class _PaginasPedidoScreenScreen extends State<PaginasPedidoScreen> with TickerProviderStateMixin{
  List<GuiaEntrega> listGuias = [];
  final guiaEntregasProvider = GuiasEntregaProvider();
  late TabController tabController;
  double width = 0, height = 0;
  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    width = MediaQuery.of(context).size.width;
    height = MediaQuery.of(context).size.height;
    return Scaffold(backgroundColor: ColorPalette.backgroundSecondaryColor,
        appBar: myAppBar("Información", null, context),
        body: SingleChildScrollView(child: Column(
          children: [
            Container(
              color: ColorPalette.backgroundSecondaryColor,
              child: Column(
                children: [
                  const SizedBox(height: 10,),
                  list(context)
                ],
              ),
            )
          ],
        ),)
    );
  }

  Widget list(BuildContext context) {
    return Padding(padding: const EdgeInsets.symmetric(horizontal: 5),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GFSegmentTabs(
              border: Border.all(color: ColorPalette.primaryColor),
              indicatorColor: ColorPalette.primaryColor,
              height: 50, width: MediaQuery.of(context).size.width,
              tabController: tabController,
              length: 3,
              unselectedLabelColor: ColorPalette.primaryColor,
              tabs: const <Widget>[
                Text(Texts.clientInfo, textAlign: TextAlign.center,
                  style: (TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),),
                Text(Texts.orderInfo, textAlign: TextAlign.center,
                  style: (TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),),
                Text(Texts.deliveryInfo, textAlign: TextAlign.center,
                  style: (TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            SizedBox(height:  MediaQuery.of(context).size.height, width: MediaQuery.of(context).size.width,
              child: TabBarView(
                controller: tabController,
                children: [
                  // Contenido para "Información del cliente"
                  ClienteInformationTab(guiaEntregasDetailsID: widget.guiaEntregasID, infoBasica: widget.infoBasica,),
                  // Contenido para "Información de pedido"
                  PedidoInformationTab(guiaEntregasDetailsID: widget.guiaEntregasID, listGuiaEntregas: widget.listGuiaEntregas,),
                  // Contenido para "Información de entrega"
                  EntregaInformationTab(guiaEntregasDetailsID: widget.guiaEntregasID, listGuiaObtenerCliente: widget.listGuiaObtenerCliente, listStatusEntrega: widget.listGuiaStatusEntrega,),
                ],
              ),)
          ],
        ));
  }

  void irAtras() async {
    Navigator.of(context).pop();
  }
  Future<bool> mostrarDialogoDeConfirmacion(BuildContext context) async {
    return await showDialog(barrierDismissible: false, context: context,
      builder: (context) {
        return AlertDialog(title: const Text(Texts.alertExit),
          content: const Text(Texts.alertRegistryExit),
          actions: <Widget>[
            OutlinedButtonIVRA(
              onPressed: () {Navigator.of(context).pop(false);},
              text: "No",
            ),
            ElevatedButtonIVRA(
              onPressed: () {Navigator.of(context).pop(true);},
              text: "Sí",
            ),
          ],
        );
      },
    );
  }
  Future<List<GuiaEntrega>> getDatos() async {
    try {
      return listGuias;
    } catch (e) {
      print('${Texts.errorGettingData}: $e');
      return [];
    }
  }
}
class ClienteInformationTab extends StatefulWidget{
  String guiaEntregasDetailsID;

  List<GuiaInfoBasica> infoBasica;
  ClienteInformationTab({Key? key, required this.guiaEntregasDetailsID, required this.infoBasica
  }) : super(key:key);
  @override
  _ClienteInformationTab createState() => _ClienteInformationTab();
}
class _ClienteInformationTab extends State<ClienteInformationTab> {

  TextEditingController textNumeroController = TextEditingController();
  TextEditingController clienteController = TextEditingController();
  TextEditingController direccionEntregaController = TextEditingController();
  TextEditingController direccionEspecialController = TextEditingController();
  TextEditingController telefono1Controller = TextEditingController();
  TextEditingController telefono2Controller = TextEditingController();
  TextEditingController horarioController = TextEditingController();
  GuiaInfoBasica? guiaInfoBasica;

  final UrlLauncherPlatform launcher = UrlLauncherPlatform.instance;
  @override
  void initState() {
    super.initState();
    getInfo();
    const timeLimit = Duration(seconds: 10);
    Timer(timeLimit, ()
    {
      if (guiaInfoBasica == null) {
        setState(() {});
      }
    });
  }
  @override
  Widget build(BuildContext context) {
    return Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Column(children: [
      MyTextfieldIcon(labelText: Texts.number, textController: textNumeroController, colorLine: ColorPalette.primaryColor,
        enabled: false, toUpperCase: false, labelStyle: const TextStyle(color: ColorPalette.primaryColor,
            fontSize: 20, fontWeight: FontWeight.bold),
        suffixIcon: const Icon(IconLibrary.iconNumber, color: ColorPalette.primaryColor,),),
      MyTextfieldIcon(labelText: Texts.client, textController: clienteController, colorLine: ColorPalette.primaryColor,
        enabled: false, toUpperCase: false, labelStyle: const TextStyle(color: ColorPalette.primaryColor,
            fontSize: 20, fontWeight: FontWeight.bold),
        suffixIcon: const Icon(IconLibrary.iconUser, color: ColorPalette.primaryColor,),),
      MyTextfieldIcon(labelText: Texts.deliveryAddress, textController: direccionEntregaController, colorLine: ColorPalette.primaryColor,
        enabled: false, toUpperCase: false, labelStyle: const TextStyle(color: ColorPalette.primaryColor,
            fontSize: 20, fontWeight: FontWeight.bold),
        suffixIcon: const Icon(IconLibrary.iconMap, color: ColorPalette.primaryColor,), onTap: (){
        String direccion =  direccionEntregaController.text;
        if(direccion != ""  && direccion != Texts.noRegistered){
          openMap(direccion);
        }else{
          CustomSnackBar.showInfoSnackBar(context, Texts.notContainLocation);
        }
        },),
      MyTextfieldIcon(labelText: Texts.specialAddress, textController: direccionEspecialController, colorLine: ColorPalette.primaryColor,
        enabled: false, toUpperCase: false, labelStyle: const TextStyle(color: ColorPalette.primaryColor,
            fontSize: 20, fontWeight: FontWeight.bold),
        suffixIcon: const Icon(IconLibrary.iconMap, color: ColorPalette.primaryColor,), onTap: (){
          String direccion =  direccionEspecialController.text;
          if(direccion != ""  && direccion != Texts.noRegistered){
            openMap(direccion);
          }else{
            CustomSnackBar.showInfoSnackBar(context, Texts.notContainLocation);
          }
        },),
      MyTextfieldIcon(labelText: "Teléfono 1", textController: telefono1Controller, colorLine: ColorPalette.primaryColor,
        enabled: false, toUpperCase: false, labelStyle: const TextStyle(color: ColorPalette.primaryColor,
            fontSize: 20, fontWeight: FontWeight.bold),
        suffixIcon: const Icon(IconLibrary.iconPhone, color: ColorPalette.primaryColor,), onTap: (){
          String telefono =  telefono1Controller.text;
          if(telefono != ""  && telefono != Texts.noRegistered){
            _makePhoneCall(telefono);
          }else{
            CustomSnackBar.showInfoSnackBar(context, Texts.notContainPhone);
          }
        },),
      MyTextfieldIcon(labelText: "Teléfono 2", textController: telefono2Controller, colorLine: ColorPalette.primaryColor,
        enabled: false, toUpperCase: false, labelStyle: const TextStyle(color: ColorPalette.primaryColor,
            fontSize: 20, fontWeight: FontWeight.bold),
        suffixIcon: const Icon(IconLibrary.iconPhone, color: ColorPalette.primaryColor,), onTap: (){
          String telefono =  telefono2Controller.text;
          if(telefono != ""  && telefono != Texts.noRegistered){
            _makePhoneCall(telefono);
          }else{
            CustomSnackBar.showInfoSnackBar(context, Texts.notContainPhone);
          }
        },),
      MyTextfieldIcon(labelText: Texts.hourReception, textController: horarioController, colorLine: ColorPalette.primaryColor,
        enabled: false, toUpperCase: false, labelStyle: const TextStyle(color: ColorPalette.primaryColor,
            fontSize: 20, fontWeight: FontWeight.bold),
        suffixIcon: const Icon(IconLibrary.iconWatch, color: ColorPalette.primaryColor,),)
    ],));// ... tu contenido para "Información del cliente"
  }

  Future<void> getInfo() async {
    try{
      List<GuiaInfoBasica> infoBasica = widget.infoBasica;
      if(infoBasica.first.nombre != null){
        guiaInfoBasica = infoBasica.first;
        print(guiaInfoBasica!.nombre!);
        textNumeroController.text = guiaInfoBasica!.numero.toString();
        clienteController.text = guiaInfoBasica!.nombre.toString();
        direccionEntregaController.text = guiaInfoBasica!.direccion != ""? (guiaInfoBasica!.direccion != null? guiaInfoBasica!.direccion.toString() : "NO REGISTRADO") : "NO REGISTRADO";
        direccionEspecialController.text = guiaInfoBasica!.direccionEspecial!= ""? (guiaInfoBasica!.direccionEspecial != null? guiaInfoBasica!.direccionEspecial.toString() : "NO REGISTRADO") : "NO REGISTRADO";
        telefono1Controller.text = guiaInfoBasica!.telefono1 != ""? (guiaInfoBasica!.telefono1 != null? guiaInfoBasica!.telefono1.toString() : "NO REGISTRADO") : "NO REGISTRADO";
        telefono2Controller.text = guiaInfoBasica!.telefono2 != ""? (guiaInfoBasica!.telefono2!= null? guiaInfoBasica!.telefono2.toString() : "NO REGISTRADO") : "NO REGISTRADO";
        horarioController.text = guiaInfoBasica!.horarioDeRecepcion != ""? (guiaInfoBasica!.horarioDeRecepcion!= null? guiaInfoBasica!.horarioDeRecepcion.toString() : "NO REGISTRADO")  : "NO REGISTRADO";
      }
      setState(() {});
    }catch(e){
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
    }
  }

  void openMap(String ubicacion) async {
    // URL con la ubicación específica (latitud y longitud).
    final url = 'https://www.google.com/maps?q=$ubicacion'; // Reemplaza con tu ubicación.
    Uri uri = Uri.parse(url);
    await _launchInBrowser(uri);
  }
  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber,);
    await launchUrl(launchUri);
  }
  Future<void> _launchInBrowser(Uri url) async {
    if (!await launchUrl(url, mode: LaunchMode.externalApplication,)) {
      throw Exception('Could not launch $url');
    }
  }
}

class PedidoInformationTab extends StatefulWidget{
  String guiaEntregasDetailsID;
  List<GuiaEntregaDetails> listGuiaEntregas;
  PedidoInformationTab({Key? key, required this.guiaEntregasDetailsID, required this.listGuiaEntregas
  }) : super(key:key);
  @override
  _PedidoInformationTab createState() => _PedidoInformationTab();
}
class _PedidoInformationTab extends State<PedidoInformationTab> {
  List<GuiaEntregaDetails> listGuias = [];
  bool _isLoading = true;
  double total = 0;

  @override
  void initState() {
    super.initState();
    getGuiasEntrega();
    const timeLimit = Duration(seconds: 10);
    Timer(timeLimit, () {
      if(listGuias.isEmpty){
        setState(() {
          _isLoading = false;
        });
      }else{
        _isLoading = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(backgroundColor: ColorPalette.backgroundSecondaryColor,
        body: RefreshIndicator(onRefresh: (() async {await getGuiasEntrega();}),
            color: ColorPalette.primaryColor,
            child: SingleChildScrollView(child: Column(children: [
              const SizedBox(height: 10,),
              FutureBuilder<List<GuiaEntregaDetails>>(
                future: getDatos(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return Center(
                        child: _buildLoadingIndicator(10));
                  } else {
                    final reunionLista = snapshot.data ?? [];
                    if (reunionLista.isEmpty) {
                      if (_isLoading) {
                        return Center(child: _buildLoadingIndicator(10));
                      } else {
                        return Center(child: NoDataWidget());
                      }
                    } else {//list(context, reunionLista);
                      return list(context, reunionLista);
                    }
                  }
                },
              )
            ],),)
        )
    );// ... tu contenido para "Información de pedido"
  }

  Widget list(BuildContext context, List<GuiaEntregaDetails> reunionList) {
    return Padding(padding: const EdgeInsets.symmetric(horizontal: 5),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: ColorPalette.primaryColor),
              child: Padding(padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('Importe : \$${total}', style: const TextStyle(color: ColorPalette.backgroundColor))
              ],),),),
            const SizedBox(height: 5),
            for(int i = 0; i < reunionList.length; i++)...[
              Card(color: Colors.white, borderOnForeground: true, elevation: 10,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)
                  ),
                  child: Padding(padding: const EdgeInsets.symmetric(
                      horizontal: 15, vertical: 15),
                    child: Column(mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(children: [
                              Text("MATERIAL",
                                style: TextStyle(color: ColorPalette.primaryColor,
                                    fontSize: 15, fontWeight: FontWeight.bold),)
                            ],),
                          ],),
                        Row(children: [Text(reunionList[i].nombre)],),
                        Row(children: [
                          const Text("ROLLOS: ", style: TextStyle(color: ColorPalette.primaryColor,
                              fontSize: 15, fontWeight: FontWeight.bold)),
                          Text(reunionList[i].totalRegistros.toString())
                        ],),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          SizedBox(width: MediaQuery.of(context).size.width/3-20,
                            child: const Text("PRECIO", textAlign: TextAlign.start,
                              style: TextStyle(color: ColorPalette.primaryColor,
                                  fontSize: 15, fontWeight: FontWeight.bold))),
                          SizedBox(width: MediaQuery.of(context).size.width/3-20,
                            child: const Text("TOTAL", textAlign: TextAlign.start,
                                style: TextStyle(color: ColorPalette.primaryColor,
                                    fontSize: 15, fontWeight: FontWeight.bold))),
                          SizedBox(width: MediaQuery.of(context).size.width/3-20,
                              child: const Text("UNIDAD", textAlign: TextAlign.start,
                                  style: TextStyle(color: ColorPalette.primaryColor,
                                    fontSize: 15, fontWeight: FontWeight.bold,
                                  ))),
                        ],),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          SizedBox(width: MediaQuery.of(context).size.width/3-20,
                              child: Text(reunionList[i].precio.toString(), textAlign: TextAlign.start,)),
                          SizedBox(width: MediaQuery.of(context).size.width/3-20,
                              child: Text(reunionList[i].cantidad, textAlign: TextAlign.start,)),
                          SizedBox(width: MediaQuery.of(context).size.width/3-20,
                              child: Text(reunionList[i].unidad, textAlign: TextAlign.start,)),
                        ],),
                        const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Text("DIMENSIONADO",
                            style: TextStyle(color: ColorPalette.primaryColor,
                                fontSize: 15, fontWeight: FontWeight.bold),)
                        ],),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Text("${reunionList[i].totalRegistros} X ${reunionList[i].cantidad}")
                        ],),
                      ],
                    ),
                  )
              )
            ],
          ],
        ));
  }

  Widget _buildLoadingIndicator(int n) {
    List<Widget> buttonList = List.generate(n, (index) {
      return Padding(padding: const EdgeInsets.symmetric(horizontal: 5), child: Card(
          color: Colors.white, borderOnForeground: true, elevation: 10,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10)
          ),
          child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
              child: Column(mainAxisSize: MainAxisSize.min,
                children: [
                  Shimmer.fromColors(
                    baseColor: Colors.grey.shade300,
                    highlightColor: Colors.grey.shade100,
                    enabled: true,
                    child: Column(children: [
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            height: 16.5, margin: const EdgeInsets.fromLTRB(
                              8, 3, 8, 0),
                            width: 100,
                            decoration: BoxDecoration(
                              color: Colors.grey,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ],),
                      Row(children: [
                        Container(
                          height: 16.5, margin: const EdgeInsets.fromLTRB(
                            8, 3, 8, 0),
                          width: MediaQuery.of(context).size.width-150, decoration:
                        BoxDecoration(
                          color: Colors.grey,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        ),
                      ],),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            height: 16.5, margin: const EdgeInsets.fromLTRB(
                              8, 3, 8, 0),
                            width: 115,
                            decoration: BoxDecoration(
                              color: Colors.grey,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ],),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            height: 16.5, margin: const EdgeInsets.fromLTRB(
                              8, 3, 8, 0),
                            width: (MediaQuery.of(context).size.width/3)-40,
                            decoration: BoxDecoration(
                              color: Colors.grey,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          Container(
                            height: 16.5, margin: const EdgeInsets.fromLTRB(
                              8, 3, 8, 0),
                            width: (MediaQuery.of(context).size.width/3)-40,
                            decoration: BoxDecoration(
                              color: Colors.grey,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          Container(
                            height: 16.5, margin: const EdgeInsets.fromLTRB(
                              8, 3, 8, 0),
                            width: (MediaQuery.of(context).size.width/3)-40,
                            decoration: BoxDecoration(
                              color: Colors.grey,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ],),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            height: 16.5, margin: const EdgeInsets.fromLTRB(
                              8, 3, 8, 0),
                            width: (MediaQuery.of(context).size.width/3)-40,
                            decoration: BoxDecoration(
                              color: Colors.grey,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          Container(
                            height: 16.5, margin: const EdgeInsets.fromLTRB(
                              8, 3, 8, 0),
                            width: (MediaQuery.of(context).size.width/3)-40,
                            decoration: BoxDecoration(
                              color: Colors.grey,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          Container(
                            height: 16.5, margin: const EdgeInsets.fromLTRB(
                              8, 3, 8, 0),
                            width: (MediaQuery.of(context).size.width/3)-40,
                            decoration: BoxDecoration(
                              color: Colors.grey,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ],),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            height: 16.5, margin: const EdgeInsets.fromLTRB(
                              8, 3, 8, 0),
                            width: 160,
                            decoration: BoxDecoration(
                              color: Colors.grey,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ],),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            height: 16.5, margin: const EdgeInsets.fromLTRB(
                              8, 3, 8, 0),
                            width: (MediaQuery.of(context).size.width)-100,
                            decoration: BoxDecoration(
                              color: Colors.grey,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ],),
                    ],
                    ),
                  ),
                ],
              )
          )
      ),);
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
  void irAtras() async {
    Navigator.of(context).pop();
  }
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
  Future<List<GuiaEntregaDetails>> getDatos() async {
    try {
      return listGuias;
    } catch (e) {
      print('${Texts.errorGettingData}: $e');
      return [];
    }
  }
  Future<void> getGuiasEntrega() async {
    List<GuiaEntregaDetails> listGuiaEntregas = widget.listGuiaEntregas;
    listGuias = listGuiaEntregas;
    total = 0;
    for(GuiaEntregaDetails x in listGuiaEntregas){
      total = total + x.t2;
    }
    setState(() {});
  }
}

class EntregaInformationTab extends StatefulWidget{
  String guiaEntregasDetailsID;

  List<GuiaObtenerCliente> listGuiaObtenerCliente;
  List<GuiaStatusEntrega> listStatusEntrega;

  EntregaInformationTab({Key? key, required this.guiaEntregasDetailsID, required this.listGuiaObtenerCliente, required this.listStatusEntrega
  }) : super(key:key);
  @override
  _EntregaInformationTab createState() => _EntregaInformationTab();
}
class _EntregaInformationTab extends State<EntregaInformationTab> {

  TextEditingController recibeController = TextEditingController();
  TextEditingController importeController = TextEditingController();
  TextEditingController comentariosController = TextEditingController();
  GuiaObtenerCliente? guiaObtenerCliente;
  bool editingRecibe = true;
  bool editingComentarios = true;
  final guiaEntregasProvider = GuiasEntregaProvider();
  final guiaStatusEntregaProvider = GuiaStatusEntregaProvider();
  String? _character = "";
  int entrega = -1;
  var exportedPoints;
  String tipo = "";

  final SignatureController _controller = SignatureController(
    penStrokeWidth: 1,
    penColor: ColorPalette.textColor,
    exportBackgroundColor: Colors.transparent,
    exportPenColor: Colors.black,
  );
  SignatureController _controller2 = SignatureController(
    penStrokeWidth: 1,
    penColor: ColorPalette.textColor,
    exportBackgroundColor: Colors.transparent,
    exportPenColor: Colors.black,
    disabled: true
  );
  String signatureBase64 = "";
  String base64String = "";
  List<String> dropDownItemsPago = Texts.dropDownItemsPago;
  String selectedItemPago = "";
  bool editEnable = true;
  List<String> dropDownItemsDevolucion = Texts.dropDownItemsDevolucion;
  String selectedItemDevolucion = "";
  InsercionEntregaProvider insercionEntregaProvider = InsercionEntregaProvider();

  @override
  void initState() {
    super.initState();
    getInfo();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: ColorPalette.backgroundSecondaryColor,
        body: RefreshIndicator(onRefresh: (() async {
          await getInfo();
        }), color: ColorPalette.primaryColor,
            child: SingleChildScrollView(
              child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Column(children: [
                    const SizedBox(height: 10,),
                    Row(mainAxisAlignment: MainAxisAlignment.end ,children: [
                      Text(tipo, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: ColorPalette.primaryColor), )
                      ],),
                    MyTextfieldIcon(labelText: "Recibe", textController: recibeController, colorLine: ColorPalette.primaryColor,
                      enabled: editEnable, toUpperCase: false, labelStyle: const TextStyle(color: ColorPalette.primaryColor),
                      suffixIcon: const Icon(IconLibrary.iconUser, color: ColorPalette.primaryColor,),),
                    MyTextfieldIcon(labelText: "Importe", textController: importeController, colorLine: ColorPalette.primaryColor,
                      enabled: false, toUpperCase: false, labelStyle: const TextStyle(color: ColorPalette.primaryColor),
                      suffixIcon: const Icon(IconLibrary.iconMoney, color: ColorPalette.primaryColor,),),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        SizedBox(width: MediaQuery.of(context).size.width/2-20,child:
                        ListTile(horizontalTitleGap: 0,contentPadding:const EdgeInsets.all(0),minLeadingWidth: 0,
                          title: const Text(Texts.delivered, style: TextStyle(fontSize: 13),), enabled: editEnable,
                          leading: Radio<String>(value: Texts.delivered, groupValue: _character,
                            onChanged: (String? value) {
                              if(editEnable){
                                setState(() {
                                    _character = value;
                                    entrega = 1;
                                });
                              }
                            }, activeColor: ColorPalette.greenColor,
                          ),
                        ),
                        ),
                        SizedBox(width: MediaQuery.of(context).size.width/2-20,child:
                        ListTile(horizontalTitleGap: 0,contentPadding:EdgeInsets.zero,minLeadingWidth: 0,
                          title: const Text(Texts.returned,style: TextStyle(fontSize: 13),), enabled: editEnable,
                          leading: Radio<String>(
                            hoverColor: ColorPalette.primaryColor,
                            value: Texts.returned, groupValue: _character,
                            onChanged: (String? value) {
                              if(editEnable){
                                setState(() {
                                    _character = value;
                                    entrega = 0;
                                });
                              }
                            },
                            activeColor: ColorPalette.redColor,
                          ),
                        )
                        )
                      ],
                    ),
                    dropDownOpcionesPago(),
                    MyTextfieldIcon(labelText: "Comentarios", textController: comentariosController, colorLine: ColorPalette.primaryColor,
                      enabled: editEnable, toUpperCase: false, labelStyle: const TextStyle(color: ColorPalette.primaryColor),
                      suffixIcon: const Icon(IconLibrary.iconFile, color: ColorPalette.primaryColor,),),
                    const SizedBox(height: 20,),
                    if(base64String != "")...[
                      const Row(children: [Text(Texts.clientSignature),],),
                      const SizedBox(height: 10,),
                      Container(width: MediaQuery.of(context).size.width-30, height: 255, color: ColorPalette.backgroundColor,
                        child: imageFromBase64String(base64String),),
                    ],
                    const SizedBox(height: 10,),
                    if(editEnable)...[
                      Row(children: [
                        SizedBox(width: 150, child: MyButton(onTap: () async {
                          await showDialog(context: context, barrierDismissible: false,
                              builder:(BuildContext context){
                                return StatefulBuilder(
                                    builder: (BuildContext context, StateSetter setState)
                                    {
                                      return ScaffoldMessenger(child: Builder(
                                        builder: (context) => Scaffold(
                                            backgroundColor: Colors.transparent,
                                            body: alertDialogAgregarFirma(setState, context)
                                        ),
                                      )
                                      );
                                    }
                                );
                              });
                          setState((){});
                        }, text: "Firma", padding: 10, margin: 5, borderRadius: 15,
                            colorText: ColorPalette.backgroundColor, colorButton: ColorPalette.primaryColor, suffixIcon: const Icon(IconLibrary.iconSignature, color: ColorPalette.backgroundColor), prefixIcon: null),
                        )
                      ],),
                      const SizedBox(height: 20,),
                      MyButton(onTap: () async {
                        showDialog(context: context, barrierDismissible: true, // Pasar el contexto actual
                            builder: (BuildContext context) {
                              return alertDialogConfirmar(Texts.saveDelivery, () async {
                                LoadingDialog.showLoadingDialog(context, Texts.savingData);
                                bool insercion = false;
                                if(_character != null){
                                  if(tipo == "FACTURA CREDITO" || tipo == "FACTURA CONTADO" ||
                                      tipo == "NOTA CREDITO" || tipo == "N0TA CREDITO"){
                                    if(recibeController.text != "" && _character == "Entregado"){
                                      if(base64String == ""){
                                        InsercionEntrega insercionEntrega = await InsercionEntrega(guiaDeEntregaID: widget.guiaEntregasDetailsID, nombreRecibe: recibeController.text, statusBoton: 3,
                                            descripcionEntrega: "ENTREGADO", foto: "SIN FOTO", firma: "SIN FIRMA", firmaServidor: "SIN FIRMA", fotoServidor: "SIN FOTO",
                                            comentarios: comentariosController.text, importe: guiaObtenerCliente!.subTotal.toString(),
                                            formaPago: "");
                                        insercion = await insertarEntrega(insercionEntrega);
                                      }else{
                                        InsercionEntrega insercionEntrega = await InsercionEntrega(guiaDeEntregaID: widget.guiaEntregasDetailsID,
                                            nombreRecibe: recibeController.text, statusBoton: 3, descripcionEntrega: "ENTREGADO",
                                            foto: "SIN FOTO", firma: "SIN FIRMA", firmaServidor: base64String, fotoServidor: "SIN FOTO",
                                            comentarios: comentariosController.text, importe: guiaObtenerCliente!.subTotal.toString(),
                                            formaPago: "");
                                        insercion = await insertarEntrega(insercionEntrega);
                                      }
                                    }else if(recibeController.text != "" && _character == "Devolución"){
                                      if(base64String == ""){
                                        InsercionEntrega insercionEntrega = await InsercionEntrega(guiaDeEntregaID: widget.guiaEntregasDetailsID,
                                            nombreRecibe: recibeController.text, statusBoton: 1, descripcionEntrega: selectedItemDevolucion,
                                            foto: "SIN FOTO", firma: "SIN FIRMA", firmaServidor: "SIN FIRMA", fotoServidor: "SIN FOTO",
                                            comentarios: comentariosController.text, importe: guiaObtenerCliente!.subTotal.toString(),
                                            formaPago: "");
                                        insercion = await insertarEntrega(insercionEntrega);
                                      }else{
                                        InsercionEntrega insercionEntrega = await InsercionEntrega(guiaDeEntregaID: widget.guiaEntregasDetailsID,
                                            nombreRecibe: recibeController.text, statusBoton: 1, descripcionEntrega: selectedItemDevolucion,
                                            foto: "SIN FOTO", firma: "", firmaServidor: base64String, fotoServidor: "SIN FOTO",
                                            comentarios: comentariosController.text, importe: guiaObtenerCliente!.subTotal.toString(),
                                            formaPago: "");
                                        insercion = await insertarEntrega(insercionEntrega);
                                      }
                                    }else{
                                      CustomSnackBar.showInfoSnackBar(context, Texts.completeError);
                                    }
                                  }else {
                                    if(recibeController.text != "" && _character == "Entregado"){
                                      print(_character);
                                      if(base64String == ""){
                                        InsercionEntrega insercionEntrega = await InsercionEntrega(guiaDeEntregaID: widget.guiaEntregasDetailsID,
                                            nombreRecibe: recibeController.text, statusBoton: 3, descripcionEntrega: "ENTREGADO",
                                            foto: "SIN FOTO", firma: "SIN FIRMA", firmaServidor: "SIN FIRMA", fotoServidor: "SIN FOTO",
                                            comentarios: comentariosController.text, importe: guiaObtenerCliente!.subTotal.toString(),
                                            formaPago: selectedItemPago);
                                        insercion = await insertarEntrega(insercionEntrega);
                                      }else{
                                        InsercionEntrega insercionEntrega = await InsercionEntrega(guiaDeEntregaID: widget.guiaEntregasDetailsID,
                                            nombreRecibe: recibeController.text, statusBoton: 3, descripcionEntrega: "ENTREGADO",
                                            foto: "SIN FOTO", firma: "SIN FIRMA", firmaServidor: base64String, fotoServidor: "SIN FOTO",
                                            comentarios: comentariosController.text, importe: guiaObtenerCliente!.subTotal.toString(),
                                            formaPago: selectedItemPago);
                                        insercion = await insertarEntrega(insercionEntrega);
                                      }
                                    }else if(recibeController.text != "" && _character == "Devolución"){
                                      if(base64String == ""){
                                        InsercionEntrega insercionEntrega = await InsercionEntrega(guiaDeEntregaID: widget.guiaEntregasDetailsID,
                                            nombreRecibe: recibeController.text, statusBoton: 1, descripcionEntrega: selectedItemDevolucion,
                                            foto: "SIN FOTO", firma: "SIN FIRMA", firmaServidor: "SIN FIRMA", fotoServidor: "SIN FOTO",
                                            comentarios: comentariosController.text, importe: guiaObtenerCliente!.subTotal.toString(),
                                            formaPago: selectedItemPago);
                                        insercion = await insertarEntrega(insercionEntrega);
                                      }else{
                                        InsercionEntrega insercionEntrega = await InsercionEntrega(guiaDeEntregaID: widget.guiaEntregasDetailsID,
                                            nombreRecibe: recibeController.text, statusBoton: 1, descripcionEntrega: selectedItemDevolucion,
                                            foto: "SIN FOTO", firma: "", firmaServidor: base64String, fotoServidor: "SIN FOTO",
                                            comentarios: comentariosController.text, importe: guiaObtenerCliente!.subTotal.toString(),
                                            formaPago: selectedItemPago);
                                        insercion = await insertarEntrega(insercionEntrega);
                                      }
                                    }else{
                                      CustomSnackBar.showInfoSnackBar(context, Texts.completeError);
                                    }
                                  }
                                }
                                LoadingDialog.hideLoadingDialog(context);
                                if(insercion){
                                  await showDialog(context: context, barrierDismissible: false,
                                      builder:(BuildContext context1){
                                        return StatefulBuilder(
                                            builder: (BuildContext context2, StateSetter setState)
                                            {
                                              return ScaffoldMessenger(child: Builder(
                                                builder: (context2) => Scaffold(
                                                    backgroundColor: Colors.transparent,
                                                    body: CustomAlertDialog(
                                                      title: Texts.registryRoute,
                                                      content: const Padding(
                                                        padding: EdgeInsets.all(1),
                                                        child: Form(
                                                          child: Column(
                                                            children: [
                                                              Text(Texts.addSuccess),
                                                              SizedBox(height: 15,),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                      actions: [
                                                        ElevatedButtonIVRA(
                                                            text: Texts.accept,
                                                            onPressed: () async {
                                                              Navigator.pop(context2);
                                                              Navigator.pop(context);
                                                            })
                                                      ],
                                                    )
                                                ),
                                              )
                                              );
                                            }
                                        );
                                      });
                                }else{
                                  CustomSnackBar.showErrorSnackBar(context, Texts.errorSavingRoute);
                                }
                                setState(() {});
                                Navigator.of(context).pop();
                              });
                            }
                        );
                      }, text: "Guardar", padding: 10, margin: 5, borderRadius: 15,
                          colorText: ColorPalette.backgroundColor, colorButton: ColorPalette.greenMenuColor,
                          suffixIcon: const Icon(IconLibrary.iconSave, color: ColorPalette.backgroundColor,), prefixIcon: null),
                    ],
            ],)),)
        )
    );// ... tu contenido para "Información del cliente"
  }

  Widget alertDialogAgregarFirma(StateSetter setState, BuildContext context){
    return CustomAlertDialog(title: Texts.registrySignature,
      content: Padding(padding: const EdgeInsets.all(1),
        child: Form(
          child: Column(
            children: [
              const SizedBox(height: 10,),
              Signature(
                key: const Key('signature'), controller: _controller,
                height: 250, width: MediaQuery.of(context).size.width-30,
                backgroundColor: ColorPalette.backgroundSecondaryColor,
              ),
            ],
          ),
        ),
      ),
      actions: [
        OutlinedButtonIVRA(text: Texts.cancel,
            onPressed: () {
              _controller.clear();
              Navigator.pop(context);
            }),
        ElevatedButtonIVRA(text: Texts.accept,
            onPressed: () async {
              try{
                var exportedPoints = _controller.points;
                if(exportedPoints.isNotEmpty){
                  _controller2 = SignatureController(points: exportedPoints, disabled: true);
                  final Uint8List? imageData = await _controller.toPngBytes(); // must be called in async method
                  base64String = base64.encode(imageData!);
                  log(base64String);
                  _controller.clear();
                  Navigator.pop(context);
                }else{
                  CustomSnackBar.showInfoSnackBar(context, Texts.enterSignature);
                }
              }catch(e){
                print('${Texts.errorSavingSignature}: $e');
                CustomSnackBar.showInfoSnackBar(context, Texts.errorSavingSignature);
              }
            }
        )
      ],
    );
  }
  Widget imageFromBase64String(String base64String) {
    try {
      List<int> bytes = base64.decode(base64String);
      Uint8List uint8List = Uint8List.fromList(bytes);
      Image image = Image.memory(uint8List);
      return Container(
        child: image,
      );
    } catch (e) {
      print("Error decoding Base64: $e");
      return const SizedBox(height: 10,);
    }
  }
  Widget dropDownOpcionesPago(){
    if(entrega == 1 && !(tipo == "FACTURA CREDITO" || tipo == "FACTURA CONTADO" || tipo == "FACTURA CONTADO" || tipo == "NOTA CREDITO" || tipo == "N0TA CREDITO")){
      return Column(children: [
          const Row(children: [
            Text("Forma de pago", style: TextStyle(color: ColorPalette.primaryColor, fontWeight: FontWeight.bold),),
          ],),
          MyDropdown(dropdownItems: dropDownItemsPago, suffixIcon: const Icon(IconLibrary.iconPointSale, color: ColorPalette.primaryColor,), textStyle: TextStyle(color: ColorPalette.primaryColor),
          selectedItem: selectedItemPago, enabled: editEnable,onPressed: ((value){selectedItemPago = value!;
          setState(() {});
          }))
      ],);
    }else if(entrega == 0){
      return Column(children: [
        const Row(children: [
          Text("Motivo de devolución", style: TextStyle(color: ColorPalette.primaryColor, fontWeight: FontWeight.bold),),
        ],),
        MyDropdown(dropdownItems: dropDownItemsDevolucion, suffixIcon: const Icon(IconLibrary.iconError, color: ColorPalette.primaryColor,), textStyle: TextStyle(color: ColorPalette.primaryColor),
            selectedItem: selectedItemDevolucion, enabled: editEnable,onPressed: ((value){selectedItemDevolucion = value!;
            setState(() {});
            }))
      ],);
    }else{
      return const SizedBox(height: 5,);
    }
  }
  void verificarStatusEntrega(){
    if(widget.listStatusEntrega.isNotEmpty){
      GuiaStatusEntrega guiaStatusEntrega = widget.listStatusEntrega.first;
      if(guiaStatusEntrega.statusDeEntrega == 3){
        editEnable = false;
        recibeController.text = guiaStatusEntrega.nombreRecibe;
        comentariosController.text = guiaStatusEntrega.comentarios.toString();

        if(guiaStatusEntrega == "EFECTIVO" || guiaStatusEntrega == "TRANSFERENCIA"){
          selectedItemPago = guiaStatusEntrega.formaPago!;
        }
        _character = "Entregado";
        entrega = 1;
      }else if(guiaStatusEntrega.statusDeEntrega == 1){
        editEnable = false;
        recibeController.text = guiaStatusEntrega.nombreRecibe;
        comentariosController.text = guiaStatusEntrega.comentarios.toString();
        _character = "Devolución";
        entrega = 0;
        selectedItemDevolucion = guiaStatusEntrega.descripcionEntrega!;
      }
    }
  }
  Future<void> getInfo() async {
    GuiaObtenerCliente infoBasica = widget.listGuiaObtenerCliente.first;
    base64String = "";
    if(widget.listStatusEntrega.isNotEmpty){
      GuiaStatusEntrega guiaStatusEntrega = widget.listStatusEntrega.first;
      if(guiaStatusEntrega.firmaDigitalServidor != null){
        if(guiaStatusEntrega.firmaDigitalServidor != "" && guiaStatusEntrega.firmaDigitalServidor != "SIN FIRMA"){
          base64String = await guiaStatusEntrega.firmaDigitalServidor.toString();
        }
      }
    }
    guiaObtenerCliente = infoBasica;
    base64String = await base64String.replaceAll(" ", "");
    base64String = await base64String.replaceAll("\n", "");
    if(guiaObtenerCliente != null){
      print(guiaObtenerCliente!.enviarNombre!);
      importeController.text = guiaObtenerCliente!.subTotal.toString();
      tipo = guiaObtenerCliente!.enviarNombre!;
    }
    selectedItemPago = dropDownItemsPago.first;
    selectedItemDevolucion = dropDownItemsDevolucion.first;
    verificarStatusEntrega();
    setState(() {});
  }
  Future<bool> insertarEntrega(InsercionEntrega insercionEntrega) async {
    try{
      bool insercion = await insercionEntregaProvider.postInsertarEngrega(insercionEntrega);
      return insercion;
    }catch(e){
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
      return false;
    }
  }
  Widget alertDialogConfirmar(String title,Function() onPressed) {
    return CustomAlertDialog(title: title,
      content: const Text(Texts.wantSaveRegistry),
      actions: <Widget>[
        OutlinedButtonIVRA(text: Texts.cancel,
          onPressed: () {
            Navigator.of(context).pop(); // Cierra el diálogo
          },
        ),
        ElevatedButtonIVRA(text: Texts.accept,
          onPressed:onPressed, // Botón de Aceptar
        ),
      ],
    );
  }
}