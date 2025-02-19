import 'dart:convert';

List<ContenedorConteo> contenedorConteoFromJson(String str) => List<ContenedorConteo>.from(json.decode(str).map((x) => ContenedorConteo.fromJson(x)));

String contenedorConteoToJson(List<ContenedorConteo> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class ContenedorConteo {
  String idConteo;
  String idContenedor;
  double cantidad;
  String provision;
  String unidad;

  ContenedorConteo({
    required this.idConteo,
    required this.idContenedor,
    required this.cantidad,
    required this.provision,
    required this.unidad,
  });

  factory ContenedorConteo.fromJson(Map<String, dynamic> json) => ContenedorConteo(
    idConteo: json["idConteo"],
    idContenedor: json["idContenedor"],
    cantidad: json["cantidad"],
    provision: json["provision"],
    unidad: json["unidad"],
  );

  Map<String, dynamic> toJson() => {
    "idConteo": idConteo,
    "idContenedor": idContenedor,
    "cantidad": cantidad,
    "provision": provision,
    "unidad": unidad,
  };
}