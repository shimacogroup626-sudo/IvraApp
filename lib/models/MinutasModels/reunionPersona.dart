import 'dart:convert';

List<ReunionPersona> reunionPersonaFromJson(String str) =>
    List<ReunionPersona>.from(json.decode(str).map((x) => ReunionPersona.fromJson(x)));

String reunionPersonaToJson(List<ReunionPersona> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class ReunionPersona {
  ReunionPersona({
    required this.reunionID,
    required this.personaID,
    required this.asistencia
  });

  int reunionID;
  int personaID;
  bool asistencia;

  factory ReunionPersona.fromJson(Map<String, dynamic> json) =>
      ReunionPersona(
        reunionID: json["reunionID"],
        personaID: json["personaID"],
        asistencia: json["asistencia"]
      );

  Map<String, dynamic> toJson() =>
      {
        "reunionID": reunionID,
        "personaID": personaID,
        "asistencia": asistencia
      };
}