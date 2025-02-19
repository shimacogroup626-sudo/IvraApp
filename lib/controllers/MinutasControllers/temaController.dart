import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:ivra_app/models/MinutasModels/tema.dart';

import '../../widgets/constants.dart';
import '../../widgets/customSnackBar.dart';

const urlapi = url;
class TemaProvider with ChangeNotifier {

  List<Tema> temas = [];

  TemaProvider() {
    getTemas();
  }

  getTemas() async {
    final url1 = Uri.http(urlapi, ivra + 'api/Minuta_Tema');
    final resp = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    final response = temaFromJson(resp.body);
    temas = response;
    notifyListeners();
    return temas;
  }

  Future<bool> postTema(Tema tema) async {
    final url = Uri.http(urlapi, ivra+'api/Minuta_Tema');

    final resp = await http.post(
      url,
      body: jsonEncode({
        "tema": '${tema.tema}',
        "tiempoEstimado": '${tema.tiempoEstimado}',
        "reunionID": '${tema.reunionID}'
      }),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
   if (resp.statusCode == 200 || resp.statusCode == 201) {
      return true;
    }else{
    print(resp.statusCode);
    return false;
    }
  }
  Future<List<Tema>> getTemasMinuta(int reunionID) async {
    List<Tema> temasMinuta = [];
    final url1 = Uri.http(urlapi, ivra+'api/Minuta_Tema/TemasMinuta', {
      'reunionID': '$reunionID'
    });
    final response = await http.get(url1, headers: {
      'Content-type': 'application/json',
      'Accept': 'application/json'
    }).timeout(const Duration(seconds: 10));
    if (response.statusCode == 200) {
      //print(response.body.toString());
      temasMinuta = temaFromJson(response.body.toString());
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return temasMinuta;
  }
}