import 'dart:convert';
import 'dart:ffi';

List<CompraDetail> compraDetailFromJson(String str) =>
    List<CompraDetail>.from(json.decode(str).map((x) => CompraDetail.fromJson(x)));

String compraDetailToJson(List<CompraDetail> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class CompraDetail {
  CompraDetail({
    required this.comprasId,
    required this.codigo,
    required this.productoID,
    required this.nombreProducto,
    required this.unidadID,
    required this.unidad,
    required this.fCaptura,
    required this.renglon,
    required this.precio,
    required this.cantidad
  });

  String comprasId;
  String codigo;
  String productoID;
  String nombreProducto;
  String unidadID;
  String unidad;
  String fCaptura;
  int renglon;
  double precio;
  double cantidad;

  factory CompraDetail.fromJson(Map<String, dynamic> json) =>
      CompraDetail(
          comprasId: json["comprasId"],
          codigo: json["codigo"],
          productoID: json["productoID"],
          nombreProducto: json["nombreProducto"],
          unidadID: json["unidadID"],
          unidad: json["unidad"],
          fCaptura: json["fCaptura"],
          renglon: json["renglon"],
          precio: json["precio"],
          cantidad: json["cantidad"]
      );

  Map<String, dynamic> toJson() =>
      {
        "comprasId": comprasId,
        "codigo": codigo,
        "productoID": productoID,
        "nombreProducto": nombreProducto,
        "unidadID": unidadID,
        "unidad": unidad,
        "fCaptura": fCaptura,
        "renglon": renglon,
        "precio": precio,
        "cantidad": cantidad
      };
}