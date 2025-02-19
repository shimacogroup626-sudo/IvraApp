import 'dart:async';

import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:ivra_app/controllers/AreaController/areaController.dart';
import 'package:ivra_app/models/AreaModels/area.dart';
import 'package:ivra_app/utils/color_palette.dart';
import 'package:ivra_app/views/Administracion/editarUsuario_screen.dart';
import 'package:ivra_app/widgets/MySwipeTileCard.dart';
import 'package:ivra_app/widgets/customSnackBar.dart';
import 'package:ivra_app/widgets/loadingDialog.dart';
import 'package:ivra_app/widgets/my_textfieldicon.dart';
import 'package:provider/provider.dart';
import 'package:ivra_app/models/usuario.dart';
import 'package:ivra_app/controllers/usuarioProvider.dart';
import 'package:ivra_app/views/Administracion/crearUsuario_screen.dart';
import 'package:shimmer/shimmer.dart';
import '../../controllers/PermisosController/permisoController.dart';
import '../../controllers/PermisosController/usuarioPermisoController.dart';
import '../../models/PermisosModels/permiso.dart';
import '../../models/PermisosModels/usuarioPermiso.dart';
import '../../utils/icon_library.dart';
import '../../utils/texts.dart';
import '../../widgets/ElevatedButton.dart';
import '../../widgets/appBar_decoration.dart';
import '../../widgets/customAlertDialog.dart';
import '../../widgets/customNoData.dart';
import '../../widgets/handleException.dart';
import '../../widgets/outlinedButton.dart';

class AdministracionModuloScreen extends StatefulWidget {
  const AdministracionModuloScreen({Key? key}) : super(key: key);

  @override
  _AdministracionModuloScreenState createState() =>
      _AdministracionModuloScreenState();
}

class _AdministracionModuloScreenState
    extends State<AdministracionModuloScreen> {
  final TextEditingController _searchController = TextEditingController();

  List<Usuario> filteredUsuarios = [];
  List<Usuario> listaUsuarios = [];
  Usuario? user;
  List<Permiso> listPermisos = [];
  List<bool>? listPermisosSwitch = [];
  List<String> listAreas=[];
  bool _isLoading = true;
  final transitionType = ContainerTransitionType.fade;

  @override
  void initState() {
    super.initState();
    _getUsuarios();
    const timeLimit = Duration(seconds: 10);
    Timer(timeLimit, () {
      if(listaUsuarios.isEmpty){
        setState(() {
          _isLoading = false;
        });
      }else{
        _isLoading = false;
      }
    });
  }

  void _searchUsers() {
    final searchTerm = _searchController.text.toLowerCase();

    final filteredUsers = listaUsuarios
        .where((user) =>
    (user.nombre_Completo.toLowerCase().contains(searchTerm) ||
            user.usuario.toLowerCase().contains(searchTerm) ||
            user.area.toLowerCase().contains(searchTerm)))
        .toList();
    setState(() {
      filteredUsuarios = filteredUsers;
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    if(size.width < 370 && size.height < 600){
      return  body(builderListPortrait());
    }else{
      return OrientationBuilder(
        builder: (context, orientation) {
          if (orientation == Orientation.portrait) {
            return body(builderListPortrait());
          } else {
            return body(builderListLandscape());
          }
        },
      );
    }
  }
  Widget body(Widget list){
    return Scaffold(
        appBar: myAppBar("Administración", OpenContainer(
          closedColor: ColorPalette.primaryColor, openColor: ColorPalette.primaryColor,
            closedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10),),
            transitionType: transitionType, transitionDuration: const Duration(seconds: 1),
            openBuilder: (context, _){
              return CrearUsuarioScreen(ListPermisos: listPermisos, areas: listAreas,);
            } ,
            closedBuilder: (context, VoidCallback openContainer) => const Padding(padding: EdgeInsets.symmetric(horizontal: 20), child:
            Icon(IconLibrary.iconAdd, color: ColorPalette.backgroundColor,),)
        ), context),
        body: RefreshIndicator(onRefresh: (() async {
          await _getUsuarios();
          _searchUsers();
        }), color: ColorPalette.primaryColor, child: SingleChildScrollView(
          child: Column(
            children: [
              Padding(padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Expanded(
                        child: Padding(padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
                          child: MyTextfieldIcon(labelText: "Buscar",
                            labelStyle: const TextStyle(color: ColorPalette.primaryColor), textController: _searchController,colorLineBase: ColorPalette.thirdColor,
                            colorLine: ColorPalette.primaryColor, enabled: true, toUpperCase: false, textStyle:  const TextStyle(color: ColorPalette.primaryColor),
                            suffixIcon: const Icon(IconLibrary.iconSearch , color: ColorPalette.primaryColor,),onChanged: ((String cadena){
                              _searchUsers();
                            }),
                          ),
                        )
                    )
                  ],
                ),
              ),
              list
            ],
          ),
        ),)
    );
  }
  Widget builderListPortrait(){
    return FutureBuilder<List<Usuario>>(
      future: getDatos(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: _buildLoadingIndicatorPortrait(10));
        } else {
          final filteredUsuariosList = snapshot.data ?? [];
          if (filteredUsuariosList.isNotEmpty) {
            return listUsuariosPortrait(filteredUsuarios);
          } else {
            if(_isLoading){
              return Center(child: _buildLoadingIndicatorPortrait(10));
            }else{
              return Center(child: NoDataWidget());
            }
          }
        }
      },
    );
  }
  Widget builderListLandscape(){
    return FutureBuilder<List<Usuario>>(
      future: getDatos(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: _buildLoadingIndicatorLandscape(10));
        } else {
          final filteredUsuariosList = snapshot.data ?? [];
          if (filteredUsuariosList.isNotEmpty) {
            return listUsuariosLandscape(filteredUsuarios);
          } else {
            if(_isLoading){
              return Center(child: _buildLoadingIndicatorLandscape(10));
            }else{
              return Center(child: NoDataWidget());
            }
          }
        }
      },
    );
  }
  Widget listUsuariosPortrait(List<Usuario> filteredUsuarios){
    return  Column(crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for(int i = 0; i < filteredUsuarios.length; i++)...[
          swipeCard(filteredUsuarios[i])
        ],
        SizedBox(height: MediaQuery.of(context).size.height, width: MediaQuery.of(context).size.width,)
      ],
    );
  }
  Widget listUsuariosLandscape(List<Usuario> filteredUsuarios){
    return Column(crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for(int i = 0; i < filteredUsuarios.length; i=i+2)...[
          Row(children: [
            SizedBox(width: MediaQuery.of(context).size.width/2,child:
            swipeCard(filteredUsuarios[i]),),
            if(i+1 < filteredUsuarios.length)...[
              SizedBox(width: MediaQuery.of(context).size.width/2,child:
              swipeCard(filteredUsuarios[i+1]),),
            ]
          ],)
        ],
        SizedBox(height: MediaQuery.of(context).size.height, width: MediaQuery.of(context).size.width,)
      ],
    );
  }
  Widget swipeCard(Usuario usuario){
    return MySwipeTileCard(colorBasico: ColorPalette.backgroundColor, colorLR: ColorPalette.yellowColor, colorRL: ColorPalette.redColor,
        colorFondo: ColorPalette.backgroundColor, radius: 10, horizontalPadding: 10, verticalPadding: 5,
        blur: 1, opacity: 0.35, offset: 1,
        containerB: Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: Row(mainAxisSize: MainAxisSize.max, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: <Widget>[
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Row(children: [
                  Text("NOMBRE COMPLETO: ",
                    style: TextStyle(color: ColorPalette.primaryColor, fontSize: 15, fontWeight: FontWeight.bold),),
                ]),
                SizedBox(width: 230,child: Row(children: [
                  Flexible(child: Text(usuario.nombre_Completo,),)
                ],),),
                const Row(children: [
                  Text("NOMBRE DE USUARIO: ",
                    style: TextStyle(color: ColorPalette.primaryColor, fontSize: 15, fontWeight: FontWeight.bold),),
                ],),
                Row(children: [Text(usuario.usuario,)],),
                const Row(children: [
                  Text("Area:", style: TextStyle(color: ColorPalette.primaryColor,fontWeight: FontWeight.bold),),
                ],),
                Row(children: [Text(usuario.area,)],),
              ],),
              Column(crossAxisAlignment: CrossAxisAlignment.start,children: [
                Icon(getIconForArea(usuario.area), size: 80, color: ColorPalette.primaryColor,)
              ],)
            ],)// Línea divisora personalizada,
        ), onTapLR: (){
          showDialog(context: context, barrierDismissible: false,
              builder:(BuildContext context){
                return StatefulBuilder(
                    builder: (BuildContext context1, StateSetter setState1)
                    {
                      return ScaffoldMessenger(child: Builder(
                        builder: (context1) => Scaffold(
                            backgroundColor: Colors.transparent,
                            body: alertDialogEditar(Texts.editUser, () async{
                              final usuarioProvider = UsuarioProvider();
                              final permisoProvider = PermisoProvider();
                              final areaProvider = AreaProvider();
                              final usuarioPermisosProvider = usuarioPermisoProvider();
                              LoadingDialog.showLoadingDialog(context1, Texts.loadingData);
                              await getUsuarioData(usuarioProvider, usuario.idUsuario!);
                              LoadingDialog.hideLoadingDialog(context1);
                              if(user != null && listPermisos.isNotEmpty){
                                await getPermisosSwitch(permisoProvider, usuarioPermisosProvider, usuario.idUsuario!, listPermisos);
                                await Navigator.pushReplacement(context1, MaterialPageRoute(
                                    builder: (context) => EditarUsuarioScreen(idUsuario: usuario.idUsuario!, usuario: user!, listPermisosSwitch: listPermisosSwitch!, permisos: listPermisos!, areas: listAreas,)),
                                );
                              }else{
                                Navigator.pop(context1);
                                CustomSnackBar.showErrorSnackBar(context, "Error al obtener datos");
                              }
                            })
                        ),
                      )
                      );
                    }
                );
              });
        },
        onTapRL: (){
          showDialog(context: context, barrierDismissible: false,
              builder:(BuildContext context1){
                return StatefulBuilder(
                    builder: (BuildContext context1, StateSetter setState1)
                    {
                      return ScaffoldMessenger(child: Builder(
                        builder: (context1) => Scaffold(
                            backgroundColor: Colors.transparent,
                            body: alertDialogConfirmar(Texts.deleteUser, () async {
                              final usuarioProvider = UsuarioProvider();
                              bool deletedUser = await deleteUsuario(usuarioProvider, usuario.idUsuario!);
                              Navigator.pop(context1);
                              if(deletedUser){
                                CustomSnackBar.showSuccessSnackBar(context, "Usuario eliminado con exito");
                                _getUsuarios();
                              }else{
                                CustomSnackBar.showErrorSnackBar(context, "Error al eliminar el usuario");
                              }
                              _searchController.text = "";
                              setState(() {});
                            })
                        ),
                      )
                      );
                    }
                );
              });
        }, containerRL: const Row(children: [
          Icon(IconLibrary.iconDelete, color: ColorPalette.textColor,)
        ],), containerLR: const Row(children: [
          Icon(IconLibrary.iconEdit, color: ColorPalette.textColor,)
        ],));
  }
  IconData getIconForArea(String area) {
    // Asigna un icono según el área
    switch (area.toLowerCase()) {
      case 'ventas':
        return IconLibrary.iconMoney;
      case 'analista financiero':
        return IconLibrary.iconMoney;
      case 'desarrollo':
        return IconLibrary.iconDevelopment;
      case 'comercialización':
        return IconLibrary.iconShoppingBag;
      case 'comercio':
        return IconLibrary.iconShoppingBag;
      case 'comercio exterior':
        return IconLibrary.iconShoppingBag;
      case 'compras':
        return IconLibrary.iconShoppingBag;
      case 'coordinador de rh':
        return IconLibrary.iconGroups;
      case 'credito y cobranza':
        return IconLibrary.iconPointSale;
      case 'inventario':
        return IconLibrary.iconInventory;
      case 'rastreo de pedidos':
        return IconLibrary.iconTracking;
      case 'recepcion':
        return IconLibrary.iconBusiness;
      case 'recursos humanos':
        return IconLibrary.iconGroups;
      case 'sgc':
        return IconLibrary.iconInventory;
      case 'tesoreria':
        return IconLibrary.iconBusiness;
      case 'zebra inventarios':
        return IconLibrary.iconQrCode;
      case 'ti':
        return IconLibrary.iconTI;
    // Agrega más casos según sea necesario
      default:
        return IconLibrary.iconBusiness; // Icono predeterminado si el área no coincide
    }
  }
  Widget cardEsqueleto(){
    return Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Card(
        color: Colors.white, borderOnForeground: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Shimmer.fromColors(baseColor: Colors.grey.shade300,
                    highlightColor: Colors.grey.shade100, enabled: true,
                    child: Row(mainAxisSize: MainAxisSize.max, mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                      Column(crossAxisAlignment: CrossAxisAlignment.start,children: [
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                          Container(
                            height: 17, margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
                            width: 180, decoration:
                          BoxDecoration(
                            color: Colors.grey,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          ),
                        ],),
                        Row(children: [
                          Container(
                            height: 14, margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
                            width: 200, decoration:
                          BoxDecoration(
                            color: Colors.grey,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          ),
                        ],),
                        Row(children: [
                          Container(
                            height: 17, margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
                            width: 195, decoration:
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
                            height: 17, margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
                            width: 60, decoration:
                          BoxDecoration(
                            color: Colors.grey,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          ),
                        ],
                        ),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                          Container(
                            height: 14, margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
                            width: 165, decoration:
                          BoxDecoration(
                            color: Colors.grey,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          ),
                        ],
                        ),
                      ],
                      ),
                      Column(crossAxisAlignment: CrossAxisAlignment.start,children: [
                        Row(children: [
                          Container(
                            height: 82, margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
                            width: 82, decoration:
                          BoxDecoration(
                            color: Colors.grey,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          ),
                        ],),
                      ],)
                    ],)
                ),
              ],
            )
        )
    ),);
  }

  Widget _buildLoadingIndicatorPortrait(int n) {
    List<Widget> buttonList = List.generate(n, (index) {
      return cardEsqueleto();
    });
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.max,
        children: buttonList,
      ),
    );
  }
  Widget _buildLoadingIndicatorLandscape(int n) {
    List<Widget> buttonList = List.generate(n, (index) {
      return cardEsqueleto();
    });
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.max,
        children: [
          Row(children: [
            SizedBox(width: MediaQuery.of(context).size.width/2,child: Column(children: buttonList,),),
            SizedBox(width: MediaQuery.of(context).size.width/2,child: Column(children: buttonList,),)
          ],
          )
        ],
      ),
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
          onPressed:onPressed,
        ),
      ],
    );
  }
  Widget alertDialogEditar(String title,Function() onPressed) {
    return CustomAlertDialog(title: title,
      content: const Text(Texts.askEditConfirm),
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
  Future<void> getUsuarioData(UsuarioProvider usuarioProvider, String userID) async {
    try {
      Usuario? usuario = await usuarioProvider.getUsuarioID(userID);
      print(usuario?.usuario);
      user = usuario;
    } catch (e) {
      print('Error al obtener datos de usuario: $e');
    }
  }
  Future<void> getPermisos(PermisoProvider permisoProvider) async {
    try {
      List<Permiso>? permisos = await permisoProvider.getPermisos();
      List<Permiso> permisosList = [];
      permisosList = await permisos;
      print(permisosList.first.nombrePermiso);
      listPermisos = permisosList;
    } catch (e) {
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
      print('Error al obtener permisos: $e');
    }
  }
  Future<void> getPermisosSwitch(PermisoProvider permisoProvider, usuarioPermisoProvider usuarioPermisosProvider, String userID, List<Permiso> listPermisos) async {
    try {
      List<bool> permisosSwitch = [];
      for (int i = 0; i < listPermisos.length; i++) {
        permisosSwitch.add(false);
      }
      List<UsuarioPermiso> usuarioPermisoList = await usuarioPermisosProvider.getUsuarioID(userID);
      for(int i = 0; i < listPermisos.length; i++){
        for(int j = 0; j < usuarioPermisoList.length; j++){
          if(listPermisos[i].IDPermiso == usuarioPermisoList[j].IDPermiso){
            permisosSwitch[i] = true;
          }
        }
      }
      listPermisosSwitch = permisosSwitch;
    } catch (e) {
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
      print('Error al obtener permisos: $e');
    }
  }
  Future<void> getArea(AreaProvider areaProvider)async {
    try {
      List<Area>? areas = await areaProvider.getAreas();
      print(areas.first.nombre);
      listAreas = await areas.map((area) => area.nombre).toList();
    } catch (e) {
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
      print('Error al obtener areas: $e');
    }
  }
  Future<bool> deleteUsuario(UsuarioProvider usuarioProvider, String userID) async {
    try {
      bool userDeleted = await usuarioProvider.deleteUsuario(userID);
      return userDeleted;
    } catch (e) {
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
      print('Error al obtener permisos: $e');
      return false;
    }
  }
  Future<List<Usuario>> getDatos() async {
    try {
      return listaUsuarios;
    } catch (e) {
      print('Error al obtener permisos: $e');
      return [];
    }
  }
  Future<void> _getUsuarios() async {
    try{
      final usuarioProvider = Provider.of<UsuarioProvider>(context, listen: false);
      List<Usuario> listUsers =  await usuarioProvider.getUsuariosAdmin();
      final permisoProvider = PermisoProvider();
      final areaProvider = AreaProvider();
      LoadingDialog.showLoadingDialog(context, Texts.loadingData);
      await getPermisos(permisoProvider);
      await getArea(areaProvider);
      LoadingDialog.hideLoadingDialog(context);
      setState(() {
        filteredUsuarios = listUsers;
        listaUsuarios = listUsers;
      });
    }catch(e){
      CustomSnackBar.showErrorSnackBar(context, Texts.errorGettingData);
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
      print('Error al obtener usuarios: $e');
    }
  }
}