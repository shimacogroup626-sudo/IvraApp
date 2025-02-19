import 'dart:convert';

List<Tema> temaFromJson(String str) =>
    List<Tema>.from(json.decode(str).map((x) => Tema.fromJson(x)));

String temaToJson(List<Tema> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class Tema {
  Tema({
    required this.reunionID,
    required this.temaID,
    this.isSelected,
    required this.tiempoEstimado,
    required this.tema,
  });

  int? reunionID;
  int? temaID;
  int? isSelected;
  String? tiempoEstimado;
  String? tema;

  factory Tema.fromJson(Map<String, dynamic> json) =>
      Tema(
        reunionID: json["reunionID"],
        temaID: json["temaID"],
        isSelected: json["isSelected"],
        tema: json["tema"],
        tiempoEstimado: json["tiempoEstimado"],
      );

  Map<String, dynamic> toJson() =>
      {
        "reunionID": reunionID,
        "temaID": temaID,
        "isSelected": isSelected,
        "tema": tema,
        "tiempoEstimado": tiempoEstimado,
      };
}