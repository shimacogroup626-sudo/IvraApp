import 'dart:convert';

List<GuiaInfoBasica> guiaInfoBasicaFromJson(String str) =>
    List<GuiaInfoBasica>.from(json.decode(str).map((x) => GuiaInfoBasica.fromJson(x)));

String guiaInfoBasicaToJson(List<GuiaInfoBasica> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class GuiaInfoBasica {
  GuiaInfoBasica({
    required this.numero,
    required this.nombre,
    required this.direccion,
    required this.telefono1,
    required this.telefono2,
    required this.direccionEspecial,
    required this.horarioDeRecepcion
  });
  int numero;
  String? nombre;
  String? telefono1;
  String? telefono2;
  String? direccion;
  String? direccionEspecial;
  String? horarioDeRecepcion;
  factory GuiaInfoBasica.fromJson(Map<String, dynamic> json) =>
      GuiaInfoBasica(
          numero: json["numero"],
          nombre: json["nombre"],
          telefono1: json["telefono1"],
          telefono2: json["telefono2"],
          direccion: json["direccion"],
          direccionEspecial: json["direccionEspecial"],
          horarioDeRecepcion: json["horarioDeRecepcion"],
      );

  Map<String, dynamic> toJson() =>
      {
        "numero": numero,
        "nombre": nombre,
        "telefono1": telefono1,
        "telefono2": telefono2,
        "direccion": direccion,
        "direccionEspecial": direccionEspecial,
        "horarioDeRecepcion": horarioDeRecepcion
      };
}