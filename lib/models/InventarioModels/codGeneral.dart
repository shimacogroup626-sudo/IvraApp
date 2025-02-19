import 'dart:convert';

List<Codigo> codigoProductoFromJson(String str) =>
    List<Codigo>.from(json.decode(str).map((x) =>Codigo.fromJson(x)));

String materialToJson(List<Codigo> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class Codigo {
  Codigo({
    required this.codGeneralID,
    required this.productoID,
    required this.codigo,
    required this.longitud,
  });

  String codGeneralID;
  String productoID;
  String codigo;
  double longitud;


  factory Codigo.fromJson(Map<String, dynamic> json) =>
      Codigo(
        codGeneralID: json["codGeneralID"],
        codigo: json["codigo"],
        productoID: json["productoID"],
        longitud: json["longitud"],
      );

  Map<String, dynamic> toJson() =>
      {
        "codGeneralID":codGeneralID,
        "codigo": codigo,
        "productoID": productoID,
        "longitud": longitud,
      };
}