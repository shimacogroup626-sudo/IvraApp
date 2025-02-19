import 'dart:convert';

List<GuiaEntregaDetails> guiaEntregaDetailsFromJson(String str) =>
    List<GuiaEntregaDetails>.from(json.decode(str).map((x) => GuiaEntregaDetails.fromJson(x)));

String guiaEntregaDetailsToJson(List<GuiaEntregaDetails> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class GuiaEntregaDetails {
  GuiaEntregaDetails({
    required this.nombre,
    required this.precio,
    required this.cantidad,
    required this.t2,
    required this.totalRegistros,
    required this.unidad,
    required this.comprasID
  });
  String nombre;
  double precio;
  String cantidad;
  double t2;
  int totalRegistros;
  String unidad;
  String comprasID;
  factory GuiaEntregaDetails.fromJson(Map<String, dynamic> json) =>
      GuiaEntregaDetails(
        nombre: json["nombre"],
        precio: json["precio"],
        cantidad: json["cantidad"],
        t2: json["t2"],
        totalRegistros: json["totalRegistros"],
        unidad: json["unidad"],
        comprasID: json["comprasID"],
      );

  Map<String, dynamic> toJson() =>
      {
        "nombre": nombre,
        "precio": precio,
        "cantidad": cantidad,
        "t2": t2,
        "totalRegistros": totalRegistros,
        "unidad": unidad,
        "comprasID": comprasID
      };
}