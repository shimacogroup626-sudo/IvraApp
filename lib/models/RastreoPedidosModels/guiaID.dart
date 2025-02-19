import 'dart:convert';

List<GuiaID> guiaIDFromJson(String str) =>
    List<GuiaID>.from(json.decode(str).map((x) => GuiaID.fromJson(x)));

String guiaIDToJson(List<GuiaID> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class GuiaID {
  GuiaID({
    required this.guiaDeEntrega_DetailsID,
    required this.folio
  });
  String guiaDeEntrega_DetailsID;
  int folio;
  factory GuiaID.fromJson(Map<String, dynamic> json) =>
      GuiaID(
          guiaDeEntrega_DetailsID: json["guiaDeEntrega_DetailsID"],
          folio: json["folio"]
      );

  Map<String, dynamic> toJson() =>
      {
        "guiaDeEntrega_DetailsID": guiaDeEntrega_DetailsID,
        "folio": folio
      };
}