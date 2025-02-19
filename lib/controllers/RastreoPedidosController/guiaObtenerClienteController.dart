//Clase controlador para guia obtener cliente
//Fabrizio Moreno Mejia
//Fecha de creación: 20/12/2023
//Contacto: fabriziomm2001@gmail.com

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:ivra_app/models/RastreoPedidosModels/guiaObtenerCliente.dart';
import '../../widgets/constants.dart';

const urlapi = url;
class GuiaObtenerClienteProvider with ChangeNotifier {

  GuiaObtenerClienteProvider() {
    //getPermisos();
  }

  Future<List<GuiaObtenerCliente>> getGuiaObtenerCliente(String id) async {
    List<GuiaObtenerCliente> listGuiaEntregas = [];
    final url1 = Uri.http(urlapi, ivra + 'api/GuiaObtenerCliente/' + id);
    final response = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    if (response.statusCode == 200) {
      listGuiaEntregas = guiaObtenerClienteFromJson(response.body);
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return listGuiaEntregas;
  }
}