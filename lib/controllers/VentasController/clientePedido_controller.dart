//Clase controlador para cliente
//Fabrizio Moreno Mejia
//Fecha de creación: 22/01/2023
//Contacto: fabriziomm2001@gmail.com

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:ivra_app/models/ClientesModels/Cliente.dart';
import 'package:ivra_app/models/VentasModels/cliente_pedido_models.dart';
import '../../widgets/constants.dart';

const urlapi = url;
const waitTime1 = waitTime;
class ClientePedidoProvider with ChangeNotifier {

  ClientePedidoProvider() {}

  Future<List<ClientePedido>> getClientePedido(String usuarioID) async {
    List<ClientePedido>listClientepedido = [];
    final url1 = Uri.http(urlapi, ivra + 'api/ClientePedido', {'usuarioID' : usuarioID});   //{'usuarioID' : usuarioID});
    const int maxAttempts = 3;
    int attempts = 0;

    while (attempts < maxAttempts) {
      try {
        final response = await http.get(url1, headers: {
          "Access-Control-Allow-Origin": "*",
          "Access-Control-Allow-Credentials": "true",
          'Content-type': 'application/json',
          'Accept': 'application/json'
        });

        if (response.statusCode == 200) {
          listClientepedido = clientePedidoFromJson(response.body);
          return listClientepedido;
        } else {
          attempts++;
          if (attempts >= maxAttempts) {
            print('*Error en la solicitud*: ${response.statusCode}');
            return listClientepedido;
          }
        }
      } catch (e) {
        print('Error al enviar la solicitud: $e');
        attempts++;
        if (attempts >= maxAttempts) {
          return listClientepedido;
        }
      }
      await Future.delayed(const Duration(seconds: waitTime1));
    }
    return listClientepedido;
  }
}