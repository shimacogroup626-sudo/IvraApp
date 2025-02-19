import 'dart:convert';

List<Acuerdo> acuerdoFromJson(String str) =>
    List<Acuerdo>.from(json.decode(str).map((x) => Acuerdo.fromJson(x)));

String acuerdoToJson(List<Acuerdo> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class Acuerdo {
  Acuerdo({
    required this.reunionID,
    required this.acuerdoID,
    required this.isSelected,
    required this.acuerdo,
    required this.empleado,
    required this.personaID,
    required this.fechaCompromiso,
    this.nombreCompleto
  });

  int? acuerdoID;
  String acuerdo;
  String? empleado;
  int personaID;
  String fechaCompromiso;
  int? reunionID;
  int? isSelected;
  String? nombreCompleto;

  factory Acuerdo.fromJson(Map<String, dynamic> json) =>
      Acuerdo(
        acuerdoID: json["acuerdoID"],
        acuerdo: json["acuerdo"],
        empleado: json["empleado"],
        personaID: json["personaID"],
        fechaCompromiso: json["fechaCompromiso"],
        reunionID: json["reunionID"],
        isSelected: json["isSelected"],
        nombreCompleto: json["nombreCompleto"],
      );

  Map<String, dynamic> toJson() =>
      {
        "reunionID": reunionID,
        "acuerdoID": acuerdoID,
        "acuerdo": acuerdo,
        "isSelected": isSelected,
        "empleado": empleado,
        "personaID": personaID,
        "fechaCompromiso": fechaCompromiso,
        "nombreCompleto": nombreCompleto
      };
}