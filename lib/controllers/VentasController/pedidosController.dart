/*Clase controlador para pedidos
Fabrizio Moreno Mejia
Fecha de creación: 23/01/2023
Contacto: fabriziomm2001@gmail.com*/

import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:ivra_app/models/VentasModels/editarPedido.dart';
import 'package:ivra_app/models/VentasModels/pedidos.dart';
import '../../widgets/constants.dart';

const urlapi = url;
class PedidosProvider with ChangeNotifier {

  PedidosProvider() {}

  Future<List<Pedidos>> getPedidos(String usuarioID) async {
    List<Pedidos> listPedidos = [];
    final url1 = Uri.http(urlapi, ivra + 'api/Pedidos', {'usuarioID' : usuarioID});
    final response = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    if (response.statusCode == 200) {
      listPedidos = pedidosFromJson(response.body);
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return listPedidos;
  }

  Future<List<Pedidos>> getPedidosByDate(String usuarioID, String fechaInicial, String fechaFinal) async {
    List<Pedidos> listPedidos = [];
    final url1 = Uri.http(urlapi, ivra + 'api/Pedidos/GetWithDates', {'usuarioID' : usuarioID, 'fechaInicial':fechaInicial,
    'fechaFinal' : fechaFinal});
    final response = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    if (response.statusCode == 200) {
      listPedidos = pedidosFromJson(response.body);
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return listPedidos;
  }
  Future<bool> liberarPedido(String comprasID, String nombreUsuario) async {
    final url = Uri.http(urlapi, ivra + 'api/Pedidos/Release', {'comprasID' : comprasID, 'nombreUsuario' : nombreUsuario});
    final resp = await http.post(url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
    if (resp.statusCode == 200 || resp.statusCode == 201) {
      return true;
    } else {
      print(resp.body);
      return false;
    }
  }

  Future<bool> editarPedido(EditarPedido editarPedido) async {
    final url = Uri.http(urlapi, ivra + 'api/editarPedido');
    final resp = await http.post(url,
      body: jsonEncode({
        "comprasID": '${editarPedido.comprasId}',
        "comprasDetailsID": '${editarPedido.comprasDetailsId}',
        "codigo": '${editarPedido.codigo}',
        "productoID": '${editarPedido.productoId}',
        "precio": '${editarPedido.precio}',
        "cantidad": '${editarPedido.cantidad}',
        "total": '${editarPedido.total}',
        "producto": '${editarPedido.producto}',
        "unidadID": '${editarPedido.unidadId}',
        "renglon": '${editarPedido.renglon}',
        "totalTotal": '${editarPedido.totalTotal}',
        "tipoFactura": '${editarPedido.tipoFactura}',
        "tipoPedido": '${editarPedido.tipoPedido}',
        "tipoDocumento": '${editarPedido.tipoDocumento}',
        "pagoSAT": '${editarPedido.pagoSat}',
        "observaciones": '${editarPedido.observaciones}',
      }),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
    if (resp.statusCode == 200 || resp.statusCode == 201) {
      return true;
    } else {
      print(resp.body);
      return false;
    }
  }
  Future<bool> vaciarPedido(String comprasID) async {
    final url = Uri.http(urlapi, ivra + 'api/editarPedido/Vaciar', {'comprasID' : comprasID});
    final resp = await http.post(url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
    if (resp.statusCode == 200 || resp.statusCode == 201) {
      return true;
    } else {
      print(resp.body);
      return false;
    }
  }
}