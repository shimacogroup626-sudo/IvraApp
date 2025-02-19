import 'dart:convert';

List<Almacen> almacenFromJson(String str) =>
    List<Almacen>.from(json.decode(str).map((x) => Almacen.fromJson(x)));

String almacenToJson(List<Almacen> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class Almacen {
  Almacen({
    required this.almacenID,
    required this.nombre,
  });

  String almacenID;
  String? nombre;

  factory Almacen.fromJson(Map<String, dynamic> json) =>
      Almacen(
        almacenID: json["almacenID"],
        nombre: json["nombre"],
      );

  Map<String, dynamic> toJson() =>
      {
        "almacenID": almacenID,
        "nombre": nombre,
      };
}