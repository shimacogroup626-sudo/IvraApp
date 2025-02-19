import 'dart:convert';

List<GuiaObtenerCliente> guiaObtenerClienteFromJson(String str) =>
    List<GuiaObtenerCliente>.from(json.decode(str).map((x) => GuiaObtenerCliente.fromJson(x)));

String guiaObtenerClienteToJson(List<GuiaObtenerCliente> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class GuiaObtenerCliente {
  GuiaObtenerCliente({
    required this.nombreCliente,
    required this.subTotal,
    required this.enviarNombre
  });
  String nombreCliente;
  double subTotal;
  String? enviarNombre;
  factory GuiaObtenerCliente.fromJson(Map<String, dynamic> json) =>
      GuiaObtenerCliente(
          nombreCliente: json["nombreCliente"],
          subTotal: json["subTotal"],
          enviarNombre: json["enviarNombre"]
      );

  Map<String, dynamic> toJson() =>
      {
        "nombreCliente": nombreCliente,
        "subTotal": subTotal,
        "enviarNombre": enviarNombre
      };
}