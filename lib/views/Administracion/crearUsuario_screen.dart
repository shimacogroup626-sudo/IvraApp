//Clase para crear usuario
//Fabrizio Moreno Mejia
//Fecha de creación: 12/12/2023
//Contacto: fabriziomm2001@gmail.com
import 'package:flutter/services.dart';
import 'package:ivra_app/controllers/PermisosController/usuarioPermisoController.dart';
import 'package:flutter/material.dart';
import 'package:ivra_app/controllers/usuarioProvider.dart';
import 'package:ivra_app/models/PermisosModels/permiso.dart';
import 'package:ivra_app/models/PermisosModels/usuarioPermiso.dart';
import 'package:ivra_app/models/usuario.dart';
import 'package:ivra_app/utils/color_palette.dart';
import 'package:ivra_app/utils/icon_library.dart';
import 'package:ivra_app/widgets/customSnackBar.dart';
import 'package:ivra_app/widgets/handleException.dart';
import 'package:ivra_app/widgets/loadingDialog.dart';
import 'package:ivra_app/widgets/my_button_decoration.dart';
import 'package:ivra_app/widgets/my_textfieldicon.dart';

import '../../utils/texts.dart';
import '../../widgets/ElevatedButton.dart';
import '../../widgets/customAlertDialog.dart';
import '../../widgets/dropdown_decoration.dart';
import '../../widgets/outlinedButton.dart';

class CrearUsuarioScreen extends StatefulWidget {

  final List<Permiso> ListPermisos;
  final List<String> areas;
  CrearUsuarioScreen({required this.ListPermisos, required this.areas});

  @override
  _CrearUsuarioScreenState createState() => _CrearUsuarioScreenState();
}

class _CrearUsuarioScreenState extends State<CrearUsuarioScreen> {
  final TextEditingController _nombreCompletoController = TextEditingController();
  final TextEditingController _nombreUsuarioController = TextEditingController();
  final TextEditingController _contrasenaController = TextEditingController();
  final TextEditingController _confirmarContrasenaController = TextEditingController();
  List<Permiso> listPermiso = [];
  List<bool> permisosSwitch = [];
  bool postResult = false;
  List<String> listAreas = [];
  String selectedItem = "";

  @override
  void initState(){
    super.initState();
    getPermisos();
    listAreas = widget.areas;
    selectedItem = listAreas.first;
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
  Widget build(BuildContext context) {
    final usuarioProvider = UsuarioProvider();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false,
        backgroundColor: ColorPalette.primaryColor,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(10))
        ),
        title: const Text('Crear Usuario'),
        leading: IconButton(
          icon: const Icon(IconLibrary.iconBack),
          onPressed: () async {
            bool confirmacion = await mostrarDialogoDeConfirmacion(context, (){Navigator.of(context).pop(true);});
            if(confirmacion){
              Navigator.of(context).pop();
            }
          },
        ),
      ),
      body: WillPopScope(
        onWillPop: () async {
          bool confirmacion = await mostrarDialogoDeConfirmacion(context, (){Navigator.of(context).pop(true);});
          return confirmacion;
        },
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 16.0),
              Padding(padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(10),
                        color: ColorPalette.primaryColor), padding: const EdgeInsets.all(14.0),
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
                          setState(() {
                            selectedItem = newValue!;
                          });
                        }),
                    const SizedBox(height: 10,),
                    Container(
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: ColorPalette.primaryColor),
                      padding: const EdgeInsets.all(14.0),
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
                          for(int i = 0; i < listPermiso.length; i++)...[
                            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(listPermiso[i].nombrePermiso!),
                                Switch(value: permisosSwitch[i] ?? false,
                                  activeColor: ColorPalette.primaryColor,
                                  inactiveTrackColor: Colors.grey,
                                  activeThumbImage: const AssetImage('assets/icon.png'),
                                  onChanged: (value) {
                                    setState(() {
                                      permisosSwitch[i] = value;
                                    });
                                    print('${listPermiso[i].nombrePermiso} : $value');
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
                      //final tipoUsuario = selectedItem;
                      if(nombreCompleto.isNotEmpty && nombreUsuario.isNotEmpty && contrasena.isNotEmpty && confirmarContrasena.isNotEmpty
                          && area.isNotEmpty){
                        //&& tipoUsuario.isNotEmpty
                        if(nombreCompleto != "" && nombreUsuario != "" && contrasena != "" && confirmarContrasena != ""
                            && area != ""){
                          //&& tipoUsuario != ""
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
                                                    Usuario? user = Usuario(idUsuario: null, contrasea: contrasena, usuario: nombreUsuario, nombre_Completo: nombreCompleto, area: area);
                                                    bool postUserResult = await usuarioProvider.postUsuario(user);
                                                    if(postUserResult){
                                                      user = await usuarioProvider.getUsuarioWS(nombreUsuario, contrasena);
                                                      postResult = false;
                                                      for(int i = 0; i < permisosSwitch.length; i++){
                                                        UsuarioPermiso usuarioPermiso = await UsuarioPermiso(IDPermiso: listPermiso[i].IDPermiso, IDUsuario: user?.idUsuario, IDUsuario_Permiso: null);
                                                        postResult = await usuarioPermisoProvider().postUsuarioPermiso(usuarioPermiso, permisosSwitch[i] == true? 1 : 0);
                                                        print(postResult);
                                                        if(postResult == false){
                                                          break;
                                                        }
                                                      }
                                                   LoadingDialog.hideLoadingDialog(context2);
                                                      Navigator.pop(context2);
                                                      if(postResult){
                                                        await showDialog(context: context, barrierDismissible: false,
                                                            builder:(BuildContext context1){
                                                              return StatefulBuilder(
                                                                  builder: (BuildContext context2, StateSetter setState)
                                                                  {
                                                                    return ScaffoldMessenger(child: Builder(
                                                                      builder: (context2) => Scaffold(
                                                                          backgroundColor: Colors.transparent,
                                                                          body: CustomAlertDialog(
                                                                            title: 'Registro de usuario',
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
                                                        CustomSnackBar.showInfoSnackBar(context, Texts.errorSavingRoute);
                                                      }
                                                    }else{
                                                      Navigator.pop(context2);
                                                      CustomSnackBar.showInfoSnackBar(context, Texts.errorSavingRoute);
                                                    }
                                                  }catch(e){
                                                    LoadingDialog.hideLoadingDialog(context2);
                                                    Navigator.pop(context2);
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
      content: const Text(Texts.askSaveConfirm),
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
  Future<void> getPermisos() async {
    try {
      listPermiso = widget.ListPermisos;
      setState(() {});
      for (int i = 0; i < listPermiso.length; i++) {
        permisosSwitch.add(false);
      }
    } catch (e) {
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
      print('Error al obtener permisos: $e');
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
              onPressed: () {
                Navigator.of(context).pop(false); // Cierra el diálogo
              },
            ),
            ElevatedButtonIVRA(
              text: Texts.accept,
              onPressed:onPressed, // Botón de Aceptar
            ),
          ],
        );
      },
    );
  }
}
