import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:ivra_app/models/ProductosModels/producto_precio_models.dart';
import '../../widgets/constants.dart';


const urlapi = url;
class PrecioProvider with ChangeNotifier{

  PrecioProvider() {}
  
  Future<List<PrecioProducto>> getPrecioProducto(String productoID) async {
    List<PrecioProducto> listPrecioProducto = [];
    final url2 = Uri.http(urlapi, ivra + 'api/PrecioProducto',{'idProducto':productoID});
    final response = await http.get(url2, headers:{
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json',
    });

    if(response.statusCode == 200){
      listPrecioProducto = precioProductoFromJson(response.body);
    }else{
      print('*Error en la solucitud*: ${response.statusCode}');
    }
    return listPrecioProducto;
  }
}