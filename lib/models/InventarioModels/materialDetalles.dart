import 'dart:convert';

List<MaterialDetalles> materialDetallesFromJson(String str) => List<MaterialDetalles>.from(json.decode(str).map((x) => MaterialDetalles.fromJson(x)));

String materialDetallesToJson(List<MaterialDetalles> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class MaterialDetalles {
  String familia;
  String productoId;
  String producto;
  double longitud;
  String unidad;
  double fisico;
  double comprometido;
  double disponible;
  String codProducto;
  String ubicacion;

  MaterialDetalles({
    required this.familia,
    required this.productoId,
    required this.producto,
    required this.longitud,
    required this.unidad,
    required this.fisico,
    required this.comprometido,
    required this.disponible,
    required this.codProducto,
    required this.ubicacion,
  });

  factory MaterialDetalles.fromJson(Map<String, dynamic> json) => MaterialDetalles(
    familia: json["familia"],
    productoId: json["productoID"],
    producto: json["producto"],
    longitud: json["longitud"],
    unidad: json["unidad"],
    fisico: json["fisico"],
    comprometido: json["comprometido"],
    disponible: json["disponible"],
    codProducto: json["codProducto"],
    ubicacion: json["ubicacion"],
  );

  Map<String, dynamic> toJson() => {
    "familia": familia,
    "productoID": productoId,
    "producto": producto,
    "longitud": longitud,
    "unidad": unidad,
    "fisico": fisico,
    "comprometido": comprometido,
    "disponible": disponible,
    "codProducto": codProducto,
    "ubicacion": ubicacion,
  };
}
