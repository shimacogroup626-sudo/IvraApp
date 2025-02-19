import 'dart:convert';

List<Procedimiento> procedimientoFromJson(String str) =>
    List<Procedimiento>.from(
        json.decode(str).map((x) => Procedimiento.fromJson(x)));

String procedimeintoToJson(List<Procedimiento> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class Procedimiento {
  Procedimiento({
    required this.estado_Clave,
    required this.cliente,
  });

  int estado_Clave;
  String cliente;

  factory Procedimiento.fromJson(Map<String, dynamic> json) => Procedimiento(
        estado_Clave: json["estado_Clave"],
        cliente: json["cliente"],
      );

  Map<String, dynamic> toJson() => {
        "estado_Clave": estado_Clave,
        "cliente": cliente,
      };
}
