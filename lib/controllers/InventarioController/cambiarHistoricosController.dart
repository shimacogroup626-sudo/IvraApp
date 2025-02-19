import 'dart:convert';
import 'dart:ffi';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:ivra_app/models/InventarioModels/cambiarHistoricosConteo3.dart';

import '../../widgets/constants.dart';

const urlApi = url;
class CambiarHistoricosProvider with ChangeNotifier {
  CambiarHistoricosProvider() {}

  Future<bool> postCambiarHistoricos(String folio) async {
    final url = Uri.http(urlApi, '${ivra}api/CambiarHistoricos', {'folio' : folio});
    final resp = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
    if (resp.statusCode == 200 || resp.statusCode == 201) {
      return true;
    }else{
      print(resp.body);
      return false;
    }
  }
  Future<bool> postPublicacionProducto(CambiarHistoricosConteo3 conteo3, int status) async {
    final url = Uri.http(urlApi,ivra+'api/CambiarHistoricos/PublicacionProducto');
    final resp = await http.post(
      url,
      body: jsonEncode({
        'ubicacionID' : conteo3.ubicacionId,
        'productoID' : conteo3.productoId,
        'cantidad' : conteo3.cantidad,
        'ubicacion' : conteo3.ubicacion
      }),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );

    print("object");
    if (resp.statusCode == 200 || resp.statusCode == 201) {
      return true;
    }else{
      print(resp.body);
      return false;
    }
  }
  Future<List<CambiarHistoricosConteo3>> getCambiarHistorico(String folio) async {
    List<CambiarHistoricosConteo3> listCambiarHistorico = [];
    final url1 = Uri.http(urlApi,'api/CambiarHistoricos', {'folio' : folio});
    final resp = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });
    final response = cambiarHistoricosConteo3FromJson(resp.body);
    listCambiarHistorico = response;
    notifyListeners();
    return listCambiarHistorico;
  }
}