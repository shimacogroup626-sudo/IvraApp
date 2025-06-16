import 'package:flutter/material.dart';
import 'dart:io';
import 'package:ivra_app/controllers/MinutasControllers/asistenteController.dart';
import 'package:ivra_app/controllers/MinutasControllers/lugarController.dart';
import 'package:ivra_app/controllers/MinutasControllers/reunionInfoController.dart';
import 'package:ivra_app/controllers/usuarioPermisoProvider.dart';
import 'package:ivra_app/controllers/usuarioProvider.dart';
import 'package:ivra_app/utils/color_palette.dart';
import 'package:ivra_app/views/login_screen.dart';
import 'package:ivra_app/views/home_screen.dart';
import 'package:provider/provider.dart';
import 'package:ivra_app/views/splash_screen.dart';
import 'package:ivra_app/controllers/RecepcionControllers/videoController.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'controllers/InventarioController/almacenProvider.dart';
import 'controllers/InventarioController/ubicacionProvider.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  //debugPaintSizeEnabled=true;
  if (Platform.isWindows) {
    print('La aplicación se está ejecutando en Windows, Firebase no se inicializará.');
  } else {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
    await Firebase.initializeApp();
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider( create: (_) => UsuarioProvider()),
        ChangeNotifierProvider( create: (_) => VideoProvider()),
        ChangeNotifierProvider( create: (_) => AsistenteProvider()),
        ChangeNotifierProvider( create: (_) => LugarProvider()),
        ChangeNotifierProvider( create: (_) => UsuarioPermisoProvider()),
        ChangeNotifierProvider( create: (_) => AlmacenProvider()),
        ChangeNotifierProvider( create: (_) => UbicacionProvider('ec3a0fe5-17b4-4005-9fab-77c595aa690d')),
        ChangeNotifierProvider( create: (_) => ReunionInfoProvider()),

      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'IVRA APP',
        // Establecer el tema con la fuente predeterminada
        theme: ThemeData(
          fontFamily:
              'Montserrat-Medium', // Nombre de la fuente registrada en Flutter
               primaryColor: ColorPalette.primaryColor,
          useMaterial3: false
        ),
        // Mandar llamar las pantallas
        home: SplashScreenWidget(),
        routes: {
          'login': (_) => LoginScreen(
              key: UniqueKey()
          ),
          'home': (_) => const HomeScreen(
                usuario: 'guest',
                nombre_Completo: 'guest',
                area: 'guest',
                idUsuario: 'guest',
              ),
        }
      ),
    );
  }
}
