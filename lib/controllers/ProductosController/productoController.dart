//Clase controlador para producto
//Fabrizio Moreno Mejia
//Fecha de creación: 19/01/2023
//Contacto: fabriziomm2001@gmail.com

import  'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:ivra_app/models/PermisosModels/permiso.dart';
import 'package:ivra_app/models/ProductosModels/producto.dart';
import '../../widgets/constants.dart';

const urlapi = url;
class ProductoProvider with ChangeNotifier {

  ProductoProvider() {}

  Future<List<Producto>> getProducto() async {
    List<Producto> listProductos = [];
    final url1 = Uri.http(urlapi, ivra + 'api/Producto');
    final response = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
    'Accept': 'application/json'
    });
    if (response.statusCode == 200) {
      listProductos = productoFromJson(response.body);
    } else {
      print('*Error en la solicitud*getProducto: ${response.statusCode}');
    }
    return listProductos;
  }
}