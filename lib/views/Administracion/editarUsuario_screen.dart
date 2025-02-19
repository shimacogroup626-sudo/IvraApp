//Clase para editar usuario
//Fabrizio Moreno Mejia
//Fecha de creación: 12/12/2023
//Contacto: fabriziomm2001@gmail.com
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:ivra_app/controllers/PermisosController/permisoController.dart';
import 'package:ivra_app/controllers/PermisosController/usuarioPermisoController.dart';
import 'package:flutter/material.dart';
import 'package:ivra_app/controllers/usuarioProvider.dart';
import 'package:ivra_app/models/PermisosModels/permiso.dart';
import 'package:ivra_app/models/PermisosModels/usuarioPermiso.dart';
import 'package:ivra_app/models/usuario.dart';
import 'package:ivra_app/utils/color_palette.dart';
import 'package:ivra_app/utils/icon_library.dart';
import 'package:ivra_app/widgets/customSnackBar.dart';
import 'package:ivra_app/widgets/dropdown_decoration.dart';
import 'package:ivra_app/widgets/handleException.dart';
import 'package:ivra_app/widgets/loadingDialog.dart';
import 'package:ivra_app/widgets/my_button_decoration.dart';
import 'package:ivra_app/widgets/my_textfieldicon.dart';
import '../../utils/texts.dart';
import '../../widgets/ElevatedButton.dart';
import '../../widgets/customAlertDialog.dart';
import '../../widgets/outlinedButton.dart';

class EditarUsuarioScreen extends StatefulWidget {
  final String idUsuario;
  final Usuario usuario;
  final List<Permiso> permisos;
  final List<bool> listPermisosSwitch;
  final List<String> areas;

  EditarUsuarioScreen({required this.idUsuario, required this.usuario, required this.permisos,
    required this.listPermisosSwitch, required this.areas});

  @override
  _EditarUsuarioScreen createState() => _EditarUsuarioScreen();
}

class _EditarUsuarioScreen extends State<EditarUsuarioScreen> {
  final TextEditingController _nombreCompletoController = TextEditingController();
  final TextEditingController _nombreUsuarioController = TextEditingController();
  final TextEditingController _contrasenaController = TextEditingController();
  final TextEditingController _confirmarContrasenaController = TextEditingController();
  List<Permiso> listPermisos = [];
  List<bool> permisosSwitch = [];
  List<String> listAreas = [];
  String selectedItem = "";

  @override
  void initState(){
    super.initState();
    getUsuarioData(widget.usuario);
    listAreas = widget.areas;
    listPermisos = widget.permisos;
    permisosSwitch = widget.listPermisosSwitch;
  }
  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    final usuarioProvider = UsuarioProvider();
    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false, backgroundColor: ColorPalette.primaryColor,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(10))),
        title: const Text('Editar Usuario'),
        leading: IconButton(icon: const Icon(Icons.arrow_back),
          onPressed: () async {
            bool confirmacion = await mostrarDialogoDeConfirmacion(context, (){Navigator.of(context).pop(true);});
            if(confirmacion){Navigator.of(context).pop();}
          },
        ),
      ),
      body: WillPopScope(
        onWillPop: () async{
          bool confimarcion = await mostrarDialogoDeConfirmacion(context, (){Navigator.of(context).pop(true);});
          return confimarcion;
        },
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 16.0),
              Padding(padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Container(
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: ColorPalette.primaryColor),
                      padding: const EdgeInsets.all(14.0),
                      child: const Center(
                        child: Text('DATOS DEL USUARIO',
                          style: TextStyle(color: Colors.white,
                            fontSize: 18.0, fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    MyTextfieldIcon(labelText: "Nombre completo", textController: _nombreCompletoController,
                      colorLine: ColorPalette.primaryColor, enabled: true, toUpperCase: false,
                      suffixIcon: const Icon(IconLibrary.iconPerson, color: ColorPalette.primaryColor,),
                      labelStyle: const TextStyle(color: ColorPalette.primaryColor),
                      colorLineBase: ColorPalette.secondaryColor, formatting: false,
                    ),
                    const SizedBox(height: 16.0),
                    MyTextfieldIcon(labelText: "Nombre de usuario", textController: _nombreUsuarioController,
                      colorLine: ColorPalette.primaryColor, enabled: true, toUpperCase: false,
                      suffixIcon: const Icon(IconLibrary.iconUser, color: ColorPalette.primaryColor,),
                      labelStyle: const TextStyle(color: ColorPalette.primaryColor),
                      colorLineBase: ColorPalette.secondaryColor, formatting: false,
                    ),
                    const SizedBox(height: 16.0),
                    MyTextfieldIcon(labelText: "Contraseña", textController: _contrasenaController,
                      colorLine: ColorPalette.primaryColor, enabled: true, toUpperCase: false,
                      suffixIcon: const Icon(IconLibrary.iconLock, color: ColorPalette.primaryColor,),
                      labelStyle: const TextStyle(color: ColorPalette.primaryColor),formatting: false,
                      colorLineBase: ColorPalette.secondaryColor,
                    ),
                    const SizedBox(height: 16.0),
                    MyTextfieldIcon(labelText: "Confirmar contraseña", textController: _confirmarContrasenaController,
                      colorLine: ColorPalette.primaryColor, enabled: true, toUpperCase: false,
                      suffixIcon: const Icon(IconLibrary.iconLock, color: ColorPalette.primaryColor,),
                      labelStyle: const TextStyle(color: ColorPalette.primaryColor),
                      colorLineBase: ColorPalette.secondaryColor,formatting: false,
                    ),
                    const SizedBox(height: 16.0),
                    const Row(children: [
                      Text("Área", style: (TextStyle(color: ColorPalette.primaryColor)),),
                    ],),
                    MyDropdown(dropdownItems: listAreas, suffixIcon: const Icon(IconLibrary.iconBusiness,
                        color: ColorPalette.primaryColor),
                        textStyle:  const TextStyle(color: ColorPalette.textColor),
                        selectedItem: selectedItem, onPressed: (newValue) {
                          setState(() {selectedItem = newValue!;});
                    }),
                    const SizedBox(height: 10,),
                    Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(10),
                        color: ColorPalette.primaryColor), padding: const EdgeInsets.all(14.0),
                      child: const Center(
                        child: Text('PERMISOS',
                          style: TextStyle(color: Colors.white,
                            fontSize: 18.0, fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const Text("Permite el acceso al módulo correspondiente"),
                    const SizedBox(height: 10,),
                    Padding(padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
                        child: Column(children: [
                          for(int i = 0; i < listPermisos.length; i++)...[
                            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(listPermisos[i].nombrePermiso!),
                                Switch(
                                  value: permisosSwitch[i] ?? false,
                                  activeColor: ColorPalette.primaryColor,
                                  inactiveTrackColor: Colors.grey,
                                  activeThumbImage: const AssetImage('assets/icon.png'),
                                  onChanged: (value) {
                                    setState(() {
                                      permisosSwitch[i] = value;
                                    });
                                    print('${listPermisos[i].nombrePermiso} : $value');
                                  },
                                ),
                              ],
                            )
                          ],
                        ])
                    ),
                    const SizedBox(height: 16.0),
                    MyButton(onTap: () async {
                      final nombreCompleto = _nombreCompletoController.text;
                      final nombreUsuario = _nombreUsuarioController.text;
                      final contrasena = _contrasenaController.text;
                      final confirmarContrasena = _confirmarContrasenaController.text;
                      final area = selectedItem;
                      if(nombreCompleto.isNotEmpty && nombreUsuario.isNotEmpty && contrasena.isNotEmpty && confirmarContrasena.isNotEmpty
                          && area.isNotEmpty){
                        if(nombreCompleto != "" && nombreUsuario != "" && contrasena != "" && confirmarContrasena != ""
                            && area != ""){
                          bool permisoAceptado = false;
                          for(var permiso in permisosSwitch){
                            if(permiso){
                              permisoAceptado = true;
                              break;
                            }
                          }
                          if(permisoAceptado){
                            if(contrasena == confirmarContrasena){
                              await showDialog(context: context, barrierDismissible: false,
                                  builder:(BuildContext context1){
                                    return StatefulBuilder(
                                        builder: (BuildContext context2, StateSetter setState1)
                                        {
                                          return ScaffoldMessenger(child: Builder(
                                            builder: (context2) => Scaffold(
                                                backgroundColor: Colors.transparent,
                                                body: alertDialogConfirmar(Texts.confirm, () async {
                                                  try{
                                                    LoadingDialog.showLoadingDialog(context2, Texts.savingData);
                                                    Usuario? user = Usuario(idUsuario: widget.idUsuario, contrasea: contrasena, usuario: nombreUsuario, nombre_Completo: nombreCompleto, area: area);
                                                    bool postUserResult = await usuarioProvider.postUsuario(user);
                                                    print(postUserResult);

                                                    if(postUserResult){
                                                      user = await usuarioProvider.getUsuarioWS(nombreUsuario, contrasena);
                                                      bool postResult = false;
                                                      for(int i = 0; i < permisosSwitch.length; i++){
                                                        UsuarioPermiso usuarioPermiso = UsuarioPermiso(IDPermiso: listPermisos[i].IDPermiso, IDUsuario: widget.idUsuario, IDUsuario_Permiso: null);
                                                        postResult = await usuarioPermisoProvider().postUsuarioPermiso(usuarioPermiso, permisosSwitch[i] == true? 1 : 0);
                                                      }
                                                      LoadingDialog.hideLoadingDialog(context2);
                                                      Navigator.pop(context2);
                                                      if(postResult){
                                                        showDialog(context: context, barrierDismissible: false,
                                                            builder:(BuildContext context1){
                                                              return StatefulBuilder(
                                                                  builder: (BuildContext context2, StateSetter setState)
                                                                  {
                                                                    return ScaffoldMessenger(child: Builder(
                                                                      builder: (context2) => Scaffold(
                                                                          backgroundColor: Colors.transparent,
                                                                          body: CustomAlertDialog(
                                                                            title: 'Edición de usuario',
                                                                            content: const Padding(
                                                                              padding: EdgeInsets.all(1),
                                                                              child: Form(
                                                                                child: Column(
                                                                                  children: [
                                                                                    Text(Texts.editSuccess),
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
                                                        CustomSnackBar.showErrorSnackBar(context, "Error al guardar los datos del usuario");
                                                      }
                                                    }else{
                                                      CustomSnackBar.showErrorSnackBar(context, "Error al guardar los datos del usuario");
                                                    }
                                                  }catch(e){
                                                    LoadingDialog.hideLoadingDialog(context2);
                                                    Navigator.pop(context2);
                                                    CustomSnackBar.showErrorSnackBar(context, "Error al guardar los datos del usuario");
                                                    final connectionExceptionHandler = ConnectionExceptionHandler();
                                                    connectionExceptionHandler.handleConnectionException(context, e);
                                                    print('Error al al guardar los datos del usuario: $e');
                                                  }
                                                })
                                            ),
                                          )
                                          );
                                        }
                                    );
                                  });
                            }else{
                              CustomSnackBar.showInfoSnackBar(context, "Las contraseñas no coinciden");
                            }
                          }else{
                            CustomSnackBar.showInfoSnackBar(context, "Escoge por lo menos un permiso para continuar");
                          }
                        }
                      }else{
                        CustomSnackBar.showInfoSnackBar(context, Texts.completeError);
                      }
                    }, text: "Guardar", padding: 10, margin: 100, borderRadius: 10,
                        colorText: ColorPalette.backgroundColor, colorButton: ColorPalette.primaryColor,
                        suffixIcon: const Icon(IconLibrary.iconSave, color: ColorPalette.backgroundColor,), prefixIcon: null),
                  ],
                ),
              ),
            ],
          ),
        ),
      )
    );
  }
  Widget alertDialogConfirmar(String title,Function() onPressed) {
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
  Future<void> getPermisos(PermisoProvider permisoProvider, usuarioPermisoProvider usuarioPermisosProvider, String userID) async {
    try {
      List<Permiso>? permisos = await permisoProvider.getPermisos();
      listPermisos = await permisos;
      print(listPermisos.first.nombrePermiso);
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
      setState(() {});
    } catch (e) {
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
      print('Error al obtener permisos: $e');
    }
  }

  Future<void> getUsuarioData(Usuario usuario) async {
    try {
      _nombreCompletoController.text = usuario!.nombre_Completo;
      _nombreUsuarioController.text = usuario.usuario;
      selectedItem = usuario.area;
      _contrasenaController.text = usuario.contrasea;
      _confirmarContrasenaController.text = usuario.contrasea;
      setState(() {});
    } catch (e) {
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
      print('Error al obtener datos de usuario: $e');
    }
  }
  Future<bool> mostrarDialogoDeConfirmacion(BuildContext context, Function() onPressed) async {
    return await showDialog(barrierDismissible: false, context: context,
      builder: (context) {
        return CustomAlertDialog(
          title: Texts.alertExit,
          content: const Text(Texts.alertRegistryExit),
          actions: <Widget>[
            OutlinedButtonIVRA(
              text: Texts.cancel,
              onPressed: () {Navigator.of(context).pop(false);},
            ),
            ElevatedButtonIVRA(text: Texts.accept, onPressed:onPressed,),
          ],
        );
      },
    );
  }
}
