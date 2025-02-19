import 'dart:convert';

List<GuiaEntrega> guiaEntregaFromJson(String str) =>
    List<GuiaEntrega>.from(json.decode(str).map((x) => GuiaEntrega.fromJson(x)));

String guiaEntregaToJson(List<GuiaEntrega> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class GuiaEntrega {
  GuiaEntrega({
    required this.folio,
    required this.entrega,
    required this.modificacionEn,
    required this.fCaptura,
    required this.obs,
    required this.cantidad,
    required this.entregado,
    required this.entregaParcial,
    required this.devuelto,
    required this.guiaDeEntregaID,
    required this.choferID,
    required this.nombreFigura
  });
  int folio;
  String? entrega;
  String? modificacionEn;
  String fCaptura;
  String? obs;
  int cantidad;
  int entregado;
  int entregaParcial;
  int devuelto;
  String guiaDeEntregaID;
  String choferID;
  String nombreFigura;
  factory GuiaEntrega.fromJson(Map<String, dynamic> json) =>
      GuiaEntrega(
          folio: json["folio"],
          entrega: json["entrega"],
          modificacionEn: json["modificacionEn"],
          fCaptura: json["fCaptura"],
          obs: json["obs"],
          cantidad: json["cantidad"],
          entregado: json["entregado"],
          entregaParcial: json["entregaParcial"],
          devuelto: json["devuelto"],
          guiaDeEntregaID: json["guiaDeEntregaID"],
          choferID: json["choferID"],
          nombreFigura: json["nombreFigura"]
      );

  Map<String, dynamic> toJson() =>
      {
        "folio": folio,
        "entrega": entrega,
        "modificacionEn": modificacionEn,
        "fCaptura": fCaptura,
        "obs": obs,
        "cantidad": cantidad,
        "entregado": entregado,
        "entregaParcial": entregaParcial,
        "devuelto": devuelto,
        "guiaDeEntregaID": guiaDeEntregaID,
        "choferID": choferID,
        "nombreFigura": nombreFigura
      };
}