// To parse this JSON data, do
//
//     final precioProducto = precioProductoFromJson(jsonString);

import 'package:meta/meta.dart';
import 'dart:convert';

List<PrecioProducto> precioProductoFromJson(String str) => List<PrecioProducto>.from(json.decode(str).map((x)
  => PrecioProducto.fromJson(x)));

String precioProductoToJson(List<PrecioProducto> data)
  => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class PrecioProducto {
  double precio;

  PrecioProducto({
    required this.precio,
  });

  factory PrecioProducto.fromJson(Map<String, dynamic> json)
  => PrecioProducto(
    precio: json["precio"],
  );

  Map<String, dynamic> toJson() => {
    "precio": precio,
  };
}
