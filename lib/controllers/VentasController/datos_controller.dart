import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:ivra_app/models/ClientesModels/Cliente.dart';
import 'package:ivra_app/models/VentasModels/caja_id.dart';
import 'package:ivra_app/models/VentasModels/cliente_pedido_models.dart';
import 'package:ivra_app/models/VentasModels/comprasID.dart';
import 'package:ivra_app/models/VentasModels/numero.dart';
import 'package:ivra_app/models/VentasModels/razonCadenaID.dart';
import '../../widgets/constants.dart';

const urlapi = url;
class DatosProvider with ChangeNotifier {

  DatosProvider() {}

  Future<String> getCajaID() async {
    List<CajaId> cajaID = [];
    final url1 = Uri.http(urlapi, ivra + 'api/Datos/cajaId');   //{'usuarioID' : usuarioID});
    final response = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    if (response.statusCode == 200) {
      cajaID = cajaIdFromJson(response.body);
      //cajaID.first.cajaId;
      return cajaID.first.cajaId;
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return "";
  }
  Future<String> getComprasID(String idVendedor, String idCliente) async {
    List<ComprasId> comprasID = [];
    final url1 = Uri.http(urlapi, ivra + 'api/Datos/ComprasID',{"idVendedor" : idVendedor, "idCliente" : idCliente});   //{'usuarioID' : usuarioID});
    final response = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    if (response.statusCode == 200) {
      comprasID = comprasIdFromJson(response.body);
      return comprasID.first.comprasId;
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return "";
  }
  Future<String> getNumero(String comprasID) async {
    List<Numero> numero = [];
    final url1 = Uri.http(urlapi, ivra + 'api/Datos/Numero', {'compraID' : comprasID});   //{'usuarioID' : usuarioID});
    final response = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    if (response.statusCode == 200) {
      numero = numeroFromJson(response.body);
      return numero.first.numero.toString();
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return "";
  }
  Future<String> getRazonCadena(String clienteId, String razonSocial) async {
    List<RazonCadenaId> razonCadena = [];
    final url1 = Uri.http(urlapi, ivra + 'api/Datos/RazonCadenaId', {'clienteID' : clienteId, 'nombreCliente' : razonSocial});   //{'usuarioID' : usuarioID});
    final response = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    if (response.statusCode == 200) {
      razonCadena = razonCadenaIdFromJson(response.body);
      return razonCadena.first.razonCadenaId.toString();
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return "";
  }
}