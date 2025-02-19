
import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:ivra_app/controllers/ProductosController/almacenProductoController.dart';
import 'package:ivra_app/controllers/ProductosController/productoController.dart';
import 'package:ivra_app/models/ProductosModels/almacenProducto.dart';
import 'package:ivra_app/models/ProductosModels/producto.dart';
import 'package:ivra_app/widgets/MyShowDialogAnimation.dart';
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

class ProductoScreen extends StatefulWidget {
  const ProductoScreen({Key? key}) : super(key: key);

  @override
  _ProductoScreen createState() => _ProductoScreen();
}

class _ProductoScreen extends State<ProductoScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Producto> listProducto = [];
  bool _isLoading = true;

  List<Producto> filteredProducto = [];
  List<GlobalKey> cardKey = [];
  @override
  void initState() {
    super.initState();
    _getProductos();
    const timeLimit = Duration(seconds: 10);
    Timer(timeLimit, () {
      if(listProducto.isEmpty){
        setState(() {
          _isLoading = false;
        });
      }else{
        _isLoading = false;
      }
    });
  }
  void _searchProductos() {
    final searchTerm = _searchController.text.toUpperCase();
    final filteredProductos = listProducto.where((producto) =>
    (producto.nombre.toUpperCase().contains(searchTerm))).toList();
    setState(() {filteredProducto = filteredProductos;});
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    print(size);
    if(size.width < 370 && size.height < 600){
      return body(listUsuariosPortrait(), _buildLoadingIndicatorPortrait(20));
    }else{
      return OrientationBuilder(
        builder: (context, orientation) {
          if (orientation == Orientation.portrait) {
            return body(listUsuariosPortrait(), _buildLoadingIndicatorPortrait(20));
          } else {
            return body(listUsuariosLandscape(), _buildLoadingIndicatorLandscape(10));
          }
        },
      );
    }
  }
  Widget body(Widget list, Widget buildingLoadingList){
    return Scaffold(
        appBar: myAppBar(Texts.products, null, context),
        body: RefreshIndicator(onRefresh: (() async {
          await _getProductos();
        }), color: ColorPalette.primaryColor, child:
        SingleChildScrollView(
          child: Column(
            children: [
              Padding(padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Expanded(
                        child: Padding(padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
                          child: MyTextfieldIcon(labelText: Texts.searchL,
                            labelStyle: const TextStyle(color: ColorPalette.primaryColor), textController: _searchController,
                            colorLineBase: ColorPalette.thirdColor, colorLine: ColorPalette.primaryColor, toUpperCase: true,
                            textStyle:  const TextStyle(color: ColorPalette.primaryColor),
                            suffixIcon: const Icon(IconLibrary.iconFilter , color: ColorPalette.primaryColor,),
                            onChanged: ((String cadena){
                              _searchProductos();
                            }),
                          ),
                        )
                    )
                  ],
                ),
              ),
              FutureBuilder<List<Producto>>(
                future: _getDatos(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: buildingLoadingList);
                  } else {
                    final listProducto = snapshot.data ?? [];
                    if (listProducto.isNotEmpty) {
                      return listUsuarios(list);
                    } else {
                      if(_isLoading){
                        return Center(child: buildingLoadingList);
                      }else{
                        return Center(child: NoDataWidget());
                      }
                    }
                  }
                },
              )
            ],
          ),
        ),
        )
    );
  }
  Widget listUsuarios(Widget listOrientation) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        listOrientation
      ],
    );
  }
  Widget listUsuariosLandscape(){
    return SizedBox(height: MediaQuery.of(context).size.height-100,child:
    Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: ListView.builder(itemCount: filteredProducto.length, itemBuilder: (BuildContext context, int index){
        return Row(children: [
          if(index%2 == 0)...[
            cardProductos(filteredProducto[index], index,MediaQuery.of(context).size.width/2-10, context),
            if((index+1) < filteredProducto.length)...[
              cardProductos(filteredProducto[index+1], (index+1), MediaQuery.of(context).size.width/2-10, context)
            ]
          ]
        ],);
      },
      ),)
    );
  }
  Widget listUsuariosPortrait(){
    return SizedBox(height: MediaQuery.of(context).size.height-100,child:
    Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: ListView.builder(itemCount: filteredProducto.length, itemBuilder: (BuildContext context, int index){
        return Row(children: [
          cardProductos(filteredProducto[index], index,MediaQuery.of(context).size.width-20, context),
        ],);
      },
      ),)
    );
  }
  Offset getPositionOfSelectedCard(int index) {
    RenderBox cardBox = cardKey[index].currentContext!.findRenderObject() as RenderBox;

    return cardBox.localToGlobal(Offset.zero);
  }
  Size getSizeOfSelectedCard(BuildContext context) {
    return MediaQuery.of(context).size;
  }
  Widget cardProductos(Producto producto, int index, double width, BuildContext _context){
    return SizedBox(width: width,
      child: GestureDetector(
        child: Card(key: cardKey[index], // Usa la clave correspondiente al índice
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15),),
          color: Colors.white, borderOnForeground: true, elevation: 5,
          child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "${Texts.name.toUpperCase()} : ",
                      style: const TextStyle(color: ColorPalette.primaryColor,
                        fontSize: 15, fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                SizedBox(width: width - 40,
                  child: Row(children: [
                      Flexible(child: Text(producto.nombre),),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        onTap: () async {
          try {
            if (producto.listAlmacenProducto == null) {
              AlmacenProductoProvider almacenProductoProvider = AlmacenProductoProvider();
              List<AlmacenProducto> listAlmacenProducto = await almacenProductoProvider.getAlmacenamientoProducto(producto.productoID);
              producto.listAlmacenProducto = listAlmacenProducto;
              listProducto[index].listAlmacenProducto = listAlmacenProducto;
            }
            if (producto.listAlmacenProducto != null) {
              final cardPosition = getPositionOfSelectedCard(index);
              final cardSize = getSizeOfSelectedCard(_context);
              myShowDialogAnimation(StatefulBuilder(
                builder: (BuildContext context3, StateSetter setState1) {
                  return alertDialogProducto(setState1, producto);
                },
              ), context, cardPosition, cardSize);
            } else {
              CustomSnackBar.showErrorSnackBar(context, Texts.errorGettingData);
            }
          } catch (e) {
            CustomSnackBar.showErrorSnackBar(context, Texts.errorGettingData);
            final connectionExceptionHandler = ConnectionExceptionHandler();
            connectionExceptionHandler.handleConnectionException(context, e);
          }
        },
      ),
    );
  }

  Widget cardEsqueleto(double width){
    return SizedBox(width: width,child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15),),
        color: Colors.white, borderOnForeground: true, elevation: 10,
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min,
              children: [
                Shimmer.fromColors(
                    baseColor: Colors.grey.shade300,
                    highlightColor: Colors.grey.shade100,
                    enabled: true,
                    child: Row(mainAxisSize: MainAxisSize.max, mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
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
                            width: width-50, decoration:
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
    ),);
  }
  Widget _buildLoadingIndicatorPortrait(int n) {
    List<Widget> buttonList = List.generate(n, (index) {
      return cardEsqueleto(MediaQuery.of(context).size.width);
    });
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.max,
        children: buttonList,
      ),
    );
  }
  Widget _buildLoadingIndicatorLandscape(int n) {
    List<Widget> buttonList = List.generate(n, (index) {
      return Row(children: [
          cardEsqueleto(MediaQuery.of(context).size.width/2),
          cardEsqueleto(MediaQuery.of(context).size.width/2)
      ],);
    });
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.max,
        children: buttonList,
      ),
    );
  }

  Future<List<Producto>> _getDatos() async {
    try {
      return listProducto;
    } catch (e) {
      print('Error al obtener permisos: $e');
      return [];
    }
  }
  Future<void> _getProductos() async {
    try{
      final productoProvider = ProductoProvider();
      listProducto = await productoProvider.getProducto();
      listProducto.sort((a, b) => a.nombre.length.compareTo(b.nombre.length));
      for(int i = 0; i < listProducto.length; i++){
        if(listProducto[i].nombre == "" || listProducto[i].nombre.isEmpty || listProducto[i].nombre == " "){
          listProducto.removeAt(i);
        }
      }
      filteredProducto = listProducto;
      List<GlobalKey> cardKeys = List.generate(
          filteredProducto.length,
              (index) => GlobalKey()
      );

      cardKey = cardKeys;
      setState(() {});
    }catch(e){
      CustomSnackBar.showErrorSnackBar(context, Texts.errorGettingData);
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
      print('Error al obtener productos: $e');
    }
  }
  Widget alertDialogProducto(StateSetter setState1, Producto producto){
    return CustomAlertDialog(title: 'Cantidad de producto',
      content: Padding(padding: const EdgeInsets.all(1),
        child: Form(
          child: Column(
            children: [
              const Row(children: [Text("Nombre:", style: TextStyle(color: ColorPalette.primaryColor, fontWeight: FontWeight.bold),),],),
              Text(producto.nombre),
              const SizedBox(height: 10,),
              Container(height: 200, width: 350,
                  decoration: BoxDecoration(color: producto.listAlmacenProducto!.isNotEmpty? ColorPalette.backgroundSecondaryColor : ColorPalette.disabled,
                  borderRadius: BorderRadius.circular(10)),
                child: SingleChildScrollView(
                    child: Padding(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                      child: Column(mainAxisAlignment: MainAxisAlignment.start,children: [
                      if(producto.listAlmacenProducto!= null)...[
                        if(producto.listAlmacenProducto!.isNotEmpty)...[
                          for(int i = 0; i < producto.listAlmacenProducto!.length; i++)...[
                            Card(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5),),
                                color: Colors.white, borderOnForeground: true, elevation: 5,
                                child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),child: Column(children: [
                                  const Row(children: [
                                    Text("${Texts.storeL}: ", style: TextStyle(color: ColorPalette.primaryColor, fontWeight: FontWeight.bold),),
                                  ],),
                                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                                    Text(producto.listAlmacenProducto![i].almacen.toString()),
                                  ],),
                                  const Row(children: [
                                    Text("${Texts.existence}: ", style: TextStyle(color: ColorPalette.primaryColor, fontWeight: FontWeight.bold),),
                                  ],),
                                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                                    Text(producto.listAlmacenProducto![i].existencia.toString()),
                                  ],)
                                ],),))
                          ]
                        ] else ...[
                          Card(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5),),
                              color: Colors.white, borderOnForeground: true, elevation: 5,
                              child: const Padding(padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),child: Column(children: [
                                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                                  Text(Texts.wExistences, style: TextStyle(color: ColorPalette.primaryColor, fontWeight: FontWeight.bold),),
                                ],),
                              ],),))
                        ]
                      ]
                    ],
                    ),),)
              )],
          ),
        ),
      ),

      actions: [
        ElevatedButtonIVRA(text: Texts.close,
            onPressed: () {
              Navigator.pop(context);
            })
      ],
    );
  }
}