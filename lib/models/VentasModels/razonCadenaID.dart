import 'dart:convert';

List<RazonCadenaId> razonCadenaIdFromJson(String str) => List<RazonCadenaId>.from(json.decode(str).map((x) => RazonCadenaId.fromJson(x)));

String razonCadenaIdToJson(List<RazonCadenaId> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class RazonCadenaId {
  String razonCadenaId;

  RazonCadenaId({
    required this.razonCadenaId,
  });

  factory RazonCadenaId.fromJson(Map<String, dynamic> json) => RazonCadenaId(
    razonCadenaId: json["razonCadenaId"],
  );

  Map<String, dynamic> toJson() => {
    "razonCadenaId": razonCadenaId,
  };
}