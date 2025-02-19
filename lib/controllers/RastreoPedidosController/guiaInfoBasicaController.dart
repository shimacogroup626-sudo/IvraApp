//Clase controlador para info basica de guia
//Fabrizio Moreno Mejia
//Fecha de creación: 18/12/2023
//Contacto: fabriziomm2001@gmail.com

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:ivra_app/models/RastreoPedidosModels/guiaInfoBasica.dart';
import '../../widgets/constants.dart';

const urlapi = url;
class GuiaInfoBasicaProvider with ChangeNotifier {

  GuiaInfoBasicaProvider() {
    //getPermisos();
  }

  Future<List<GuiaInfoBasica>> getGuiasInfoBasica(String id) async {
    List<GuiaInfoBasica> listGuiaEntregas = [];
    final url1 = Uri.http(urlapi, ivra + 'api/GuiaInfoBasica/' + id);
    final response = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    if (response.statusCode == 200) {
      listGuiaEntregas = guiaInfoBasicaFromJson(response.body);
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return listGuiaEntregas;
  }
}