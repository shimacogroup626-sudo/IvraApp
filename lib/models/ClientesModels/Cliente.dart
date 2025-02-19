import 'dart:convert';

List<Cliente> clienteFromJson(String str) =>
    List<Cliente>.from(json.decode(str).map((x) => Cliente.fromJson(x)));

String clienteToJson(List<Cliente> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class Cliente {
  Cliente({
    required this.clienteID,
    required this.nombre,
    required this.saldo,
    required this.limiteCredito
  });

  String clienteID;
  String nombre;
  double saldo;
  double limiteCredito;

  factory Cliente.fromJson(Map<String, dynamic> json) =>
      Cliente(
          clienteID: json["clienteID"],
          nombre: json["nombre"],
          saldo: json["saldo"],
          limiteCredito: json["limiteCredito"]
      );

  Map<String, dynamic> toJson() =>
      {
        "clienteID": clienteID,
        "nombre": nombre,
        "saldo": saldo,
        "limiteCredito": limiteCredito
      };
}