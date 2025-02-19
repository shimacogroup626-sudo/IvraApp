import 'dart:convert';

List<RutaID> rutaIDFromJson(String str) =>
    List<RutaID>.from(json.decode(str).map((x) => RutaID.fromJson(x)));

String rutaIDToJson(List<RutaID> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class RutaID {
  RutaID({
    required this.rutaID
  });
  String rutaID;
  factory RutaID.fromJson(Map<String, dynamic> json) =>
      RutaID(
          rutaID: json["rutaID"]
      );

  Map<String, dynamic> toJson() =>
      {
        "rutaID": rutaID
      };
}