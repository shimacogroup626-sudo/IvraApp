import 'dart:convert';

List<EditarPedido> editarPedidoFromJson(String str) => List<EditarPedido>.from(json.decode(str).map((x) => EditarPedido.fromJson(x)));

String editarPedidoToJson(List<EditarPedido> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class EditarPedido {
  String comprasId;
  String comprasDetailsId;
  String codigo;
  String productoId;
  double precio;
  double cantidad;
  double total;
  String producto;
  String unidadId;
  int renglon;
  double totalTotal;
  int tipoFactura;
  String tipoPedido;
  String tipoDocumento;
  String pagoSat;
  String observaciones;

  EditarPedido({
    required this.comprasId,
    required this.comprasDetailsId,
    required this.codigo,
    required this.productoId,
    required this.precio,
    required this.cantidad,
    required this.total,
    required this.producto,
    required this.unidadId,
    required this.renglon,
    required this.totalTotal,
    required this.tipoFactura,
    required this.tipoPedido,
    required this.tipoDocumento,
    required this.pagoSat,
    required this.observaciones,
  });

  factory EditarPedido.fromJson(Map<String, dynamic> json) => EditarPedido(
    comprasId: json["comprasID"],
    comprasDetailsId: json["comprasDetailsID"],
    codigo: json["codigo"],
    productoId: json["productoID"],
    precio: json["precio"],
    cantidad: json["cantidad"],
    total: json["total"],
    producto: json["producto"],
    unidadId: json["unidadID"],
    renglon: json["renglon"],
    totalTotal: json["totalTotal"],
    tipoFactura: json["tipoFactura"],
    tipoPedido: json["tipoPedido"],
    tipoDocumento: json["tipoDocumento"],
    pagoSat: json["pagoSAT"],
    observaciones: json["observaciones"],
  );

  Map<String, dynamic> toJson() => {
    "comprasID": comprasId,
    "comprasDetailsID": comprasDetailsId,
    "codigo": codigo,
    "productoID": productoId,
    "precio": precio,
    "cantidad": cantidad,
    "total": total,
    "producto": producto,
    "unidadID": unidadId,
    "renglon": renglon,
    "totalTotal": totalTotal,
    "tipoFactura": tipoFactura,
    "tipoPedido": tipoPedido,
    "tipoDocumento": tipoDocumento,
    "pagoSAT": pagoSat,
    "observaciones": observaciones,
  };
}
