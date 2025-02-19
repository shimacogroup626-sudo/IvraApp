import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:ivra_app/models/InventarioModels/MovilReporte.dart';
import 'package:ivra_app/models/InventarioModels/inventarioHistorico.dart';
import '../../models/InventarioModels/P_Movil_reporte2.dart';
import '../../widgets/constants.dart';
import 'package:ivra_app/widgets/handleException.dart';

const urlapi = url;
class P_Movil_ReporteController with ChangeNotifier {
  Future<int> postReport(P_Movil_Reporte2 reporte) async {
    final url = Uri.http(urlapi, ivra+'api/NewCount/InsertReportOne');
    final resp = await http.post(
      url,
      body: jsonEncode({
        "cantidad": '${reporte.cantidad}',
        "contenido": '${reporte.contenido}',
        "total_registrado": '${reporte.total_registrado}',
        "ubicacion": '${reporte.ubicacion}',
        "estado":'${reporte.estado}',
        "usuario": '${reporte.usuario}',
        "folio": '${reporte.folio}',
        "material": '${reporte.material}',
        "fecha": '${reporte.fecha}',
        "stocktotal": '${reporte.stocktotal}',
        "almacen": '${reporte.almacen}',
        "observaciones": '${reporte.observaciones}',
        "id_registro": '${reporte.id_registro}',
        "horainicio": '${reporte.horainicio}',
        "horafin": '${reporte.horafin}',
        "productoId": '${reporte.productoId}',
        "ubicacionId": '${reporte.ubicacionId}',
        "statusConteo": '${reporte.statusConteo}'
      }),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
      return resp.statusCode;
  }
  Future<List<MovilReporte>> getConteoUno(String fechaInicio, String fechaFin) async {
    List<MovilReporte> listProductos = [];
    final url1 = Uri.http(urlapi, ivra + 'api/MovilReporte', {'fechaInicio' : fechaInicio,'fechaFin' : fechaFin});
    final response = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    if (response.statusCode == 200) {
      listProductos = movilReporteFromJson(response.body);
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return listProductos;
  }
  Future<List<MovilReporte>> getConteoUnoDetails(String folio) async {
    List<MovilReporte> listProductos = [];
    final url1 = Uri.http(urlapi, ivra + 'api/MovilReporte/ConteoUno', {'folio' : folio});
    final response = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    if (response.statusCode == 200) {
      listProductos = movilReporteFromJson(response.body);
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return listProductos;
  }
  Future<List<MovilReporte>> getConteoDosDetails(String folio) async {
    List<MovilReporte> listProductos = [];
    final url1 = Uri.http(urlapi, ivra + 'api/MovilReporte/ConteoDosDif', {'folio' : folio});
    final response = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    if (response.statusCode == 200) {
      listProductos = movilReporteFromJson(response.body);
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return listProductos;
  }
  Future<List<MovilReporte>> getConteoTres(String folio) async {
    List<MovilReporte> listProductos = [];
    final url1 = Uri.http(urlapi, ivra + 'api/MovilReporte/Conteo3', {'folio' : folio});
    final response = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    if (response.statusCode == 200) {
      listProductos = movilReporteFromJson(response.body);
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return listProductos;
  }
  Future<bool> finalizarConteoUno(String fecha, String folio) async {
    final url = Uri.http(urlapi, ivra+'api/MovilReporte', {'fechaFin' : fecha, 'folio': folio});
    final resp = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
    if (resp.statusCode == 200 || resp.statusCode == 201) {
      return true;
    }else{
      print(resp.body);
      return false;
    }
  }
  Future<int> postConteo2(P_Movil_Reporte2 reporte) async {
    final url = Uri.http(urlapi, ivra+'api/NewCount/InsertCountTwo');
    final resp = await http.post(
      url,
      body: jsonEncode({
        "cantidad": '${reporte.cantidad}',
        "contenido": '${reporte.contenido}',
        "total_registrado": '${reporte.total_registrado}',
        "ubicacion": '${reporte.ubicacion}',
        "estado":'${reporte.estado}',
        "usuario": '${reporte.usuario}',
        "folio": '${reporte.folio}',
        "material": '${reporte.material}',
        "fecha": '${reporte.fecha}',
        "stocktotal": '${reporte.stocktotal}',
        "almacen": '${reporte.almacen}',
        "observaciones": '${reporte.observaciones}',
        "id_registro": '${reporte.id_registro}',
        "horainicio": '${reporte.horainicio}',
        "horafin": '${reporte.horafin}',
        "productoId": '${reporte.productoId}',
        "ubicacionId": '${reporte.ubicacionId}',
        "statusConteo": '${reporte.statusConteo}'
      }),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
    return resp.statusCode;
  }
  Future<bool> postConteo3(P_Movil_Reporte2 reporte) async {
    final url = Uri.http(urlapi, ivra+'api/NewCount/InsertCountThree');
    final resp = await http.post(
      url,
      body: jsonEncode({
        "cantidad": '${reporte.cantidad}',
        "contenido": '${reporte.contenido}',
        "total_registrado": '${reporte.total_registrado}',
        "ubicacion": '${reporte.ubicacion}',
        "estado":'${reporte.estado}',
        "usuario": '${reporte.usuario}',
        "folio": '${reporte.folio}',
        "material": '${reporte.material}',
        "fecha": '${reporte.fecha}',
        "stocktotal": '${reporte.stocktotal}',
        "almacen": '${reporte.almacen}',
        "observaciones": '${reporte.observaciones}',
        "id_registro": '${reporte.id_registro}',
        "horainicio": '${reporte.horainicio}',
        "horafin": '${reporte.horafin}',
        "productoId": '${reporte.productoId}',
        "ubicacionId": '${reporte.ubicacionId}',
        "statusConteo": '${reporte.statusConteo}'
      }),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
    if (resp.statusCode == 200 || resp.statusCode == 201) {
      return true;
    }else{
      print(resp.body);
      return false;
    }
  }
  Future<bool> finalizarConteoUnoDif(String fecha, String folio) async {
    final url = Uri.http(urlapi, ivra+'api/MovilReporte/ConteoDosDif', {'fechaFin' : fecha, 'folio': folio});

    final resp = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
    if (resp.statusCode == 200 || resp.statusCode == 201) {
      return true;
    }else{
      print(resp.body);
      return false;
    }
  }
  Future<bool> eliminarConteoUno(String folio) async{
    final url = Uri.http(urlapi, ivra+'api/NewCount/DeleteReportOne', {'id': folio});
    final resp = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
    if (resp.statusCode == 200 || resp.statusCode == 201) {
      return true;
    }else{
      print(resp.body);
      return false;
    }
  }
  Future<bool> eliminarConteoUnoRegistro(String idRegistro) async{
    final url = Uri.http(urlapi, ivra+'api/NewCount/DeleteReportOneRegistry', {'id': idRegistro});
    final resp = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
    if (resp.statusCode == 200 || resp.statusCode == 201) {
      return true;
    }else{
      print(resp.body);
      return false;
    }
  }
}