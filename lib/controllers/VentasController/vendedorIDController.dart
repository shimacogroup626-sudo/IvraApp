/*Clase controlador para vendedorID
Fabrizio Moreno Mejia
Fecha de creación: 23/01/2023
Contacto: fabriziomm2001@gmail.com*/

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:ivra_app/models/VentasModels/vendedorID.dart';
import '../../widgets/constants.dart';

const urlapi = url;
class VendedorIDProvider with ChangeNotifier {

  VendedorIDProvider() {}

  Future<String> getVendedorID(String usuarioID) async {
    List<VendedorID> listVendedorID = [];
    final url1 = Uri.http(urlapi, ivra + 'api/VendedorID', {'usuarioID' : usuarioID});
    final response = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    if (response.statusCode == 200) {
      listVendedorID = await vendedorIDFromJson(response.body);
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    if(listVendedorID.isNotEmpty){
      return listVendedorID.first.vendedorID;
    }
    return "";
  }
}