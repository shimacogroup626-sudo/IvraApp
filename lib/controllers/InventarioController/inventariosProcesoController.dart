//Clase controlador para cliente
//Fabrizio Moreno Mejia
//Fecha de creación: 01/02/2023
//Contacto: fabriziomm2001@gmail.com

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:ivra_app/models/ClientesModels/Cliente.dart';
import 'package:ivra_app/models/InventarioModels/inventariosProceso.dart';
import '../../models/InventarioModels/inventarioHistorico.dart';
import '../../widgets/constants.dart';

const urlapi = url;
class InventariosProcesoProvider with ChangeNotifier {

  InventariosProcesoProvider() {}

  Future<List<InventariosProceso>> getInventariosProceso(String fechaInicio, String fechaFin, String busqueda) async {
    List<InventariosProceso> listInventariosProceso = [];
    final url1 = Uri.http(urlapi, ivra + 'api/InventariosProceso', {'fechaInicio' : fechaInicio, 'fechaFin' : fechaFin, 'busqueda' : busqueda});
    final response = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    if (response.statusCode == 200) {
      listInventariosProceso = inventariosProcesoFromJson(response.body);
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return listInventariosProceso;
  }
  Future<List<InventariosProceso>> getInventariosConteoUno(String fechaInicio, String fechaFin) async {
    List<InventariosProceso> listInventariosProceso = [];
    final url1 = Uri.http(urlapi, ivra + 'api/InventariosProceso/ConteoUno', {'fechaInicio' : fechaInicio, 'fechaFin' : fechaFin});
    final response = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    if (response.statusCode == 200) {
      listInventariosProceso = inventariosProcesoFromJson(response.body);
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return listInventariosProceso;
  }
  Future<List<InventariosProceso>> getInventariosConteoDosDif(String fechaInicio, String fechaFin) async {
    List<InventariosProceso> listInventariosProceso = [];
    final url1 = Uri.http(urlapi, ivra + 'api/InventariosProceso/ConteoDosDif', {'fechaInicio' : fechaInicio, 'fechaFin' : fechaFin});
    final response = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    if (response.statusCode == 200) {
      listInventariosProceso = inventariosProcesoFromJson(response.body);
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return listInventariosProceso;
  }

  Future<List<InventarioHistorico>> getInventarioHistorico(String fechaInicio, String fechaFin) async {
    List<InventarioHistorico> listProductos = [];
    final url1 = Uri.http(urlapi, ivra + 'api/InventariosProceso/Historico', {'fechaInicio' : fechaInicio,'fechaFin' : fechaFin});
    final response = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    if (response.statusCode == 200) {
      listProductos = inventarioHistoricoFromJson(response.body);
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return listProductos;
  }
}