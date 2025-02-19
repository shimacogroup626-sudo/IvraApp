//Clase controlador para guias de entrega details
//Fabrizio Moreno Mejia
//Fecha de creación: 18/12/2023
//Contacto: fabriziomm2001@gmail.com

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:ivra_app/models/RastreoPedidosModels/guiaEntregaDetails.dart';
import '../../widgets/constants.dart';

const urlapi = url;
class GuiaEntregaDetailsProvider with ChangeNotifier {

  GuiaEntregaDetailsProvider() {
    //getPermisos();
  }

  Future<List<GuiaEntregaDetails>> getGuiasEntregaInfo(String id) async {
    List<GuiaEntregaDetails> listGuiaEntregas = [];
    final url1 = Uri.http(urlapi, ivra + 'api/GuiaEntregaDetails/' + id);
    final response = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    if (response.statusCode == 200) {
      listGuiaEntregas = guiaEntregaDetailsFromJson(response.body);
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return listGuiaEntregas;
  }
}