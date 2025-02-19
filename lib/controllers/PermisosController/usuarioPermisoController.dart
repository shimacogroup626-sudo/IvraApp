//Clase controlador para UsuarioPermiso
//Fabrizio Moreno Mejia
//Fecha de creación: 12/12/2023
//Contacto: fabriziomm2001@gmail.com
import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:ivra_app/models/PermisosModels/usuarioPermiso.dart';
import '../../widgets/constants.dart';

const urlapi = url;
class usuarioPermisoProvider with ChangeNotifier {
  List<UsuarioPermiso> usuarioPermisos = [];

  usuarioPermisoProvider() {
    getusuarioPermisos();
  }

  getusuarioPermisos() async {
    final url1 = Uri.http(urlapi, ivra + 'api/UsuarioPermisos');
    final resp = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    final response = usuarioPermisoFromJson(resp.body);
    usuarioPermisos = response;
    notifyListeners();
    return usuarioPermisos;
  }
  Future<bool> postUsuarioPermiso (UsuarioPermiso usuarioPermiso, int modo) async {
    final url = Uri.http(urlapi, ivra + 'api/UsuarioPermisos/Admin',{
      "modo": '${modo}'
    });
    final resp = await http.post(
      url,
      body: jsonEncode({
        "idUsuario": '${usuarioPermiso.IDUsuario}',
        "idPermiso": '${usuarioPermiso.IDPermiso}',
        "idUsuario_Permiso" : null
      }),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
    if (resp.statusCode == 200 || resp.statusCode == 201) {
      return true;
    } else {
      print(resp.statusCode);
      return false;
    }
  }
  Future<List<UsuarioPermiso>> getUsuarioID(String userID) async {
    List<UsuarioPermiso> usuarioPermisos = [];

    final url1 = Uri.http(urlapi, ivra + 'api/UsuarioPermisos/' +userID);
    final response = await http.get(url1, headers: {
      'Content-type': 'application/json',
      'Accept': 'application/json'
    }).timeout(const Duration(seconds: 10));
    if (response.statusCode == 200) {
      usuarioPermisos = usuarioPermisoFromJson(response.body);
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return usuarioPermisos;
  }
}