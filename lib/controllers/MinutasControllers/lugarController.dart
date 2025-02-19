import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:ivra_app/models/MinutasModels/lugar.dart';

import '../../widgets/constants.dart';

const urlapi = url;
class LugarProvider with ChangeNotifier {
  bool estado = false;
  String lugar = "";
  int lugarID = 0;

  List<Lugar> lugares = [];

  LugarProvider() {
    getLugares();
  }

  getLugares() async {
    final url1 = Uri.http(urlapi, ivra + 'api/Lugar');
    final resp = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    final response = lugarFromJson(resp.body);
    lugares = response;
    notifyListeners();
    //print(lugares.first.lugar);
    return lugares;
  }


  Future<bool> postAcuerdo(Lugar lugar) async {
    final url = Uri.http(urlapi, ivra+'api/Lugar', {'lugar' : lugar.lugar});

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
  Future<int> getLugarID() async {
    int lugarID;
    final url1 = Uri.http(urlapi, ivra + 'api/Lugar/LugarID');
    final response = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    if (response.statusCode == 200) {
      lugarID = int.parse(response.body.toString());
      return lugarID;
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return 0;
  }
}