import 'package:flutter/cupertino.dart';
import 'package:ivra_app/models/VentasModels/formaPago.dart';
import 'package:ivra_app/models/VentasModels/venta_detail_model.dart';
import 'package:http/http.dart' as http;

import '../../widgets/constants.dart';

const urlapi = url;
class VentaDetailsProvider with ChangeNotifier {
  VentaDetailsProvider(){}

  Future<List<VentaDetails>> getVentaDetail (String comprasDetailsId) async {
    List<VentaDetails> listVentaDetail = [];
    final url1 = Uri.http(urlapi, ivra + 'api/ventaDetails', {'comprasID' : comprasDetailsId });
    final response = await http.get( url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });
  if( response.statusCode == 200 ){
  listVentaDetail = ventaDetailsFromJson( response.body );
  } else {
    print(' *Error en al solicitud*: ${response.statusCode}');
  }
  return listVentaDetail;
  }
  Future<List<FormaPago>> getFormaPago (String comprasDetailsId) async {
    List<FormaPago> listVentaDetail = [];
    final url1 = Uri.http(urlapi, ivra + 'api/ventaDetails/FormaPago', {'comprasID' : comprasDetailsId });
    final response = await http.get( url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });
    if( response.statusCode == 200 ){
      listVentaDetail = formaPagoFromJson(response.body);
    } else {
      print('*Error en al solicitud*: ${response.statusCode}');
    }
    if(listVentaDetail.isEmpty){
      listVentaDetail.add(FormaPago(cFormaPago: "", descripcion: "NO SE ESPECIFICO"));
    }
    return listVentaDetail;
  }
}