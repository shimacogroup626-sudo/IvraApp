/*
@author: Esmeralda Velazquez
@contact: velazquezesmeraldard@gmail.com
@co-author: Fabrizio Moreno Mejía
@contact: fabriziomm2001@gmail.com

// FIXME: Tercera Ley de Newton: "La unica forma que conocen los humanos de avanzar
    es dejar algo atrás."
    los tqm...Att: Esmeralda
 */
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:ivra_app/models/UsuarioPermiso.dart';
import 'package:ivra_app/controllers/usuarioPermisoProvider.dart';
import 'package:ivra_app/utils/color_palette.dart';
import 'package:ivra_app/utils/icon_library.dart';
import 'package:ivra_app/views/Clientes/clientes_screen.dart';
import 'package:ivra_app/views/Minutas/minuta_menu_screen.dart';
import 'package:ivra_app/views/PantallaDePrioridades/lista_de_prioridades_screen.dart';
import 'package:ivra_app/views/Productos/producto_screen.dart';
import 'package:ivra_app/views/RastreoPedidos/menu_rastreo_pedidos.dart';
import 'package:ivra_app/views/Recepcion/recepcion_menu_screen.dart';
import 'package:ivra_app/views/Recepcion/recepcion_screen.dart';
import 'package:ivra_app/views/Ventas/ventas_screen.dart';
import 'package:ivra_app/widgets/ElevatedButton.dart';
import 'package:ivra_app/widgets/button_decoration.dart';
import 'package:ivra_app/widgets/customAlertDialog.dart';
import 'package:ivra_app/widgets/outlinedButton.dart';
import 'package:ivra_app/widgets/shared_preferences_helper.dart';
import 'package:ivra_app/views/Administracion/administracionModulo_screen.dart';
import 'package:provider/provider.dart';
import 'package:ivra_app/utils/texts.dart';
import '../controllers/usuarioProvider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:ivra_app/widgets/handleException.dart';
import 'package:ivra_app/widgets/customNoData.dart';
import 'package:ivra_app/views/Inventarios/menuZebraInventario.dart';
import 'package:ivra_app/views/RecepcionMateriales/recepcion_materiales_menu.dart';

class HomeScreen extends StatefulWidget {
  final String usuario;
  final String nombre_Completo;
  final String area;
  final String idUsuario;

  const HomeScreen(
      {Key? key,
      required this.usuario,
      required this.nombre_Completo,
      required this.area,
      required this.idUsuario})
      : super(key: key);

  _HomeScreen createState() => _HomeScreen();
}

class _HomeScreen extends State<HomeScreen> {
  List<UsuarioPermiso> listUsuarioPermisos = [];
  bool _isLoading = true;
  @override
  void initState() {
    _getPermisos(context, widget.idUsuario);
    const timeLimit = Duration(seconds: 10);
    Timer(timeLimit, () {
      if(listUsuarioPermisos.isEmpty){
        setState(() {
          _isLoading = false;
        });
      }else{
        _isLoading = false;
      }
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    String idUsuario = widget.idUsuario;
    String nombre_Completo = widget.nombre_Completo;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: ColorPalette.primaryColor,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(10))
        ),
        title: Text('${Texts.hello}, $nombre_Completo', style: const TextStyle(color: ColorPalette.backgroundColor),),
        actions: [
          IconButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (BuildContext context) {
                  return alertExit(context);
                },
              );
            },
            icon: const Icon(Icons.logout, color: ColorPalette.backgroundColor,),
          ),
        ],
      ),
      body: RefreshIndicator(onRefresh: (() async {
        await _getPermisos(context, idUsuario);
        setState(() {});
      }), color: ColorPalette.primaryColor, child: SingleChildScrollView(
        child: FutureBuilder<List<UsuarioPermiso>>(
          future: _getDatos(context, idUsuario),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: _buildLoadingIndicator(10));
            } else {
              final usuarioPermisos = snapshot.data ?? [];
              if (usuarioPermisos.isNotEmpty) {
                return menuTipoUsuario(context, usuarioPermisos);
              } else {
                if(_isLoading){
                  return Center(child: _buildLoadingIndicator(10));
                }else{
                  return Center(child: NoDataWidget());
                }
              }
            }
          },
        ),
      ),)
    );
  }

  Widget _buildLoadingIndicator(int n) {
    List<Widget> buttonList = List.generate(n, (index) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          enabled: true,
          child: Container(
            height: 80,
            margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      );
    });
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.max,
        children: buttonList,
      ),
    );
  }

  CustomAlertDialog alertExit(BuildContext context) {
    return CustomAlertDialog(
      title: Texts.signOff,
      content: const Text(Texts.alertSignOff),
      actions: [
        OutlinedButtonIVRA(
          text: Texts.cancel,
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        ElevatedButtonIVRA(
          text: Texts.exit,
          onPressed: () {
            cerrarSesion(context);
          },
        ),
      ],
    );
  }

  Future<List<UsuarioPermiso>> _getDatos(
      BuildContext context, String idUser) async {
    try {
      return listUsuarioPermisos;
    } catch (e) {
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
      print('Error al obtener permisos: $e');
      return [];
    }
  }
  Future<void> _getPermisos(
      BuildContext context, String idUser) async {
    try {
      final usuarioPermisoProvider = Provider.of<UsuarioPermisoProvider>(context, listen: false);
      listUsuarioPermisos = await usuarioPermisoProvider.getUsuarioPermisos(idUser);
      setState(() {});
    } catch (e) {
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
      print('Error al obtener permisos: $e');
    }
  }

  Widget menuTipoUsuario(
      BuildContext context, List<UsuarioPermiso> usuarioPermisos) {
    List<Widget> widgetColumButtons = [];
    for (var index in usuarioPermisos) {
      print("Id permiso: " + index.idPermiso);
      switch (index.idPermiso.toUpperCase()) {
        case "1DD1275B-96AB-4C06-AD88-764848BEA82E":
          print("ADMIN");
          widgetColumButtons.add(
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 16, 8, 0),
              child: botonAdmin(context),
            ),
          );
          break;
        case "4307FA8F-1B95-4872-A530-A53DCBCBA4E8":
          print("RECEPCION");
          widgetColumButtons.add(
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 16, 8, 0),
              child: botonRecepcion(context),
            ),
          );
          break;
        case "C748CE03-58C8-451E-880E-960698FD08BD":
          print("MINUTAS");
          widgetColumButtons.add(
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 16, 8, 0),
              child: botonMinutas(context),
            ),
          );
          break;
        /*case "B48F8EC0-6104-4C92-9336-01A90CEE1193":
          print("INVENTARIOS");
          widgetColumButtons.add(
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 16, 8, 0),
              child: botonInventarios(context),
            ),
          );
          break;*/
        case "B48F8EC0-6104-4C92-9336-01A90CEE1193":
          print("INVENTATIOS ZEBRA");
          widgetColumButtons.add(
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 16, 8, 0),
              child: botonInventariosZebra(context),
            ),
          );
          break;
        case "8F2E79AD-899C-4F5D-8568-92932F55D391":
          print("RECEPCION DE MATERIALES");
          //temporal
          widgetColumButtons.add(
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 16, 8, 0),
              child: botonRecepcionMaterial(context,usuarioPermisos),
            ),
          );
          break;
        case "9649EC8C-7192-473B-937D-D2AF758110F1":
          print("Rastreo de pedidos");
          //temporal
          widgetColumButtons.add(
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 16, 8, 0),
              child: botonRastreoPedidos(context,usuarioPermisos),
            ),
          );
          break;
        case "1485ED60-CFA1-4014-AE30-65547C99BA9A":
          print("Producto");
          //temporal
          widgetColumButtons.add(
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 16, 8, 0),
              child: botonProductos(context),
            ),
          );
          break;
        case "661A1222-7735-484C-ACAA-735C23DA63C7":
          print("Clientes");
          //temporal
          widgetColumButtons.add(
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 16, 8, 0),
              child: botonClientes(context),
            ),
          );
          break;
        case "1AFA8A7B-1301-4075-812F-5EA10A843837":
          print("Ventas");
          //temporal
          widgetColumButtons.add(
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 16, 8, 0),
              child: botonVentas(context),
            ),
          );
          break;
          case "812B0931-1986-4F4A-A439-FBD2357B8B8F":
          print("Lista de prioridades");
          //temporal
          widgetColumButtons.add(
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 16, 8, 0),
              child: botonListaDePrioridades(context),
            ),
          );
          break;
      }
    }
    widgetColumButtons.add(const SizedBox(height: 5,));
    return Column(
      children: widgetColumButtons,
    );
  }

  ElevatedButton botonAdmin(BuildContext context) {
    return elevatedButtonWithIcon(
      Icons.supervisor_account,
      Texts.adminButton,
      Texts.adminDescription,
      () {
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => const AdministracionModuloScreen()),
        );
      },
      ColorPalette.primaryColor,
    );
  }
  ElevatedButton botonClientes(BuildContext context) {
    return elevatedButtonWithIcon(
      IconLibrary.iconGroups,
      "Mis clientes",
      "Lista de clientes por vendedor",
          () {
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => const ClienteScreen()),
        );
      },
      ColorPalette.peachColor,
    );
  }
  ElevatedButton botonRecepcion(BuildContext context) {
    return elevatedButtonWithIcon(
      Icons.table_view,
      Texts.receptionButton,
      Texts.receptionDescription,
      () {
        if (MediaQuery.of(context).orientation == Orientation.landscape) {
          // Si la orientación es horizontal (considerado una tableta o televisión),
          // navegar a la nueva pantalla
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => MenuRecepcionScreen()),
          );
        } else {
          // Si no es una tableta o televisión, mostrar un mensaje o realizar otra acción
          showDialog(
            context: context,
            builder: (context) => CustomAlertDialog(
              title: Texts.alertScreen,
              content: const Text(Texts.alertScreenDescription),
              actions: [
                ElevatedButtonIVRA(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  text: Texts.close,
                ),
              ],
            ),
          );
        }
      },
      ColorPalette.accentColor,
    );
  }
  ElevatedButton botonMinutas(BuildContext context) {
    return elevatedButtonWithIcon(
      Icons.receipt_long,
      Texts.minutesButton,
      Texts.minutesDescription,
      () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => MinutaMenuScreen()),
        );
      },
      ColorPalette.yellowObsColor,
    );
  }
  /*ElevatedButton botonInventarios(BuildContext context) {
    return elevatedButtonWithIcon(
      Icons.paste_outlined,
      Texts.inventoryButton,
      Texts.inventarioDescription,
      () {
        if (MediaQuery.of(context).orientation == Orientation.landscape) {
          // Si la orientación es horizontal (considerado una tableta o televisión),
          // navegar a la nueva pantalla
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => MenuInventory()),
          );
        } else {
          // Si no es una tableta o televisión, mostrar un mensaje o realizar otra acción
          showDialog(
            context: context,
            builder: (context) => CustomAlertDialog(
              title: Texts.alertScreen,
              content: const Text(Texts.alertScreenDescription),
              actions: [
                ElevatedButtonIVRA(
                  onPressed: () {
                    Navigator.pop(context);
                    /*
                    try {
                      throw Exception('Este es un error de prueba para Crashlytics.');
                    } catch (e, stackTrace) {
                      FirebaseCrashlytics.instance.recordError(e, stackTrace);
                    }
                     */
                  },
                  text: Texts.close,
                ),
              ],
            ),
          );
        }
      },
      ColorPalette.greenMenuColor,
    );
  }*/
  ElevatedButton botonInventariosZebra(BuildContext context) {
    return elevatedButtonWithIcon(
      Icons.paste_outlined,
      'Inventario',
      Texts.inventarioDescription,
      () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => MenuZebraInventario()),
        );
      },
      ColorPalette.greenMenuColor,
    );
  }
  ElevatedButton botonRecepcionMaterial(BuildContext context,List<dynamic>usuarioPermisos) {
    return elevatedButtonWithIcon(
      Icons.task_outlined,
      'Recepción de Materiales',
      'Recepción y Registro de Mercancía por Contenedor',
      () {
        if (MediaQuery.of(context).orientation == Orientation.landscape) {
          // Si la orientación es horizontal (considerado una tableta o televisión),
          // navegar a la nueva pantalla
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => MenuMaterialsReception(usuarioPermisos:usuarioPermisos,)),
          );
        } else {
          // Si no es una tableta o televisión, mostrar un mensaje o realizar otra acción
          showDialog(
            context: context,
            builder: (context) => CustomAlertDialog(
              title: Texts.alertScreen,
              content: const Text(Texts.alertScreenDescription),
              actions: [
                ElevatedButtonIVRA(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  text: Texts.close,
                ),
              ],
            ),
          );
        }
      },
      ColorPalette.purpleColor,
    );
  }
  ElevatedButton botonRastreoPedidos(BuildContext context,List<dynamic>usuarioPermisos) {
    return elevatedButtonWithIcon(
      Icons.local_shipping_outlined,
      'Rastreo de pedidos',
      'Lista de pedidos de entregar',
          () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => MenuRastreoScreen()),
            );
          },
      ColorPalette.textColor,
    );
  }
  ElevatedButton botonProductos(BuildContext context) {
    return elevatedButtonWithIcon(
      Icons.inventory_2_rounded,
      "Productos",
      "Consulta si hay existencia de producto",
          () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ProductoScreen()),
        );
      },
      ColorPalette.blueColor,
    );
  }
  ElevatedButton botonVentas(BuildContext context) {
    return elevatedButtonWithIcon(
      IconLibrary.iconPointSale,
      "Ventas",
      "Consulta y realiza pedidos",
          () {
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => const VentasScreen()),
        );
      },
      ColorPalette.coolGrayColor,
    );
  }
    ElevatedButton botonListaDePrioridades(BuildContext context) {
      return elevatedButtonWithIcon(
        Icons.list_alt,
        "Lista De Prioridades",
        "Muestra los pedidos disponibles para su surtido",
            () {
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => const ListaPrioridadesScreen()),
          );
        },
        Colors.pinkAccent,
      );
    }

  void cerrarSesion(BuildContext context) {
    UsuarioProvider usuarioProv = UsuarioProvider();
    usuarioProv.borrarUsuario();
    Navigator.pushReplacementNamed(context, 'login');
    EstadoLogin.eliminarEstado();
  }
}
