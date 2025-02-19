//Clase controlador para obtener RutaID
//Fabrizio Moreno Mejia
//Fecha de creación: 10/01/2023
//Contacto: fabriziomm2001@gmail.com

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../../models/RastreoPedidosModels/RutaID.dart';
import '../../widgets/constants.dart';

const urlapi = url;
class RutaIDProvider with ChangeNotifier {

  Future<List<RutaID>> getRutaID(String id) async {
    List<RutaID> listRutaId = [];
    final url1 = Uri.http(urlapi, ivra + 'api/RutaID',{
    "id": '${id}'
    });
    final response = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    if (response.statusCode == 200) {
      listRutaId = rutaIDFromJson(response.body);
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return listRutaId;
  }
}