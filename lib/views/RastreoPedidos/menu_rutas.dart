/*
@autor: Fabrizio Moreno Mejía
@contacto: fabriziomm2001@gmail.com
@fecha creación: 18-10-2023
 */
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:getwidget/components/progress_bar/gf_progress_bar.dart';
import 'package:ivra_app/controllers/RastreoPedidosController/rastreoPedidosController.dart';
import 'package:flutter/material.dart';
import 'package:ivra_app/controllers/usuarioProvider.dart';
import 'package:ivra_app/models/usuario.dart';
import 'package:ivra_app/utils/color_palette.dart';
import 'package:ivra_app/utils/texts.dart';
import 'package:ivra_app/views/RastreoPedidos/menu_rutas_details.dart';
import 'package:shimmer/shimmer.dart';
import '../../models/RastreoPedidosModels/guiasEntregas.dart';
import '../../widgets/ElevatedButton.dart';
import '../../widgets/appBar_decoration.dart';
import '../../widgets/customNoData.dart';
import '../../widgets/handleException.dart';
import '../../widgets/outlinedButton.dart';

class MenuRutasScreen extends StatefulWidget{
  const MenuRutasScreen({Key? key,
  }) : super(key:key);
  @override
  _MenuRutasScreen createState() => _MenuRutasScreen();
}

class _MenuRutasScreen extends State<MenuRutasScreen> {
  int registros = 0;
  bool _isLoading = true;
  String usuario = "";
  List<GuiaEntrega> listGuias = [];
  bool listVacia = false;
  final guiaEntregasProvider = GuiasEntregaProvider();
  double height = 0, width = 0;
  @override
  void initState() {
    super.initState();
    getGuiasEntrega(guiaEntregasProvider);
    const timeLimit = Duration(seconds: 10);
    Timer(timeLimit, () {
      if(listGuias.isEmpty){
        if(!listVacia){
          setState(() {
            _isLoading = false;
          });
        }
      }else{
        _isLoading = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    width = MediaQuery.of(context).size.width;
    height = MediaQuery.of(context).size.height;
    return Scaffold(
        backgroundColor: ColorPalette.backgroundSecondaryColor,
        appBar: myAppBar(Texts.routes, null, context),
        body: RefreshIndicator(onRefresh: (() async {
          await getGuiasEntrega(guiaEntregasProvider);
        }), color: ColorPalette.primaryColor, child:
        SingleChildScrollView(child: Column(
          children: [
            Container(color: ColorPalette.backgroundSecondaryColor,
              child: Column(
                children: [
                  FutureBuilder<List<GuiaEntrega>>(
                    future: getDatos(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Center(child: _buildLoadingIndicator(10));
                      } else {
                        final reunionLista = snapshot.data ?? [];
                        if(listVacia){
                          return Center(child: NoDataWidget(text: Texts.noRoutesAssigned,));
                        }else{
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

  Widget list(BuildContext context, List<GuiaEntrega> reunionList) {
    return Padding(padding: const EdgeInsets.symmetric(horizontal: 5),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for(int i = 0; i < reunionList.length; i++)...[
            GestureDetector(onTap: (() async {
              await Navigator.push(context, MaterialPageRoute(
                  builder: (context) => MenuRutasDetailsScreen(guiaEntregasID: reunionList[i].guiaDeEntregaID)),
              );
              await getGuiasEntrega(guiaEntregasProvider);
            }), child: Card(color: Colors.white, borderOnForeground: true, elevation: 10,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                child: Padding(padding: const EdgeInsets.symmetric(
                    horizontal: 15, vertical: 15),
                  child: Column(mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(children: [
                            const Text("Folio : ",
                              style: TextStyle(color: ColorPalette.primaryColor,
                                  fontSize: 15, fontWeight: FontWeight.bold),),
                            Text(reunionList[i].folio.toString(),)
                          ],),
                          Row(children: [
                            const Text("Entregado: ",
                              style: TextStyle(color: ColorPalette.primaryColor,
                                  fontSize: 15, fontWeight: FontWeight.bold),),
                            Text(reunionList[i].entregado.toString(),style: const TextStyle(
                              color: ColorPalette.greenColor,),)
                          ],),
                          Row(children: [
                            const Text("Devuelto: ",
                              style: TextStyle(color: ColorPalette.primaryColor,
                                  fontSize: 15, fontWeight: FontWeight.bold),),
                            Text(reunionList[i].devuelto.toString(),
                                style: const TextStyle(color: ColorPalette.redColor,))
                          ],),
                        ],),
                      Row(children: [
                        const Text("Vehículo: ", style: TextStyle(color: ColorPalette.primaryColor,
                            fontWeight: FontWeight.bold),),
                        Text(reunionList[i].entrega != null? reunionList[i].entrega.toString() : "NO ASIGNADO")
                      ],),
                      Row(children: [
                        const Text("Fecha de captura: ", style: TextStyle(
                            color: ColorPalette.primaryColor, fontWeight: FontWeight.bold)),
                        Text(reunionList[i].fCaptura),
                      ],),
                      Row(crossAxisAlignment: CrossAxisAlignment.start,children: [
                        const Column(mainAxisAlignment: MainAxisAlignment.start, children: [
                          Text("Observaciones: ", style: TextStyle(
                              color: ColorPalette.primaryColor, fontWeight: FontWeight.bold)),
                        ],),
                        Expanded(child: Text(reunionList[i].obs.toString()))
                      ],),
                      Row(crossAxisAlignment: CrossAxisAlignment.start,children: [
                        const Text("Chofer: ", style: TextStyle(
                            color: ColorPalette.primaryColor, fontWeight: FontWeight.bold)),
                        Expanded(child: Text(reunionList[i].nombreFigura.toString()))
                      ],),
                      const SizedBox(height: 10,),
                      GFProgressBar(animationDuration: 1500,
                        animation: true,lineHeight: 20,
                        percentage: ((reunionList[i].entregado + reunionList[i].devuelto)/reunionList[i].cantidad),
                        alignment: MainAxisAlignment.spaceBetween,
                        backgroundColor: ColorPalette.backgroundSecondaryColor,
                        progressBarColor: ((reunionList[i].entregado)/reunionList[i].cantidad) == 1? ColorPalette.greenMenuColor : ((reunionList[i].entregado + reunionList[i].devuelto)/reunionList[i].cantidad) == 1? ColorPalette.yellowColor : ((reunionList[i].entregado)/reunionList[i].cantidad) == 1? ColorPalette.redColor : ColorPalette.primaryColor,
                        child: Text('${(((reunionList[i].entregado + reunionList[i].devuelto)/reunionList[i].cantidad)*100).toString()}%', textAlign: TextAlign.end,
                          style: const TextStyle(fontSize: 16, color: Colors.white),
                        ),
                      ),
                      Row(mainAxisAlignment: MainAxisAlignment.end,children: [
                        const Text("No. pedidos: ", style: TextStyle(
                          color: ColorPalette.disabled,
                        )),
                        Text("${reunionList[i].entregado + reunionList[i].devuelto}/${reunionList[i].cantidad}", style: const TextStyle(
                          color: ColorPalette.disabled,
                        )),
                      ],),
                    ],
                  ),
                )
            ),)
        ],
        SizedBox(height: height, width: width,)
      ],
    ));
  }

  Widget _buildLoadingIndicator(int n) {
    List<Widget> buttonList = List.generate(n, (index) {
      return Card(
          color: Colors.white,
          borderOnForeground: true,
          elevation: 10,
          child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
              child: Column(
                mainAxisSize: MainAxisSize.min,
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
                            width: 100,
                            decoration: BoxDecoration(
                              color: Colors.grey,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          Container(
                            height: 16, margin: const EdgeInsets.fromLTRB(
                              8, 3, 8, 0),
                            width: 100,
                            decoration: BoxDecoration(
                              color: Colors.grey,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          Container(
                            height: 16, margin: const EdgeInsets.fromLTRB(
                              8, 3, 8, 0),
                            width: 100, decoration:
                          BoxDecoration(
                            color: Colors.grey,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          ),
                        ],),
                      Row(children: [
                        Container(
                          height: 16, margin: const EdgeInsets.fromLTRB(
                            8, 3, 8, 0),
                          width: 160, decoration:
                          BoxDecoration(
                            color: Colors.grey,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ],),
                      Row(children: [
                        Container(
                          height: 16, margin: const EdgeInsets.fromLTRB(
                            8, 3, 8, 0),
                          width: 180, decoration:
                        BoxDecoration(
                          color: Colors.grey,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        ),
                      ],),
                      Row(children: [
                        Container(
                          height: 16, margin: const EdgeInsets.fromLTRB(
                            8, 3, 8, 0),
                          width: 300, decoration:
                          BoxDecoration(
                            color: Colors.grey,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ],),
                      Row(children: [
                        Container(
                          height: 16, margin: const EdgeInsets.fromLTRB(
                            8, 3, 8, 0), width: 260,
                          decoration: BoxDecoration(
                            color: Colors.grey,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ],),
                      Row(children: [
                        Container(
                          height: 16, margin: const EdgeInsets.fromLTRB(
                            8, 3, 8, 0), width: 240,
                          decoration: BoxDecoration(
                            color: Colors.grey,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ],),
                      const SizedBox(height: 7,),
                      Row(mainAxisAlignment: MainAxisAlignment.center,children: [
                        Container(
                          height: 20, margin: const EdgeInsets.fromLTRB(
                            8, 3, 8, 0), width: MediaQuery.of(context).size.width-60,
                          decoration: BoxDecoration(
                            color: Colors.grey,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ],),
                      Row(mainAxisAlignment: MainAxisAlignment.end,children: [
                        Container(
                          height: 15, margin: const EdgeInsets.fromLTRB(
                            8, 3, 8, 0), width: 120,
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
      print('${Texts.errorGettingData} : $e');
      return [];
    }
  }
  Future<void> getGuiasEntrega(GuiasEntregaProvider guiaEntregasProvider) async {
      try {
        UsuarioProvider usuarioProvider = UsuarioProvider();
        Usuario? usuario = await usuarioProvider.getUsuario();
        if(usuario!= null){
          List<GuiaEntrega> listGuiaEntrega = await guiaEntregasProvider.getGuiasEntrega(usuario.idUsuario!);
          if(listGuiaEntrega.isNotEmpty){
            listGuias = listGuiaEntrega;
            print(listGuias.first.folio);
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
}


