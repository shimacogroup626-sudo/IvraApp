import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:ivra_app/models/InventarioModels/almacen.dart';
import 'package:ivra_app/widgets/constants.dart';

const urlapi = url;

class AlmacenProvider with ChangeNotifier {
  String almacenID = "";
  String? Nombre = "";

  List<Almacen> almacenes = [];

  AlmacenProvider() {
    getAlmacenes();
  }

  Future<List<Almacen>> getAlmacenes() async {
    List<Almacen> listAlmacen = [];
    final url1 = Uri.http(urlapi,'api/Almacen');
    final resp = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    final response = almacenFromJson(resp.body);
    almacenes = response;
    notifyListeners();
    //print(almacenes.first.nombre);
    listAlmacen = response;
    return listAlmacen;
  }

  String getNombreAlmacen(String nombre) {
    Almacen almacen = almacenes.firstWhere((e) => e.nombre == nombre);
    return almacen.nombre!;
  }
}
