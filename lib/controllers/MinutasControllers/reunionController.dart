import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../models/MinutasModels/reunion.dart';
import '../../widgets/constants.dart';
import '../../widgets/customSnackBar.dart';

const urlapi = url;
class ReunionProvider with ChangeNotifier {

  List<Reunion> reuniones = [];

  ReunionProvider() {
    getReunion();
  }

  getReunion() async {
    final url1 = Uri.http(urlapi, ivra + 'api/Minuta_Reunion');
    final resp = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    final response = reunionFromJson(resp.body);
    reuniones = response;
    notifyListeners();
    return reuniones;
  }
  Future<bool> postReunion(Reunion reunion, BuildContext context) async {
    final url = Uri.http(urlapi, ivra+'api/Minuta_Reunion');
    if(reunion.proximaFecha == ""){
      final resp = await http.post(
        url,
        body: jsonEncode({
          "horaInicio": '${reunion.horaInicio}',
          "horaFin": '${reunion.horaFin}',
          "fecha": '${reunion.fecha}',
          "proximaFecha": null,
          "lugarID": '${reunion.lugarID}',
          "empleadoID": '${reunion.empleadoID}'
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
    }else{
      final resp = await http.post(
        url,
        body: jsonEncode({
          "horaInicio": '${reunion.horaInicio}',
          "horaFin": '${reunion.horaFin}',
          "fecha": '${reunion.fecha}',
          "proximaFecha": '${reunion.proximaFecha}',
          "lugarID": '${reunion.lugarID}',
          "empleadoID": '${reunion.empleadoID}'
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




  Future<int> getReunionID() async {
    int reunionID;
    final url1 = Uri.http(urlapi, ivra + 'api/Minuta_Reunion/ReunionID');
    final response = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    if (response.statusCode == 200) {
      //print(response.body.toString());
      reunionID = int.parse(response.body.toString());
      return reunionID;
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return 0;
  }
}