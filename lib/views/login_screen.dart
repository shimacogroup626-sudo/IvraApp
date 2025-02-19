/*
@author: Esmeralda Velazquez
@contact: velazquezesmeraldard@gmail.com
@co-author: Fabrizio Moreno Mejía
@contact: fabriziomm2001@gmail.com
 */
import 'package:flutter/material.dart';
import 'package:ivra_app/controllers/usuarioProvider.dart';
import 'package:ivra_app/views/home_screen.dart';
import 'package:provider/provider.dart';
import 'package:ivra_app/utils/texts.dart';
import 'package:ivra_app/utils/color_palette.dart';
import 'package:ivra_app/utils/icon_library.dart';
import '../models/usuario.dart';
import 'package:ivra_app/widgets/customSnackBar.dart';
import 'package:ivra_app/widgets/handleException.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  // ignore: library_private_types_in_public_api
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final txtUsuario = TextEditingController();
  final txtContrasena = TextEditingController();
  bool obscureText = true;
  bool isButtonDisabled = true;

  @override
  initState() {
    super.initState();
    _verificarUsuario();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    print(size);
    if(size.width < 370 && size.height < 600){
      return  buildPortraitLayout();
    }else{
      return OrientationBuilder(
        builder: (context, orientation) {
          if (orientation == Orientation.portrait) {
            return buildPortraitLayout();
          } else {
            return buildLandscapeLayout();
          }
        },
      );
    }

  }

  Widget buildPortraitLayout() {
    final size = MediaQuery.of(context).size;
    return Scaffold(
        body: SizedBox(
          width: double.infinity,
          height: double.infinity,
          child: Stack(
            children: [
              cajacolor(size),
              iconoEmpresa(),
              loginForm(context, txtUsuario, txtContrasena),
            ],
          ),
        )
    );
  }

  Widget buildLandscapeLayout() {
    final size = MediaQuery.of(context).size;
    return Scaffold(
        body: Row(
          children: [
            Container(
              width: size.width / 2,
              height: size.height,
              color: ColorPalette.primaryColor,
              alignment: Alignment.center,
              child: iconoEmpresa(),
            ),
            Container(
              width: size.width / 2,
              height: size.height,
              color: ColorPalette.backgroundColor,
              alignment: Alignment.center,
              child: loginFormHorizontally(context, txtUsuario, txtContrasena),
            ),
          ],
        )
    );
  }
  Widget loginForm(BuildContext context, TextEditingController txtUsuario,
      TextEditingController txtContrasena) {
    final usuarioProvider = Provider.of<UsuarioProvider>(context);
    return SingleChildScrollView(
      child: Column(
        // formulario
        children: [
          const SizedBox(height: 270),
          Container(
            padding: const EdgeInsets.all(20),
            margin: const EdgeInsets.symmetric(horizontal: 30),
            width: double.infinity,
            decoration: BoxDecoration(
              color: ColorPalette.backgroundColor,
              borderRadius: BorderRadius.circular(25),
              boxShadow: const [
                // lista
                BoxShadow(
                  color: ColorPalette.shading,
                  blurRadius: 15,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            // Texto inicio de sesión
            child: Column(
              children: [
                const SizedBox(height: 10),
                const Text(
                  Texts.loginTitle,
                  style: TextStyle(
                      fontFamily: 'AxisExtraBold',
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: ColorPalette.primaryColor),
                ),
                const SizedBox(height: 30),
                Form(
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    children: [
                      userAdd(txtUsuario),
                      const SizedBox(height: 30),
                      // Widget para contraseña
                      Stack(
                        alignment: Alignment.centerRight,
                        children: [
                          addPassword(txtContrasena, context, txtUsuario,
                              usuarioProvider),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                obscureText = !obscureText;
                              });
                            },
                            child: Icon(
                              obscureText
                                  ? IconLibrary.iconSeePassword
                                  : IconLibrary.iconNotSeePassword,
                              color: ColorPalette.primaryColor,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 30),
                      // Boton para ingresar 'Aceptar'
                      buttonComeIn(
                          context, txtUsuario, txtContrasena, usuarioProvider),
                    ],
                  ),
                )
              ],
            ),
          ),
          const SizedBox(height: 40),
          const Text(
            Texts.version,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              fontFamily: 'Montserrat-Medium',
            ),
          ),
        ],
      ),
    );
  }
  Widget loginFormHorizontally(BuildContext context, TextEditingController txtUsuario,
      TextEditingController txtContrasena) {
    final usuarioProvider = Provider.of<UsuarioProvider>(context);
    return SingleChildScrollView(
      child: Column(
        // formulario
        children: [
          const SizedBox(height: 100),
          Container(
            padding: const EdgeInsets.all(20),
            margin: const EdgeInsets.symmetric(horizontal: 30),
            width: double.infinity,
            decoration: BoxDecoration(
              color: ColorPalette.backgroundColor,
              borderRadius: BorderRadius.circular(25),
              boxShadow: const [
                // lista
                BoxShadow(
                  color: ColorPalette.shading,
                  blurRadius: 15,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            // Texto inicio de sesión
            child: Column(
              children: [
                const SizedBox(height: 10),
                const Text(
                  Texts.loginTitle,
                  style: TextStyle(
                      fontFamily: 'AxisExtraBold',
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: ColorPalette.primaryColor),
                ),
                const SizedBox(height: 30),
                Form(
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    children: [
                      userAdd(txtUsuario),
                      const SizedBox(height: 30),
                      // Widget para contraseña
                      Stack(
                        alignment: Alignment.centerRight,
                        children: [
                          addPassword(txtContrasena, context, txtUsuario,
                              usuarioProvider),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                obscureText = !obscureText;
                              });
                            },
                            child: Icon(
                              obscureText
                                  ? IconLibrary.iconSeePassword
                                  : IconLibrary.iconNotSeePassword,
                              color: ColorPalette.primaryColor,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 30),
                      // Boton para ingresar 'Aceptar'
                      buttonComeIn(
                          context, txtUsuario, txtContrasena, usuarioProvider),
                    ],
                  ),
                )
              ],
            ),
          ),
          const SizedBox(height: 40),
          const Text(
            Texts.version,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              fontFamily: 'Montserrat-Medium',
            ),
          ),
        ],
      ),
    );
  }

  MaterialButton buttonComeIn(
      BuildContext context,
      TextEditingController txtUsuario,
      TextEditingController txtContrasena,
      UsuarioProvider usuarioProvider) {
    return MaterialButton(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      disabledColor: ColorPalette.disabled,
      color: ColorPalette.primaryColor,
      onPressed: isButtonDisabled
          ? () {
              setState(() {
                isButtonDisabled = false;
              });
              _submitButtonPressed(context, txtUsuario, txtContrasena, usuarioProvider);
            }
          : null,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 80,
          vertical: 15,
        ),
        child: const Text(
          Texts.intoLogin,
          style: TextStyle(
            color: ColorPalette.backgroundColor,
            fontFamily: 'Montserrat-Medium',
          ),
        ),
      ),
    );
  }

  Widget addPassword(
      TextEditingController txtContrasena,
      BuildContext context,
      TextEditingController txtUsuario,
      UsuarioProvider usuarioProvider) {
    return TextFormField(
      autocorrect: false,
      obscureText: obscureText,
      controller: txtContrasena,
      decoration: const InputDecoration(
        hintText: Texts.addPassword,
        labelText: Texts.password,
        prefixIcon: Icon(Icons.lock_outline, color: ColorPalette.primaryColor,),
        labelStyle: TextStyle(color: ColorPalette.primaryColor),
        focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: ColorPalette.primaryColor)),
      ),
      validator: (value) {
        return (value != null && value.length >= 4) ? null : Texts.sizePassword;
      },
      onFieldSubmitted: (_) {
        _submitButtonPressed(
            context, txtUsuario, txtContrasena, usuarioProvider);
      },
    );
  }

  TextFormField userAdd(TextEditingController txtUsuario) {
    return TextFormField(
      autocorrect: false,
      controller: txtUsuario,
      decoration: const InputDecoration(
        hintText: Texts.addUserName,
        labelText: Texts.userName,
        prefixIcon: Icon(IconLibrary.iconPerson,color: ColorPalette.primaryColor,),
        labelStyle: TextStyle(color: ColorPalette.primaryColor),
        focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: ColorPalette.primaryColor)),
      ),
      validator: (value) {
        return (value != null && value.isNotEmpty) ? null : Texts.addUserName;
      },
    );
  }

  Future<void> _verificarUsuario() async {
    UsuarioProvider usuarioProvider = UsuarioProvider();
    Usuario? user = await usuarioProvider.getUsuario();
    if (user != null) {
      // ignore: use_build_context_synchronously
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => HomeScreen(
            usuario: user.usuario,
            nombre_Completo: user.nombre_Completo,
            area: user.area,
            idUsuario: user.idUsuario!,
          ),
        ),
      );
    } else {
      print("El usuario ha cerrado sesion");
    }
  }

  Future<void> _submitButtonPressed(
    BuildContext context,
    TextEditingController txtUsuario,
    TextEditingController txtContrasena,
    UsuarioProvider usuarioProvider,
  ) async {
    try {
      String usuario = txtUsuario.text.trim();
      String contrasena = txtContrasena.text.trim();

      Usuario? user = await usuarioProvider.getUsuarioWS(usuario, contrasena);
      if (user != null) {
        print(user.usuario);
        print('Wii');
        // ignore: use_build_context_synchronously
        CustomSnackBar.showSuccessSnackBar(context, Texts.welcome);
        usuarioProvider.guardarUsuario(user);
        // ignore: use_build_context_synchronously
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => HomeScreen(
              usuario: usuario,
              nombre_Completo: user.nombre_Completo,
              area: user.area,
              idUsuario: user.idUsuario!,
            ),
          ),
        );
        setState(() {
          isButtonDisabled = true;
        });
      } else {
        setState(() {
          isButtonDisabled = true;
        });
        // ignore: use_build_context_synchronously
        CustomSnackBar.showWarningSnackBar(context, Texts.incorrectPassword);
      }
    } catch (e) {
      final connectionExceptionHandler = ConnectionExceptionHandler();
        connectionExceptionHandler.handleConnectionException(context, e);
      setState(() {
        isButtonDisabled = true;
      });
    }
  }

  SafeArea iconopersona() {
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.only(top: 30),
        width: double.infinity,
        child: const Icon(
          Icons.person_pin,
          color: ColorPalette.backgroundColor,
          size: 100,
        ),
      ),
    );
  }

  Container cajacolor(Size size) {
    return Container(
      // recuadro Azul
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.fromRGBO(17, 85, 162, 1),
            Color.fromRGBO(17, 85, 162, 1),
            Color.fromRGBO(11, 39, 70, 1),
            Color.fromRGBO(6, 25, 46, 1),
          ],
        ),
      ),
      width: double.infinity,
      height: size.height * 0.4,
    );
  }
}

SafeArea iconoEmpresa() {
  return SafeArea(
    child: Container(
      margin: const EdgeInsets.only(top: 30),
      width: double.infinity,
      child: Image.asset(
        'assets/iconoLogin.png',
        width: 230,
        height: 230,
        fit: BoxFit.contain,
      ),
    ),
  );
}

