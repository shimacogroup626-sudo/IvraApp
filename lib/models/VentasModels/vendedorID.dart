import 'dart:convert';

List<VendedorID> vendedorIDFromJson(String str) =>
    List<VendedorID>.from(json.decode(str).map((x) => VendedorID.fromJson(x)));

String vendedorIDToJson(List<VendedorID> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class VendedorID {
  VendedorID({
    required this.vendedorID
  });

  String vendedorID;

  factory VendedorID.fromJson(Map<String, dynamic> json) =>
      VendedorID(
          vendedorID: json["vendedorID"]
      );

  Map<String, dynamic> toJson() =>
      {
        "vendedorID": vendedorID
      };
}