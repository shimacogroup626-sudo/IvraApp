import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:ivra_app/widgets/constants.dart';

const urlapi = url;

class ConteoController with ChangeNotifier {
  ConteoController() {}

  Future<bool> guardarConteo(
      String idConteo,
      String idContenedor,
      double cantidad,
      String provision,
      String unidad,
      ) async {
    final url1 = Uri.http(urlapi, ivra + 'api/ContenedorConteo/Save');
    final String apiUrl = "http://" + urlapi + ivra + 'api/ContenedorConteo/Save';

    Map<String, dynamic> contenedorData = {
      "idContenedor": idContenedor,
      "cantidad": cantidad,
      "provision": provision,
      "unidad": unidad,
    };

    final response = await http.post(
      Uri.parse(apiUrl),
      headers: <String, String>{
        'accept': '*/*',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(contenedorData),
    );

    if (response.statusCode == 200) {
      print('Contenedor guardado exitosamente');
      return true;
    } else {
      print('Error al guardar el contenedor: ${response.statusCode}');
      return false;
    }
  }
}
