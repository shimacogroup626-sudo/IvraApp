import 'dart:convert';

List<Asistente> asistenteFromJson(String str) =>
    List<Asistente>.from(json.decode(str).map((x) => Asistente.fromJson(x)));

String asistenteToJson(List<Asistente> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class Asistente {
  Asistente({
    required this.personaID,
    required this.nombreCompleto,
    required this.correo,
    required this.empleadoID,
    required this.estatus,
    this.asistencia
  });

  String? correo;
  String? empleadoID;
  int personaID;
  String nombreCompleto;
  int? asistencia;
  int estatus;

  factory Asistente.fromJson(Map<String, dynamic> json) =>
      Asistente(
        personaID: json["personaID"],
        nombreCompleto: json["nombreCompleto"],
        correo: json["correo"],
        empleadoID: json["empleadoID"],
        estatus: json["estatus"],
        asistencia: json["estatus"],
      );

  Map<String, dynamic> toJson() =>
      {
        "personaID": personaID,
        "nombreCompleto": nombreCompleto,
        "correo": correo,
        "empleadoID": empleadoID,
        "estatus": estatus,
        "asistencia": asistencia,
      };
}