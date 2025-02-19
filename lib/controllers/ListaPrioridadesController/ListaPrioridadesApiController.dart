
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/ListaPrioridadesModels/listaPrioridades.dart';
import '../../widgets/constants.dart';

const urlapi = url;

class ListaPrioridadesApiController {
  ListaPrioridadesApiController() {}

  Future<List<Prioridad>> getPrioridades() async {
    List<Prioridad> listPrioridades = [];
    final url1 = Uri.http(urlapi, ivra + 'api/ListaPrioridades');
    final response = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    if (response.statusCode == 200) {
      listPrioridades = prioridadFromJson(response.body);
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return listPrioridades;
  }
}
