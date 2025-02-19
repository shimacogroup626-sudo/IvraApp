import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../models/MinutasModels/ReunionPersona.dart';
import '../../widgets/constants.dart';
import '../../widgets/customSnackBar.dart';

const urlapi = url;
class ReunionPersonaProvider with ChangeNotifier {

  List<ReunionPersona> reunionPersonas = [];

  ReunionPersonaProvider() {
    getReunionPersona();
  }

  getReunionPersona() async {
    final url1 = Uri.http(urlapi, ivra + 'api/Minuta_ReunionPersona');
    final resp = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    final response = reunionPersonaFromJson(resp.body);
    reunionPersonas = response;
    notifyListeners();
    return reunionPersonas;
  }
  Future<bool> postReunionPersona(ReunionPersona reunionPersona) async {
    final url = Uri.http(urlapi, ivra+'api/Minuta_ReunionPersona');

    final resp = await http.post(
      url,
      body: jsonEncode({
        "reunionID": '${reunionPersona.reunionID}',
        "personaID": '${reunionPersona.personaID.toString().toUpperCase()}',
        "asistencia": reunionPersona.asistencia
      }),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
    if (resp.statusCode == 200 || resp.statusCode == 201) {
      /*WidgetsBinding.instance.addPostFrameCallback((_) {
        CustomSnackBar.showSuccessSnackBar(context, 'Agregado con éxito !!');
      });*/
      return true;
    }else{
      print(resp.body);
      return false;
    }
  }
}