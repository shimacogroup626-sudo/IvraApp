

import 'package:flutter/material.dart';
import 'package:ivra_app/models/ProductosModels/color_producto_model.dart';
import 'package:http/http.dart' as http;

import '../../widgets/constants.dart';

const urlapi = url;

class ColorProductoProvider with ChangeNotifier {
  ColorProductoProvider(){}

  Future<List<ColorProducto>> getColorProducto() async {
    List<ColorProducto> listColorProducto = [];

    final url1 = Uri.http(urlapi, ivra + 'api/ColorProducto');
    final response = await http.get(  url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    if (response.statusCode == 200){
      listColorProducto = colorProductoFromJson(response.body);
    } else {
      print("Error en la solicitu color producto*: ${response.statusCode}");
    }
    return listColorProducto;
  }
}