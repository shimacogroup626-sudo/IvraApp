/*
@autor: Fabrizio Moreno Mejía
@contacto: fabriziomm2001@gmail.com
@fecha creación: 15-12-2023
 */
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:ivra_app/controllers/RastreoPedidosController/guiaEntregaInfoController.dart';
import 'package:ivra_app/controllers/RastreoPedidosController/guiaObtenerClienteController.dart';
import 'package:ivra_app/controllers/RastreoPedidosController/guiaStatusEntregaController.dart';
import 'package:flutter/material.dart';
import 'package:ivra_app/models/RastreoPedidosModels/guiaObtenerCliente.dart';
import 'package:ivra_app/models/RastreoPedidosModels/guiasEntregaInfo.dart';
import 'package:ivra_app/utils/color_palette.dart';
import 'package:ivra_app/utils/icon_library.dart';
import 'package:ivra_app/views/RastreoPedidos/paginas_pedido.dart';
import 'package:shimmer/shimmer.dart';
import '../../controllers/RastreoPedidosController/guiaEntregaDetails.dart';
import '../../controllers/RastreoPedidosController/guiaInfoBasicaController.dart';
import '../../controllers/RastreoPedidosController/referenciaEntregaController.dart';
import '../../models/RastreoPedidosModels/guiaEntregaDetails.dart';
import '../../models/RastreoPedidosModels/guiaInfoBasica.dart';
import '../../models/RastreoPedidosModels/guiaStatusEntrega.dart';
import '../../models/RastreoPedidosModels/referenciaEntrega.dart';
import '../../utils/texts.dart';
import '../../widgets/ElevatedButton.dart';
import '../../widgets/appBar_decoration.dart';
import '../../widgets/customNoData.dart';
import '../../widgets/customSnackBar.dart';
import '../../widgets/handleException.dart';
import '../../widgets/loadingDialog.dart';
import '../../widgets/outlinedButton.dart';

class MenuRutasDetailsScreen extends StatefulWidget{
  String guiaEntregasID;
  MenuRutasDetailsScreen({Key? key, required this.guiaEntregasID
  }) : super(key:key);
  @override
  _MenuRutasDetailsScreen createState() => _MenuRutasDetailsScreen();
}

class _MenuRutasDetailsScreen extends State<MenuRutasDetailsScreen> {
  bool _isLoading = true;
  List<GuiaEntregaInfo> listGuias = [];
  final guiasEntregaInfoProvider = GuiasEntregaInfoProvider();
  @override
  void initState() {
    super.initState();
    getGuiasEntrega(guiasEntregaInfoProvider);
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
//    final reunionProvider = ReunionInfoProvider();
    return Scaffold(
        backgroundColor: ColorPalette.backgroundSecondaryColor,
        appBar: myAppBar("Detalles de ruta", null, context),
        body: RefreshIndicator(onRefresh: (() async {
          await getGuiasEntrega(guiasEntregaInfoProvider);
        }), color: ColorPalette.primaryColor, child:
        SingleChildScrollView(child: Column(
          children: [
            Container(color: ColorPalette.backgroundSecondaryColor,
              child: Column(
                children: [
                  const SizedBox(height: 10,),
                  FutureBuilder<List<GuiaEntregaInfo>>(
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
                        } else {
                          return list(context, reunionLista);
                        }
                      }
                    },
                  ),
                ],
              ),
            )
          ],
        ),)
        )
    );
  }

  Widget list(BuildContext context, List<GuiaEntregaInfo> reunionList) {
    return Padding(padding: const EdgeInsets.symmetric(horizontal: 5),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for(int i = 0; i < reunionList.length; i++)...[
             GestureDetector(onTap: (() async {
               try{
                 LoadingDialog.showLoadingDialog(context, Texts.loadingData);
                 final guiaEntregasProvider = GuiaInfoBasicaProvider();
                 final referenciaEntregaProvider = ReferenciaEntregaProvider();
                 final guiaEntregaDetailsProvider = GuiaEntregaDetailsProvider();
                 final guiaObtenerClienteProvider = GuiaObtenerClienteProvider();
                 final guiaStatusEntregaProvider = GuiaStatusEntregaProvider();

                 String guiaEntregaDetailsId = reunionList[i].guiaDeEntrega_DetailsID;

                 List<GuiaInfoBasica> infoBasica = await guiaEntregasProvider.getGuiasInfoBasica(guiaEntregaDetailsId);
                 List<ReferenciaEntrega> listReferencia = await referenciaEntregaProvider.getReferenciaEntrega(guiaEntregaDetailsId);
                 String referencia = listReferencia.first.referencia.replaceAll("K", "");
                 List<GuiaEntregaDetails> listGuiaEntregas = await guiaEntregaDetailsProvider.getGuiasEntregaInfo(referencia);
                 List<GuiaObtenerCliente> guiaObtenerCliente = await guiaObtenerClienteProvider.getGuiaObtenerCliente(guiaEntregaDetailsId);
                 List<GuiaStatusEntrega> guiaStatusEntrega = await guiaStatusEntregaProvider.getGuiaStatusEntrega(guiaEntregaDetailsId);

                 LoadingDialog.hideLoadingDialog(context);
                 if(infoBasica.isNotEmpty && listGuiaEntregas.isNotEmpty && guiaObtenerCliente.isNotEmpty){
                   await Navigator.push(context, MaterialPageRoute(
                       builder: (context) => PaginasPedidoScreen(guiaEntregasID: reunionList[i].guiaDeEntrega_DetailsID,
                         infoBasica: infoBasica, listGuiaEntregas: listGuiaEntregas, listGuiaObtenerCliente: guiaObtenerCliente, listGuiaStatusEntrega: guiaStatusEntrega,)),
                   );
                   await getGuiasEntrega(guiasEntregaInfoProvider);
                 }else{
                   CustomSnackBar.showErrorSnackBar(context, Texts.errorGettingData);
                 }
               }catch(e){
                 print(e);
                 LoadingDialog.hideLoadingDialog(context);
                 final connectionExceptionHandler = ConnectionExceptionHandler();
                 connectionExceptionHandler.handleConnectionException(context, e);
                 CustomSnackBar.showErrorSnackBar(context, Texts.errorGettingData);
               }
             }),child:  Card(color: Colors.white, borderOnForeground: true, elevation: 10,
                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                 child: Padding(padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                   child: Column(mainAxisSize: MainAxisSize.min,
                     children: <Widget>[
                       Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                         children: [
                           Row(children: [
                             const Text("${Texts.number} : ",
                               style: TextStyle(color: ColorPalette.primaryColor,
                                   fontSize: 15, fontWeight: FontWeight.bold),),
                             Text(reunionList[i].numero.toString(),)
                           ],),
                         ],),
                       Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                         Row(children: [
                           const Text("${Texts.client} : ", style: TextStyle(
                               color: ColorPalette.primaryColor, fontWeight: FontWeight.bold),),
                           SizedBox(width: MediaQuery.of(context).size.width-150,child: Text(reunionList[i].nombre != ""? reunionList[i].nombre.toString() : Texts.noAssigned),)
                         ],),
                         SizedBox(child: Icon(reunionList[i].statusEntrega == "Entregado"? IconLibrary.iconCheck : reunionList[i].statusEntrega == "Devolucion"? IconLibrary.iconError : null,
                           color: reunionList[i].statusEntrega == "Entregado"? ColorPalette.greenColor : ColorPalette.redColor,),)
                       ],)
                     ],
                   ),
                 )
             ),)
            ],
            SizedBox(height: MediaQuery.of(context).size.height, width: MediaQuery.of(context).size.width,)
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
          child: Padding(padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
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
                            height: 16, margin: const EdgeInsets.fromLTRB(
                              8, 3, 8, 0),
                            width: 200,
                            decoration: BoxDecoration(
                              color: Colors.grey,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ],),
                      Row(children: [
                        Container(
                          height: 16, margin: const EdgeInsets.fromLTRB(
                            8, 3, 8, 0),
                          width: MediaQuery.of(context).size.width-80, decoration:
                        BoxDecoration(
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
      child: Column(crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.max, children: buttonList,
      ),
    );
  }
  void irAtras() async {
    Navigator.of(context).pop();
  }
  Future<bool> mostrarDialogoDeConfirmacion(BuildContext context) async {
    return await showDialog(barrierDismissible: false, context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(Texts.alertExit),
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
  Future<List<GuiaEntregaInfo>> getDatos() async {
    try {
      return listGuias;
    } catch (e) {
      print(Texts.errorGettingData + " : "+ e.toString());
      return [];
    }
  }
  Future<void> getGuiasEntrega(GuiasEntregaInfoProvider guiasEntregaInfoProvider) async {
    try {
      List<GuiaEntregaInfo> listGuiaEntrega = await guiasEntregaInfoProvider.getGuiasEntregaInfo(widget.guiaEntregasID);
      listGuias = listGuiaEntrega;
      setState(() {});
    } catch (e) {
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
      print(Texts.errorGettingData + " : "+ e.toString());
    }
  }
}