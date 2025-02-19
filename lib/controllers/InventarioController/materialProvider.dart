import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:ivra_app/models/InventarioModels/material.dart';
import 'package:ivra_app/models/InventarioModels/materialDetalles.dart';
import 'package:ivra_app/widgets/constants.dart';

const urlapi = url;

class MaterialProvider with ChangeNotifier {

  MaterialProvider() {
    //String codigo,String almacenID
    //this.codigo = codigo;
    //this.almacenID = almacenID;
    //getMateriales();
  }

  Future<List<MaterialInventario>> getMateriales(String codigo,String almacenID) async {
    try{
      List<MaterialInventario> listMateriales = [];
      final url1 = Uri.http(urlapi, 'api/Material', {'codigo': codigo,'almacenId': almacenID,});
      final resp = await http.get(url1, headers: {
        "Access-Control-Allow-Origin": "*",
        "Access-Control-Allow-Credentials": "true",
        'Content-type': 'application/json',
        'Accept': 'application/json'
      });

      final response = materialFromJson(resp.body);
      //materiales = response;
      listMateriales = response;
      notifyListeners();
      return listMateriales;
    }catch(e){
      return [];
    }
  }
  Future<List<MaterialDetalles>> getMaterialesDetalles(String codigo,String almacen) async {
    try{
      List<MaterialDetalles> listMateriales = [];
      final url1 = Uri.http(urlapi, 'api/Material/Detalles', {'codigo': codigo,'almacen': almacen,});
      final resp = await http.get(url1, headers: {
        "Access-Control-Allow-Origin": "*",
        "Access-Control-Allow-Credentials": "true",
        'Content-type': 'application/json',
        'Accept': 'application/json'
      });

      final response = materialDetallesFromJson(resp.body);
      //materiales = response;
      listMateriales = response;
      notifyListeners();
      return listMateriales;
    }catch(e){
      return [];
    }
  }
}
