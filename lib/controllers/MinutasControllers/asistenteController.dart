/*
@autor: Fabrizio Moreno Mejía
@contacto: fabriziomm2001@gmail.com
@fecha creación: 18-10-2023
 */
import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:ivra_app/models/MinutasModels/asistente.dart';
import 'package:ivra_app/models/MinutasModels/asistenteMinuta.dart';

import '../../widgets/constants.dart';
import '../../widgets/customSnackBar.dart';

const urlapi = url;
class AsistenteProvider with ChangeNotifier {
  List<Asistente> asistentes = [];

  AsistenteProvider() {
    getAsistentes();
  }

  Future<List<Asistente>> getAsistentes() async {
    List<Asistente> listAsistentes = [];
    final url1 = Uri.http(urlapi, ivra+'api/Asistente');
    final response = await http.get(url1, headers: {
      'Content-type': 'application/json',
      'Accept': 'application/json'
    }).timeout(const Duration(seconds: 10));
    if (response.statusCode == 200) {
      listAsistentes = asistenteFromJson(response.body.toString());
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return listAsistentes;
  }
  Future<List<Asistente>?> getPersonas() async {
    List<Asistente>? listAsistentes;
    final url1 = Uri.http(urlapi, ivra+'api/Asistente/Personas');
    /*final resp = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });*/

    final response = await http.get(url1, headers: {
      'Content-type': 'application/json',
      'Accept': 'application/json'
    }).timeout(const Duration(seconds: 10));
    if (response.statusCode == 200) {
      listAsistentes = asistenteFromJson(response.body.toString());
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return listAsistentes;

  }

  String getNombreCompleto(String usuario1) {
    Asistente asistente = asistentes.firstWhere((e) => e.nombreCompleto == usuario1);
    return asistente.nombreCompleto;
  }
  Future<bool> postAsistente(Asistente asistente) async {
    final url = Uri.http(urlapi, ivra+'api/Asistente');
    if(asistente.empleadoID== null){
      final resp = await http.post(
        url,
        body: jsonEncode({
        "nombreCompleto": '${asistente.nombreCompleto}',
        "correo": '${asistente.correo}',
        "empleadoID": null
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
    }else{
      if(asistente.empleadoID== ""){
        final resp = await http.post(
          url,
          body: jsonEncode({
            "nombreCompleto": '${asistente.nombreCompleto}',
            "correo": '${asistente.correo}',
            "empleadoID": null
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
      }else{
        final resp = await http.post(
          url,
          body: jsonEncode({
            "nombreCompleto": '${asistente.nombreCompleto}',
            "correo": '${asistente.correo}',
            "empleadoID": '${asistente.empleadoID}'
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
    }
  }
  Future<int> getPersonaId(String nombreCompleto) async {
    int personaID = 0;
    final url1 = Uri.http(urlapi, ivra+'api/Asistente/AsistenteID', {
      'nombreCompleto': '$nombreCompleto'
    });
    final response = await http.get(url1, headers: {
      'Content-type': 'application/json',
      'Accept': 'application/json'
    }).timeout(const Duration(seconds: 10));
    if (response.statusCode == 200) {
      //print(response.body.toString());
      personaID = int.parse(response.body.toString());
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return personaID;
  }
  Future<List<AsistenteMinuta>> getAsistentesMinuta(int reunionID) async {
    List<AsistenteMinuta> asistentesMinuta = [];
    final url1 = Uri.http(urlapi, ivra+'api/AsistenteMinuta/AsistentesMinuta', {
      'reunionID': '$reunionID'
    });
    final response = await http.get(url1, headers: {
      'Content-type': 'application/json',
      'Accept': 'application/json'
    }).timeout(const Duration(seconds: 10));
    if (response.statusCode == 200) {
      //print(response.body.toString());
      asistentesMinuta = asistenteMinutaFromJson(response.body.toString());
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return asistentesMinuta;
  }
}
