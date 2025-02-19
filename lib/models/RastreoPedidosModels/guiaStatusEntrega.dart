import 'dart:convert';

List<GuiaStatusEntrega> guiaStatusEntregaFromJson(String str) =>
    List<GuiaStatusEntrega>.from(json.decode(str).map((x) => GuiaStatusEntrega.fromJson(x)));

String guiaStatusEntregaToJson(List<GuiaStatusEntrega> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class GuiaStatusEntrega {
  GuiaStatusEntrega({
    required this.nombreRecibe,
    required this.firmaDigital,
    required this.firmaDigitalServidor,
    required this.statusDeEntrega,
    required this.descripcionEntrega,
    required this.comentarios,
    required this.fechaEntrega,
    required this.horaEntrega,
    required this.enviarNombre,
    required this.descripcion,
    required this.formaPago
  });
  String nombreRecibe;
  String firmaDigital;
  String? firmaDigitalServidor;
  int? statusDeEntrega;
  String? descripcionEntrega;
  String? comentarios;
  String? fechaEntrega;
  String? horaEntrega;
  String? enviarNombre;
  String? descripcion;
  String? formaPago;
  factory GuiaStatusEntrega.fromJson(Map<String, dynamic> json) =>
      GuiaStatusEntrega(
          nombreRecibe: json["nombreRecibe"],
          firmaDigital: json["firmaDigital"],
          firmaDigitalServidor: json["firmaDigitalServidor"],
          statusDeEntrega: json["statusDeEntrega"],
          descripcionEntrega: json["descripcionEntrega"],
          comentarios: json["comentarios"],
          fechaEntrega: json["fechaEntrega"],
          horaEntrega: json["horaEntrega"],
          enviarNombre: json["enviarNombre"],
          descripcion: json["descripcion"],
          formaPago: json["formaPago"]
      );

  Map<String, dynamic> toJson() =>
      {
        "nombreRecibe": nombreRecibe,
        "firmaDigital": firmaDigital,
        "firmaDigitalServidor": firmaDigitalServidor,
        "statusDeEntrega": statusDeEntrega,
        "descripcionEntrega": descripcionEntrega,
        "comentarios": comentarios,
        "fechaEntrega": fechaEntrega,
        "horaEntrega": horaEntrega,
        "enviarNombre": enviarNombre,
        "descripcion": descripcion,
        "formaPago": formaPago
      };
}