//Clase controlador para areas
//Fabrizio Moreno Mejia
//Fecha de creación: 17/12/2023
//Contacto: fabriziomm2001@gmail.com

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:ivra_app/models/AreaModels/area.dart';
import '../../widgets/constants.dart';

const urlapi = url;
class AreaProvider with ChangeNotifier {
  List<Area> permisos = [];

  AreaProvider() {}

  Future<List<Area>> getAreas() async {

    List<Area> listAreas = [];
    final url1 = Uri.http(urlapi, ivra + 'api/Area');


    final response = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    if (response.statusCode == 200) {
      listAreas = areaFromJson(response.body);
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return listAreas;
  }
}