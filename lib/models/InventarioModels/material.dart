import 'dart:convert';

List<MaterialInventario> materialFromJson(String str) =>
    List<MaterialInventario>.from(json.decode(str).map((x) => MaterialInventario.fromJson(x)));

String materialToJson(List<MaterialInventario> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class MaterialInventario {
  MaterialInventario({
    required this.codigo,
    required this.productoID,
    required this.longitud,
    required this.nombreProducto,
    required this.fisico,
    required this.disponible,
  });

  String codigo;
  String productoID;
  double longitud;
  String nombreProducto;
  double fisico;
  double disponible;

  factory MaterialInventario.fromJson(Map<String, dynamic> json) =>
      MaterialInventario(
        codigo: json["codigo"],
        productoID: json["productoID"],
        longitud: json["longitud"],
        nombreProducto: json["nombreProducto"],
        fisico: json["fisico"],
        disponible: json["disponible"],
      );

  Map<String, dynamic> toJson() =>
      {
        "codigo": codigo,
        "productoID": productoID,
        "longitud": longitud,
        "nombreProducto": nombreProducto,
        "fisico": fisico,
        "disponible": disponible
      };
}