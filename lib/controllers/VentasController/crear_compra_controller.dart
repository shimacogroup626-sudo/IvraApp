import 'dart:convert';

import 'package:flutter/cupertino.dart';
import  'package:http/http.dart' as http;
import 'package:ivra_app/models/VentasModels/CompraDetail.dart';
import '../../models/VentasModels/crear_compra_models.dart';
import '../../widgets/constants.dart';

const urlapi = url;
class CrearCompraProvider with ChangeNotifier {


  CrearCompraProvider()  {  }

  Future<bool> postCrearCompra(CrearCompra crearCompra) async {
    final url = Uri.http(urlapi, ivra + 'api/CrearCompra/InsertCompra');
    final resp = await http.post(
      url,
      body: jsonEncode({
      "empresaId": '${crearCompra.empresaId}',
      "documentoId": '${crearCompra.documentoId}',
      "etapa": '${crearCompra.etapa}',
      "fechaRegistro": '${crearCompra.fechaRegistro}',
      "clienteId":'${crearCompra.clienteId}',
      "clienteNombre": '${crearCompra.clienteNombre}',
      "vendedorId": '${crearCompra.vendedorId}',
      "direccionEntrega": '${crearCompra.direccionEntrega}',
      "total": '${crearCompra.total}',
      "usuarioId": '${crearCompra.usuarioId}',
      "tipoDocumento": '${crearCompra.tipoDocumento}',
      "tipoPedido": '${crearCompra.tipoPedido}',
      "observaciones": '${crearCompra.observaciones}',
      "fechaEntrega": '${crearCompra.fechaEntrega}',
      "almacenId": '${crearCompra.almacenId}',
      "cajaId": '${crearCompra.cajaId}',
      "monedaId": '${crearCompra.monedaId}',
      "piezas": '${crearCompra.piezas}',
      "valorSat": '${crearCompra.valorSat}',
      "super2": '${crearCompra.super2}',
      "diasCredito": '${crearCompra.diasCredito}',
        "razonCadenaId" : '${crearCompra.razonCadenaId}'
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

  Future<bool> postCrearCompraDetails(CompraDetail compraDetail) async {
    final url = Uri.http(urlapi, ivra + 'api/CrearCompra/InsertCompraDetails');
    final resp = await http.post(
      url,
      body: jsonEncode({
        "comprasID": '${compraDetail.comprasId}',
        "renglon": '${compraDetail.renglon}',
        "codigo": '${compraDetail.codigo}',
        "productoID": '${compraDetail.productoID}',
        "nombreProducto": '${compraDetail.nombreProducto}',
        "precio": '${compraDetail.precio}',
        "cantidad": '${compraDetail.cantidad}',
        "unidad":'${compraDetail.unidadID}'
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

  Future<bool> postCancelarPedido(String comprasID,String etapa, String nombreUsuario, String vendedorID) async {
    final url = Uri.http(urlapi, ivra + 'api/CrearCompra/CancelarPedido', {'comprasID' : comprasID,
      'etapa' : etapa,'nombreUsuario' : nombreUsuario,'vendedorId' : vendedorID});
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