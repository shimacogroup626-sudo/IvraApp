import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:ivra_app/models/InventarioModels/ubicacionProducto.dart';
import 'package:ivra_app/widgets/constants.dart';

const urlapi = url;

class UbicacionProductoProvider with ChangeNotifier {

  UbicacionProductoProvider() {}

  Future<List<UbicacionProducto>> getUbicacionProductos(String productoId) async {
    List<UbicacionProducto> listUbicacionProductos = [];
    final url1 = Uri.http(urlapi,'api/UbicacionProducto', {'productoId': productoId});
    final resp = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    final response = ubicacionProductoFromJson(resp.body);
    notifyListeners();
    //print(response.first.nombre);
    listUbicacionProductos = response;
    return listUbicacionProductos;
  }
  Future<bool> setControlUbicacionProductos(String folio) async {
    final url1 = Uri.http(urlapi,'api/UbicacionProducto/UbicacionProductoControl', {'folio': folio});
    final resp = await http.post(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });
    if (resp.statusCode == 200 || resp.statusCode == 201) {
      return true;
    }else{
      print(resp.body);
      return false;
    }
  }
  Future<bool> setStatusUbicacionProductos(String folio) async {
    final url1 = Uri.http(urlapi,'api/UbicacionProducto/UbicacionProductoStatus', {'folio': folio});
    final resp = await http.post(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    if (resp.statusCode == 200 || resp.statusCode == 201) {
      return true;
    }else{
      print(resp.body);
      return false;
    }
  }
}