import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:ivra_app/widgets/constants.dart';

const urlapi = url;

class ContenedorDetailsController with ChangeNotifier {
  ContenedorDetailsController() {}

  Future<bool> guardarContenedorDetails(
      String idContenedorD,
      String idContenedor,
      String color,
      int conteo,
      String material,
      int bulTosTotales,
      double cantidadTotal,
      String tarima,
      ) async {
    final url1 = Uri.http(urlapi, ivra + 'api/ContenedorDetails/Save');
    final String apiUrl = "http://" + urlapi + ivra + 'api/ContenedorDetails/Save';

    Map<String, dynamic> contenedorData = {
      "idContenedor": idContenedor,
      "color": color,
      "conteo": conteo,
      "material": material,
      "bultosTotales": bulTosTotales,
      "cantidadTotal": cantidadTotal,
      "tarima": tarima,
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
