import 'dart:convert';

List<Lugar> lugarFromJson(String str) =>
    List<Lugar>.from(json.decode(str).map((x) => Lugar.fromJson(x)));

String lugarToJson(List<Lugar> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class Lugar {
  Lugar({
    required this.estado,
    required this.lugar,
    required this.lugarID,
  });

  bool estado;
  String lugar;
  int lugarID;
  factory Lugar.fromJson(Map<String, dynamic> json) =>
      Lugar(
        estado: json["estado"],
        lugar: json["lugar"],
        lugarID: json["lugarID"],
      );

  Map<String, dynamic> toJson() =>
      {
        "estado": estado,
        "lugar": lugar,
        "lugarID": lugarID,
      };
}