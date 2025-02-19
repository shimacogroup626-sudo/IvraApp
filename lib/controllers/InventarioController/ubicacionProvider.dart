import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:ivra_app/models/InventarioModels/ubicacion.dart';
import 'package:ivra_app/widgets/constants.dart';
import 'package:ivra_app/widgets/customSnackBar.dart';

const urlapi = url;

class UbicacionProvider with ChangeNotifier {
  String almacenID = "";
  String nombre = "";

  List<Ubicacion> ubicaciones = [];

  UbicacionProvider(String almacenID) {
    this.almacenID = almacenID;
    getUbicaciones();
  }

  Future<List<Ubicacion>> getUbicaciones() async {
    List<Ubicacion> listUbicaciones = [];
    final url1 = Uri.http(urlapi, 'api/Ubicacion', {'almacenId': almacenID});
    final resp = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    final response = ubicacionFromJson(resp.body);
    ubicaciones = response;
    listUbicaciones = response;
    notifyListeners();
    //print(ubicaciones.first.nombre);
    return listUbicaciones;
  }
}
