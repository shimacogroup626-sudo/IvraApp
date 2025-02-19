import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../models/MinutasModels/acuerdo.dart';
import '../../widgets/constants.dart';
import '../../widgets/customSnackBar.dart';

const urlapi = url;
class AcuerdoProvider with ChangeNotifier {
  List<Acuerdo> acuerdos = [];
  AcuerdoProvider() {
    getAcuerdo();
  }

  getAcuerdo() async {
    final url1 = Uri.http(urlapi, ivra + 'api/Acuerdo');
    final resp = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });
    final response = acuerdoFromJson(resp.body);
    acuerdos = response;
    notifyListeners();
    return acuerdos;
  }
  Future<bool> postAcuerdo(Acuerdo acuerdo) async {
    final url = Uri.http(urlapi, ivra+'api/Acuerdo');

    final resp = await http.post(
      url,
      body: jsonEncode({
        "acuerdo": '${acuerdo.acuerdo}',
        "fechaCompromiso": '${acuerdo.fechaCompromiso}',
        "personaID": '${acuerdo.personaID}',
        "reunionID": '${acuerdo.reunionID}'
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
      print(resp.statusCode);
      return false;
    }
  }
  Future<List<Acuerdo>> getAcuerdosMinuta(int reunionID) async {
    List<Acuerdo> acuerdosMinuta = [];
    final url1 = Uri.http(urlapi, ivra+'api/Acuerdo/AcuerdoMinuta', {
      'reunionID': '$reunionID'
    });
    final response = await http.get(url1, headers: {
      'Content-type': 'application/json',
      'Accept': 'application/json'
    }).timeout(const Duration(seconds: 10));
    if (response.statusCode == 200) {
      //print(response.body.toString());
      acuerdosMinuta = acuerdoFromJson(response.body.toString());
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return acuerdosMinuta;
  }
}