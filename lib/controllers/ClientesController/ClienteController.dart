//Clase controlador para cliente
//Fabrizio Moreno Mejia
//Fecha de creación: 22/01/2023
//Contacto: fabriziomm2001@gmail.com

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:ivra_app/models/ClientesModels/Cliente.dart';
import '../../widgets/constants.dart';

const urlapi = url;
class ClienteProvider with ChangeNotifier {

  ClienteProvider() {}

  Future<List<Cliente>> getClientes(String usuarioID) async {
    List<Cliente> listProductos = [];
    final url1 = Uri.http(urlapi, ivra + 'api/Cliente', {'usuarioID' : usuarioID});
    final response = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    if (response.statusCode == 200) {
      listProductos = clienteFromJson(response.body);
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return listProductos;
  }
}