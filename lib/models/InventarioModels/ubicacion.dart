import 'dart:convert';

List<Ubicacion> ubicacionFromJson(String str) =>
    List<Ubicacion>.from(json.decode(str).map((x) => Ubicacion.fromJson(x)));

String ubicacionToJson(List<Ubicacion> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class Ubicacion {
  Ubicacion({
    required this.ubicacionID,
    required this.nombre,
    required this.almacenID,
    required this.status,
  });

  String ubicacionID;
  String nombre;
  String almacenID;
  bool status;

  factory Ubicacion.fromJson(Map<String, dynamic> json) =>
      Ubicacion(
        ubicacionID: json["ubicacionID"],
        nombre: json["nombre"],
        almacenID: json["almacenID"],
        status: json["status"],
      );

  Map<String, dynamic> toJson() =>
      {
        "ubicacionID":ubicacionID,
        "nombre": nombre,
        "almacenID": almacenID,
        "status": status,
      };
}