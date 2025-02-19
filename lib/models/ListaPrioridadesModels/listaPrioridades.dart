import 'dart:convert';

List<Prioridad> prioridadFromJson(String str) =>
    List<Prioridad>.from(json.decode(str).map((x) => Prioridad.fromJson(x)));

String prioridadToJson(List<Prioridad> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class Prioridad {
  String cliente;
  String serie;
  int pedido;
  DateTime entrega;
  String referencia;

  Prioridad({
    required this.cliente,
    required this.serie,
    required this.pedido,
    required this.entrega,
    required this.referencia,
  });

  factory Prioridad.fromJson(Map<String, dynamic> json) => Prioridad(
    cliente: json["cliente"],
    serie: json["serie"],
    pedido: json["pedido"],
    entrega: DateTime.parse(json["entrega"]),
    referencia: json["referencia"],
  );

  Map<String, dynamic> toJson() => {
    "cliente": cliente,
    "serie": serie,
    "pedido": pedido,
    "entrega": entrega.toIso8601String(),
    "referencia": referencia,
  };
}
