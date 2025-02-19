import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:ivra_app/models/RecepcionMaterialesModels/contenedores_id_model.dart';
import 'package:ivra_app/widgets/constants.dart';

const urlapi = url;

class ContenedorController with ChangeNotifier {
  ContenedorController() {}

  Future<bool> guardarContenedor(
      String idContenedor,
      String almacenID,
      String dateController,
      String pedidoController,
      String candadoController,
      String recibeController,
      String etiquetaController,
      String placasController,
      List<ContenedorDetalle> detalles, // Se agrega el parámetro detalles
      ) async {
    final url1 = Uri.http(urlapi, ivra + 'api/Contenedores/Save');
    final String apiUrl = "http://" + urlapi + ivra + 'api/Contenedores/Save';

    String detalles_recibir = _generarDetallesString(detalles, true);
    String detalles_salida = _generarDetallesString(detalles, false);

    Map<String, dynamic> contenedorData = {
      "almacenID": almacenID,
      "fecha": dateController,
      "noPedido": pedidoController,
      "noCandado": candadoController,
      "nomRecibe": recibeController,
      "nomEtiqueta": etiquetaController,
      "placas": placasController,
      "detalles_Recibir": detalles_recibir,
      "detalles_Salida": detalles_salida,
      "ordenCompra": "string"
    };
    final response = await http.post(
      Uri.parse(apiUrl),
      headers: <String, String>{
        'accept': '*/*',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(contenedorData),
    );

    if (response.statusCode == 200) {
      print('Contenedor guardado exitosamente');
      return true;
    } else {
      print('Error al guardar el contenedor: ${response.statusCode}');
      return false;
    }
  }
  String _generarDetallesString(List<ContenedorDetalle> detalles, bool recibir) {
    List<String> detallesList = [];
    for (ContenedorDetalle detalle in detalles) {
      if (detalle.seleccionado) {
        detallesList.add(detalle.nombre);
      }
    }
    return detallesList.join(',');
  }
}
class ContenedorDetalle {
  final String nombre;
  bool seleccionado;

  ContenedorDetalle(this.nombre, this.seleccionado);
}
