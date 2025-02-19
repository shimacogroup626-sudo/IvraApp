// To parse this JSON data, do
//
//     final ubicacionProducto = ubicacionProductoFromJson(jsonString);

import 'dart:convert';

List<UbicacionProducto> ubicacionProductoFromJson(String str) => List<UbicacionProducto>.from(json.decode(str).map((x) => UbicacionProducto.fromJson(x)));

String ubicacionProductoToJson(List<UbicacionProducto> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class UbicacionProducto {
  String ubicacionProductoId;
  String ubicacionId;
  double cantidad;
  String nombre;

  UbicacionProducto({
    required this.ubicacionProductoId,
    required this.ubicacionId,
    required this.cantidad,
    required this.nombre,
  });

  factory UbicacionProducto.fromJson(Map<String, dynamic> json) => UbicacionProducto(
    ubicacionProductoId: json["ubicacion_ProductoID"],
    ubicacionId: json["ubicacionID"],
    cantidad: json["cantidad"],
    nombre: json["nombre"],
  );

  Map<String, dynamic> toJson() => {
    "ubicacion_ProductoID": ubicacionProductoId,
    "ubicacionID": ubicacionId,
    "cantidad": cantidad,
    "nombre": nombre,
  };
}
