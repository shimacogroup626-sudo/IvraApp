import 'dart:convert';

List<ContenedoresDetails> contenedoresDetailsFromJson(String str) => List<ContenedoresDetails>.from(json.decode(str).map((x) => ContenedoresDetails.fromJson(x)));

String contenedoresDetailsToJson(List<ContenedoresDetails> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class ContenedoresDetails {
  String idContenedorD;
  String idContenedor;
  String color;
  int conteo;
  String material;
  int bultosTotales;
  double cantidadTotal;
  String tarima;

  ContenedoresDetails({
    required this.idContenedorD,
    required this.idContenedor,
    required this.color,
    required this.conteo,
    required this.material,
    required this.bultosTotales,
    required this.cantidadTotal,
    required this.tarima,
  });

  factory ContenedoresDetails.fromJson(Map<String, dynamic> json) => ContenedoresDetails(
    idContenedorD: json["idContenedorD"],
    idContenedor: json["idContenedor"],
    color: json["color"],
    conteo: json["conteo"],
    material: json["material"],
    bultosTotales: json["bultosTotales"],
    cantidadTotal: json["cantidadTotal"],
    tarima: json["tarima"],
  );

  Map<String, dynamic> toJson() => {
    "idContenedorD": idContenedorD,
    "idContenedor": idContenedor,
    "color": color,
    "conteo": conteo,
    "material": material,
    "bultosTotales": bultosTotales,
    "cantidadTotal": cantidadTotal,
    "tarima": tarima,
  };
}