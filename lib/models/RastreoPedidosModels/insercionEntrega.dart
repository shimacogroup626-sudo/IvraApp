import 'dart:convert';

List<InsercionEntrega> insercionEntregaFromJson(String str) =>
    List<InsercionEntrega>.from(json.decode(str).map((x) => InsercionEntrega.fromJson(x)));

String insercionEntregaToJson(List<InsercionEntrega> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class InsercionEntrega {
  InsercionEntrega({
    required this.guiaDeEntregaID,
    required this.nombreRecibe,
    required this.statusBoton,
    required this.descripcionEntrega,
    required this.foto,
    required this.firma,
    required this.firmaServidor,
    required this.fotoServidor,
    required this.comentarios,
    required this.importe,
    required this.formaPago
  });
  String guiaDeEntregaID;
  int statusBoton;
  String descripcionEntrega;
  String foto;
  String firma;
  String firmaServidor;
  String fotoServidor;
  String nombreRecibe;
  String comentarios;
  String importe;
  String formaPago;

  factory InsercionEntrega.fromJson(Map<String, dynamic> json) =>
      InsercionEntrega(
          guiaDeEntregaID: json["guiaDeEntregaID"],
          statusBoton: json["statusBoton"],
          descripcionEntrega: json["descripcionEntrega"],
          foto: json["foto"],
          firma: json["firma"],
          firmaServidor: json["firmaServidor"],
          fotoServidor: json["fotoServidor"],
          nombreRecibe: json["nombreRecibe"],
          comentarios: json["comentarios"],
          importe: json["importe"],
          formaPago: json["formaPago"]
      );

  Map<String, dynamic> toJson() =>
      {
        "guiaDeEntregaID": guiaDeEntregaID,
        "statusBoton": statusBoton,
        "descripcionEntrega": descripcionEntrega,
        "foto": foto,
        "firma": firma,
        "firmaServidor": firmaServidor,
        "fotoServidor": fotoServidor,
        "nombreRecibe": nombreRecibe,
        "comentarios": comentarios,
        "importe": importe,
        "formaPago": formaPago
      };
}