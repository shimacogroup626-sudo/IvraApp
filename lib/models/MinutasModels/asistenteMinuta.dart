import 'dart:convert';

List<AsistenteMinuta> asistenteMinutaFromJson(String str) =>
    List<AsistenteMinuta>.from(json.decode(str).map((x) => AsistenteMinuta.fromJson(x)));

String asistenteMinutaToJson(List<AsistenteMinuta> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class AsistenteMinuta {
  AsistenteMinuta({
    required this.personaID,
    required this.nombreCompleto,
    required this.correo,
    required this.empleadoID,
    this.asistencia
  });

  String? correo;
  String? empleadoID;
  int personaID;
  String nombreCompleto;
  bool? asistencia;

  factory AsistenteMinuta.fromJson(Map<String, dynamic> json) =>
      AsistenteMinuta(
        personaID: json["personaID"],
        nombreCompleto: json["nombreCompleto"],
        correo: json["correo"],
        empleadoID: json["empleadoID"],
        asistencia: json["asistencia"],
      );

  Map<String, dynamic> toJson() =>
      {
        "personaID": personaID,
        "nombreCompleto": nombreCompleto,
        "correo": correo,
        "empleadoID": empleadoID,
        "asistencia": asistencia,
      };
}