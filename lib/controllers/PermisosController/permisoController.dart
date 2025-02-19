//Clase controlador para permiso
//Fabrizio Moreno Mejia
//Fecha de creación: 12/12/2023
//Contacto: fabriziomm2001@gmail.com

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:ivra_app/models/PermisosModels/permiso.dart';
import '../../widgets/constants.dart';

const urlapi = url;
class PermisoProvider with ChangeNotifier {
  List<Permiso> permisos = [];

  PermisoProvider() {
    getPermisos();
  }

  Future<List<Permiso>> getPermisos() async {

    List<Permiso> listPermisos = [];
    final url1 = Uri.http(urlapi, ivra + 'api/Permisos');
    final response = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    if (response.statusCode == 200) {
      listPermisos = permisoFromJson(response.body);
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return listPermisos;
  }
}