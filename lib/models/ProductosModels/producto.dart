import 'dart:convert';
import 'almacenProducto.dart';

List<Producto> productoFromJson(String str) =>
    List<Producto>.from(json.decode(str).map((x) => Producto.fromJson(x)));

String productoToJson(List<Producto> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class Producto {
  Producto({
    required this.productoID,
    required this.nombre,
    required this.codigo,
    required this.status,
    required this.unidadID,
    this.listAlmacenProducto,
  });

  String  productoID;
  String  nombre;
  String  codigo;
  bool    status;
  String  unidadID;
  List<AlmacenProducto>? listAlmacenProducto;


  factory Producto.fromJson(Map<String, dynamic> json) =>
      Producto(
          productoID: json["productoID"],
          nombre:   json["nombre"],
          codigo:   json["codigo"],
          status:   json["status"],
          unidadID: json["unidadID"]
      );

  Map<String, dynamic> toJson() =>
      {
        "productoID": productoID,
        "nombre":   nombre,
        "codigo":   codigo,
        "status":   status,
        "unidadID": unidadID
      };
}