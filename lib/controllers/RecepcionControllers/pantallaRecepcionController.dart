import 'package:ivra_app/widgets/constants.dart';
import 'package:ivra_app/models/RecepcionModels/PAPantallaR.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;

const urlapi = url;

class ProcedimeintoProvider with ChangeNotifier {
  String cliente = "";
  int estado_Clave = 0;

  List<Procedimiento> pedidos = [];

  ProcedimientoProvider() {
    getPedidos();
  }

  getPedidos() async {
    final url1 = Uri.http(urlapi,ivra+'api/Procedimiento');
    final resp = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });
    notifyListeners();
    if (resp.statusCode == 200) {
      final response = procedimientoFromJson(resp.body);
      pedidos = response;
      notifyListeners();
    } else {
      throw Exception('Failed to load pedidos');
    }
  }
}
