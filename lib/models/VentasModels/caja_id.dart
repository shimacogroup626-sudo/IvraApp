import 'dart:convert';

List<CajaId> cajaIdFromJson(String str) => List<CajaId>.from(json.decode(str).map((x) => CajaId.fromJson(x)));

String cajaIdToJson(List<CajaId> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class CajaId {
  String nombre;
  bool status;
  String cajaId;

  CajaId({
    required this.nombre,
    required this.status,
    required this.cajaId,
  });

  factory CajaId.fromJson(Map<String, dynamic> json) => CajaId(
    nombre: json["nombre"],
    status: json["status"],
    cajaId: json["cajaId"],
  );

  Map<String, dynamic> toJson() => {
    "nombre": nombre,
    "status": status,
    "cajaId": cajaId,
  };
}