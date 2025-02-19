//Clase controlador para UsuarioPermiso
//Fabrizio Moreno Mejia
//Fecha de creación: 12/12/2023
//Contacto: fabriziomm2001@gmail.com
import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:ivra_app/models/PermisosModels/usuarioPermiso.dart';
import 'package:ivra_app/models/RastreoPedidosModels/insercionEntrega.dart';
import '../../widgets/constants.dart';

const urlapi = url;
class InsercionEntregaProvider with ChangeNotifier {
  List<InsercionEntrega> insercionEntrega = [];

  InsercionEntregaProvider() {}

  Future<bool> postInsertarEngrega (InsercionEntrega insercionEntrega) async {
    final url = Uri.http(urlapi, ivra + 'api/InsercionEntrega');
    final resp = await http.post(
      url,
      body: jsonEncode({
        "guiaDeEntregaID": insercionEntrega.guiaDeEntregaID,
        "statusBoton": insercionEntrega.statusBoton,
        "descripcionEntrega": insercionEntrega.descripcionEntrega,
        "foto": insercionEntrega.foto,
        "firma": insercionEntrega.firma,
        "firmaServidor": insercionEntrega.firmaServidor,
        "fotoServidor": insercionEntrega.fotoServidor,
        "nombreRecibe": insercionEntrega.nombreRecibe,
        "comentarios": insercionEntrega.comentarios,
        "importe": insercionEntrega.importe,
        "formaPago": insercionEntrega.formaPago
      }),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
    if (resp.statusCode == 200 || resp.statusCode == 201) {
      return true;
    } else {
      print(resp.statusCode);
      return false;
    }
  }
}