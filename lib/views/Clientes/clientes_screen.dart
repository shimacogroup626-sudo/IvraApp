
import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:getwidget/components/progress_bar/gf_progress_bar.dart';
import 'package:ivra_app/controllers/ClientesController/ClienteController.dart';
import 'package:ivra_app/controllers/usuarioProvider.dart';
import 'package:ivra_app/models/ClientesModels/Cliente.dart';
import 'package:ivra_app/models/usuario.dart';
import 'package:money_formatter/money_formatter.dart';
import 'package:shimmer/shimmer.dart';
import '../../utils/color_palette.dart';
import '../../utils/icon_library.dart';
import '../../utils/texts.dart';
import '../../widgets/ElevatedButton.dart';
import '../../widgets/appBar_decoration.dart';
import '../../widgets/customAlertDialog.dart';
import '../../widgets/customNoData.dart';
import '../../widgets/customSnackBar.dart';
import '../../widgets/handleException.dart';
import '../../widgets/my_textfieldicon.dart';

class ClienteScreen extends StatefulWidget {
  const ClienteScreen({Key? key}) : super(key: key);

  @override
  _ClienteScreen createState() => _ClienteScreen();
}

class _ClienteScreen extends State<ClienteScreen> {
  final TextEditingController _searchController = TextEditingController();

  List<Cliente> listCliente = [];
  bool _isLoading = true;
  List<Cliente> filteredCliente = [];
  double percentajeCredit = 0.00;
  MoneyFormatter fmfSaldo = MoneyFormatter(amount: 0.00);
  MoneyFormatter fmfLimite = MoneyFormatter(amount: 0.00);
  bool listVacia = false;
  @override
  void initState() {
    super.initState();
    _getClientes();
    const timeLimit = Duration(seconds: 10);
    Timer(timeLimit, () {
      if(listCliente.isEmpty){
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
  void _searchProductos() {
    final searchTerm = _searchController.text.toUpperCase();

    final filteredProductos = listCliente
        .where((clientes) =>
    (clientes.nombre.toUpperCase().contains(searchTerm)))
        .toList();
    setState(() {
      filteredCliente = filteredProductos;
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    print(size);
    if(size.width < 370 && size.height < 600){
      return  body(listClientesPortrait());
    }else{
      return OrientationBuilder(
        builder: (context, orientation) {
          if (orientation == Orientation.portrait) {
            return body(listClientesPortrait());
          } else {
            return body(listClienteLandscape());
          }
        },
      );
    }
  }
  Widget body(Widget listOrientation){
    return Scaffold(
        appBar: myAppBar(Texts.clients, null, context),
        body: RefreshIndicator(onRefresh: (() async {
          await _getClientes();
        }), color: ColorPalette.primaryColor, child:
        SingleChildScrollView(
          child: Column(
            children: [Padding(padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Expanded(
                        child: Padding(padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
                          child: MyTextfieldIcon(labelText: Texts.searchL,
                            labelStyle: const TextStyle(color: ColorPalette.primaryColor), textController: _searchController,colorLineBase: ColorPalette.thirdColor,
                            colorLine: ColorPalette.primaryColor, enabled: true, toUpperCase: true, textStyle:  const TextStyle(color: ColorPalette.primaryColor),
                            suffixIcon: const Icon(IconLibrary.iconFilter , color: ColorPalette.primaryColor,),onChanged: ((String cadena){
                              _searchProductos();
                            }),
                          ),
                        )
                    )
                  ],

                ),
              ),
              FutureBuilder<List<Cliente>>(
                future: getDatos(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: _buildLoadingIndicator(10));
                  } else {
                    final listProducto = snapshot.data ?? [];
                    if(listVacia){
                      return Center(child: NoDataWidget(text: Texts.notClientsAssigned,));
                    }else{
                      if (listProducto.isNotEmpty) {
                        return Column(crossAxisAlignment: CrossAxisAlignment.start,
                          children: [listOrientation],
                        );
                      } else {
                        if(_isLoading){
                          return Center(child: _buildLoadingIndicator(10));
                        }else{
                          return Center(child: NoDataWidget());
                        }
                      }
                    }
                  }
                },
              ),
            ],
          ),
        ),
        )
    );
  }
  Widget listClientes() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start,
      children: [listClienteLandscape()],
    );
  }
  Widget listClienteLandscape(){
    return SizedBox(height: MediaQuery.of(context).size.height-100,child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: ListView.builder(itemCount: filteredCliente.length,
        itemBuilder: (BuildContext context, int index){
          return Row(children: [
            if(index%2 == 0)...[
              cardClientes(filteredCliente[index], MediaQuery.of(context).size.width/2-10),
              if((index+1) < filteredCliente.length)...[
                cardClientes(filteredCliente[index+1], MediaQuery.of(context).size.width/2-10)
              ]
            ]
          ],);
          return cardClientes(filteredCliente[index], MediaQuery.of(context).size.width);
        },
      ),
    ));
  }
  Widget listClientesPortrait(){
    return SizedBox(height: MediaQuery.of(context).size.height-100,child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: ListView.builder(itemCount: filteredCliente.length,
        itemBuilder: (BuildContext context, int index){
          return cardClientes(filteredCliente[index], MediaQuery.of(context).size.width);
        },
      ),
    ));
  }
  Widget cardClientes(Cliente cliente, double width){
    return SizedBox(width: width,child:
    GestureDetector(child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15),),
        color: Colors.white, borderOnForeground: true, elevation: 5,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
              Text("${Texts.name.toUpperCase()} : ",
                style: const TextStyle(color: ColorPalette.primaryColor, fontSize: 15, fontWeight: FontWeight.bold),),
            ]),
            SizedBox(width: MediaQuery.of(context).size.width-50,child: Row(children: [
              Flexible(child:
              Text(cliente.nombre,),)
            ],),),
          ],),
        )
    ), onTap: () async {
      try{
        if(cliente.limiteCredito != 0){
          percentajeCredit = cliente.saldo/cliente.limiteCredito;
        }else{
          percentajeCredit = 0;
        }
        fmfSaldo = MoneyFormatter(amount: cliente.saldo);
        fmfLimite = MoneyFormatter(amount: cliente.limiteCredito);

        showDialog(context: context, barrierDismissible: false,
            builder:(BuildContext context){
              return StatefulBuilder(
                  builder: (BuildContext context, StateSetter setState1)
                  {
                    return alertDialogCliente(setState1, cliente);
                  }
              );
            });
      }catch(e){
        CustomSnackBar.showErrorSnackBar(context, Texts.errorGettingData);
        final connectionExceptionHandler = ConnectionExceptionHandler();
        connectionExceptionHandler.handleConnectionException(context, e);
      }
    },),
    );
  }
  Widget _buildLoadingIndicator(int n) {
    List<Widget> buttonList = List.generate(n, (index) {
      return Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15),),
          color: Colors.white, borderOnForeground: true, elevation: 10,
          child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Shimmer.fromColors(
                      baseColor: Colors.grey.shade300,
                      highlightColor: Colors.grey.shade100,
                      enabled: true,
                      child:
                        Row(mainAxisSize: MainAxisSize.max, mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                        Column(crossAxisAlignment: CrossAxisAlignment.start,children: [
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                            Container(
                              height: 18, margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
                              width: 150, decoration:
                            BoxDecoration(
                              color: Colors.grey,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            ),
                          ],),
                          Row(children: [
                            Container(
                              height: 16, margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
                              width: MediaQuery.of(context).size.width-50, decoration:
                            BoxDecoration(
                              color: Colors.grey,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            ),
                          ],),
                        ],
                        ),
                      ],)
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

  Future<List<Cliente>> getDatos() async {
    try {
      return listCliente;
    } catch (e) {
      print('Error al obtener permisos: $e');
      return [];
    }
  }
  Future<void> _getClientes() async {
    try{
      Usuario? usuario = await UsuarioProvider().getUsuario();
      if(usuario != null){
        final clienteProvider = ClienteProvider();
        List<Cliente> listClientes = await clienteProvider.getClientes(usuario.idUsuario!);
        if(listClientes.isNotEmpty){
          listVacia = false;
        }else{
          listVacia = true;
        }
        listCliente = listClientes;
        filteredCliente = listCliente;
        setState(() {});
      }
    }catch(e){
      CustomSnackBar.showErrorSnackBar(context, Texts.errorGettingData);
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
      print('Error al obtener usuarios: $e');
    }
  }

  Widget alertDialogCliente(StateSetter setState1, Cliente cliente){
    return CustomAlertDialog(
      title: Texts.creditClient,
      content: Padding(
        padding: const EdgeInsets.all(1),
        child: Form(
          child: Column(
            children: [
              const Row(children: [Text("${Texts.name}:", style: TextStyle(color: ColorPalette.primaryColor, fontWeight: FontWeight.bold),),],),
              Row(children: [
                SizedBox(width: MediaQuery.of(context).size.width-150,child: Row(children: [
                  Flexible(child: Text(cliente.nombre),)
                ],),),
              ],),
              //SizedBox(width: MediaQuery.of(context).size.width-100, child: Flexible(child:Text(cliente.nombre),)),
              const SizedBox(height: 10,),
              const Row(children: [Text("${Texts.totalCustomerBalance}:",
                style: TextStyle(color: ColorPalette.primaryColor, fontWeight: FontWeight.bold),),],),
              Row(children: [Text(fmfSaldo.output.symbolOnLeft),],),
              const Row(children: [Text("${Texts.creditLimit}:",
                style: TextStyle(color: ColorPalette.primaryColor, fontWeight: FontWeight.bold),),],),
              Row(children: [Text(fmfLimite.output.symbolOnLeft),],),
              GFProgressBar(
                animationDuration: 1000,
                animation: true,
                percentage: (percentajeCredit)>1? 1 : percentajeCredit,
                lineHeight: 20,
                alignment: MainAxisAlignment.spaceBetween,
                //leading  : Icon( Icons.sentiment_dissatisfied, color: Colors.red),
                //trailing: Icon( Icons.sentiment_satisfied, color: Colors.green),
                backgroundColor: ColorPalette.backgroundSecondaryColor,
                progressBarColor: percentajeCredit == 0?
                ColorPalette.yellowColor : percentajeCredit >= 1?
                ColorPalette.redColor : percentajeCredit  < 1?
                ColorPalette.greenMenuColor : ColorPalette.primaryColor,
              ),
        ]
          ),
        ),
      ),
      actions: [
        ElevatedButtonIVRA(text: Texts.close,
            onPressed: () {Navigator.pop(context);})
      ],
    );
  }
}