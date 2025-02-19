import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:ivra_app/models/InventarioModels/codGeneral.dart';
import 'package:ivra_app/widgets/constants.dart';

const urlapi = url;

class CodigoProductoProvider with ChangeNotifier {
  String codigo = "";
  String productoID = "";

  List<Codigo> codigoEncontrado = [];

  CodigoProductoProvider(String codigo,String productoID) {
    this.codigo = codigo;
    this.productoID = productoID;
    getCodigoProducto();
  }

  getCodigoProducto() async {
    try {
      final url1 = Uri.http(urlapi, 'api/CodigoProducto', {'codigo': codigo, 'ProductoID': productoID});
      final resp = await http.get(url1, headers: {
        "Access-Control-Allow-Origin": "*",
        "Access-Control-Allow-Credentials": "true",
        'Content-type': 'application/json',
        'Accept': 'application/json'
      });
      final response = codigoProductoFromJson(resp.body);
      codigoEncontrado = response;
      notifyListeners();
      return codigoEncontrado;
    } catch (e) {
      return [];
    }
  }
}
