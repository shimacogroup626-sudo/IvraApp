//Clase controlador para obtener GuiaID
//Fabrizio Moreno Mejia
//Fecha de creación: 10/01/2023
//Contacto: fabriziomm2001@gmail.com

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:ivra_app/models/RastreoPedidosModels/guiaID.dart';
import '../../widgets/constants.dart';

const urlapi = url;
class GuiaIDProvider with ChangeNotifier {

  GuiaIDProvider() {}

  Future<List<GuiaID>> getGuiaID(String folio,String id) async {
    List<GuiaID> listGuiaId = [];
    final url1 = Uri.http(urlapi, ivra + 'api/GuiaID',{
      "folio": '${folio}',
      "id": '${id}'
    });
    final response = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    if (response.statusCode == 200) {
      listGuiaId = guiaIDFromJson(response.body);
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return listGuiaId;
  }
}