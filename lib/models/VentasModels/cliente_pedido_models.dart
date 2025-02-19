import 'dart:convert';

List<ClientePedido> clientePedidoFromJson(String str) =>
    List<ClientePedido>.from(json.decode(str).map((x) => ClientePedido.fromJson(x)));

String clientePedidoToJson(List<ClientePedido> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class ClientePedido {
  ClientePedido({
    required this.clienteID,
    required this.nombre,
    required this.razonSocial,
     this.direccion,
    required this.formaDePago,
    required this.diasCredito,
    required this.clienteCadenaID,
    required this.saldo,
    required this.limiteCredito,
    this.formaDePago2
  });

  String clienteID;
  String nombre;
  String razonSocial;
  String? direccion;
  int?   formaDePago;
  String?   formaDePago2;
  int    diasCredito;
  String clienteCadenaID;
  double saldo;
  double limiteCredito;

  factory ClientePedido.fromJson(Map<String, dynamic> json) =>
      ClientePedido(
          clienteID: json["clienteID"],
          nombre: json["nombre"],
          razonSocial: json["razonSocial"],
          direccion: json["direccion"],
          formaDePago: json["formaDePago"],
          formaDePago2: json["c_FormaPago"],
          diasCredito: json["diasCredito"],
          clienteCadenaID:json["clienteCadenaID"],
          saldo: json["saldo"],
          limiteCredito: json["limiteCredito"]
      );

  Map<String, dynamic> toJson() =>
      {
        "clienteID": clienteID,
        "nombre": nombre,
        "razonSocial": razonSocial,
        "direccion": direccion,
        "formaDePago": formaDePago,
        "diasCredito": diasCredito,
        "clienteCadenaID": clienteCadenaID,
        "saldo": saldo,
        "limiteCredito": limiteCredito,
      };
}