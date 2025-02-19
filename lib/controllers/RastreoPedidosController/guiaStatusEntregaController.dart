//Clase controlador para status entrega de guia
//Fabrizio Moreno Mejia
//Fecha de creación: 20/12/2023
//Contacto: fabriziomm2001@gmail.com

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:ivra_app/models/RastreoPedidosModels/guiaStatusEntrega.dart';
import '../../widgets/constants.dart';

const urlapi = url;
class GuiaStatusEntregaProvider with ChangeNotifier {

  GuiaStatusEntregaProvider() {
    //getPermisos();
  }

  Future<List<GuiaStatusEntrega>> getGuiaStatusEntrega(String id) async {
    List<GuiaStatusEntrega> listGuiaEntregas = [];
    final url1 = Uri.http(urlapi, ivra + 'api/GuiaStatusEntrega/' + id);
    final response = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    if (response.statusCode == 200) {
      listGuiaEntregas = guiaStatusEntregaFromJson(response.body);
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return listGuiaEntregas;
  }
}