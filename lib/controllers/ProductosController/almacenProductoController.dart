//Clase controlador para producto
//Fabrizio Moreno Mejia
//Fecha de creación: 19/01/2023
//Contacto: fabriziomm2001@gmail.com

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../../models/ProductosModels/almacenProducto.dart';
import '../../widgets/constants.dart';

const urlapi = url;
class AlmacenProductoProvider with ChangeNotifier {

  AlmacenProductoProvider() {}

  Future<List<AlmacenProducto>> getAlmacenamientoProducto(String productoID) async {
    List<AlmacenProducto> listAlmacenProducto = [];
    final url1 = Uri.http(urlapi, ivra + 'api/AlmacenProducto', {'producto' : productoID});
    final response = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    if (response.statusCode == 200) {
      listAlmacenProducto = almacenProductoFromJson(response.body);
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return listAlmacenProducto;
  }
}