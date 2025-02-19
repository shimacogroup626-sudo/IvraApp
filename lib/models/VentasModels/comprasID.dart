import 'dart:convert';

List<ComprasId> comprasIdFromJson(String str) => List<ComprasId>.from(json.decode(str).map((x) => ComprasId.fromJson(x)));

String comprasIdToJson(List<ComprasId> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class ComprasId {
  String comprasId;

  ComprasId({
    required this.comprasId,
  });

  factory ComprasId.fromJson(Map<String, dynamic> json) => ComprasId(
    comprasId: json["comprasID"],
  );

  Map<String, dynamic> toJson() => {
    "comprasID": comprasId,
  };
}