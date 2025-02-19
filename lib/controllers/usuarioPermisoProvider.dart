import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:ivra_app/models/UsuarioPermiso.dart';

import '../widgets/constants.dart';

const urlapi = url;
const waitTime1 = waitTime;
class UsuarioPermisoProvider with ChangeNotifier {
  String idUsuario_Permiso = "";
  String idPermiso = "";
  String idUsuario = "";

  List<UsuarioPermiso> usuarioPermisos = [];


  UsuarioPermisoProvider() {}

  Future <List<UsuarioPermiso>> getUsuarioPermisos(String idUsuario) async {
    List<UsuarioPermiso> listUsuarioPermisos = [];
    print("Obteniendo permisos");
    final url1 = Uri.http(urlapi, ivra+'api/UsuarioPermiso/Permisos',{
      'idUsuario' : '$idUsuario'
    });

    const int maxAttempts = 3;
    int attempts = 0;

    while (attempts < maxAttempts) {
      try {
        final resp = await http.get(url1, headers: {
          'Content-type': 'application/json',
          'Accept': 'application/json'
        });
        if (resp.statusCode == 200) {
          listUsuarioPermisos = usuarioPermisoFromJson(resp.body.toString());
          return listUsuarioPermisos;
        } else {
          attempts++;
          if (attempts >= maxAttempts) {
            print('Error en la solicitud: ${resp.statusCode}');
            return listUsuarioPermisos;
          }
        }
      } catch (e) {
        print('Error al enviar la solicitud: $e');
        attempts++;
        if (attempts >= maxAttempts) {
          return listUsuarioPermisos;
        }
      }
      await Future.delayed(const Duration(seconds: waitTime1));
    }
    return listUsuarioPermisos;
  }
}