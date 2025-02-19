//Clase controlador para guias de entrega
//Fabrizio Moreno Mejia
//Fecha de creación: 15/12/2023
//Contacto: fabriziomm2001@gmail.com

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:ivra_app/models/PermisosModels/permiso.dart';
import 'package:ivra_app/models/RastreoPedidosModels/guiasEntregas.dart';
import '../../widgets/constants.dart';

const urlapi = url;
class GuiasEntregaProvider with ChangeNotifier {

  GuiasEntregaProvider() {
  }

  Future<List<GuiaEntrega>> getGuiasEntrega(String id) async {

    List<GuiaEntrega> listGuiaEntregas = [];
    final url1 = Uri.http(urlapi, ivra + 'api/GuiaEntregas/'+ id);
    final response = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    if (response.statusCode == 200) {
      listGuiaEntregas = guiaEntregaFromJson(response.body);
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return listGuiaEntregas;
  }
}