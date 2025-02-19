import 'dart:convert';
import 'dart:ffi';

List<AlmacenProducto> almacenProductoFromJson(String str) =>
    List<AlmacenProducto>.from(json.decode(str).map((x) => AlmacenProducto.fromJson(x)));

String almacenProductoToJson(List<AlmacenProducto> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class AlmacenProducto {
  AlmacenProducto({
    required this.productoID,
    required this.nombre,
    required this.codigo,
    required this.almacen_ProductoID,
    required this.almacenID,
    required this.unidad,
    required this.existencia,
    required this.almacen
  });

  String almacen_ProductoID;
  String almacenID;
  String productoID;
  String almacen;
  String nombre;
  String unidad;
  String codigo;
  double existencia;


  factory AlmacenProducto.fromJson(Map<String, dynamic> json) =>
      AlmacenProducto(
          productoID: json["productoID"],
          nombre: json["nombre"],
          codigo: json["codigo"],
          almacenID: json["almacenID"],
          almacen_ProductoID: json["almacen_ProductoID"],
          unidad: json["unidad"],
          existencia: json["existencia"],
          almacen: json["almacen"]
      );

  Map<String, dynamic> toJson() =>
      {
        "productoID": productoID,
        "nombre": nombre,
        "codigo": codigo,
        "almacenID": almacenID,
        "almacen_ProductoID": almacen_ProductoID,
        "unidad": unidad,
        "existencia": existencia,
        "almacen": almacen
      };
}