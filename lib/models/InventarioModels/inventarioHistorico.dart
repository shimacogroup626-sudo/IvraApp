

import 'dart:convert';

List<InventarioHistorico> inventarioHistoricoFromJson(String str) => List<InventarioHistorico>.from(json.decode(str).map((x) => InventarioHistorico.fromJson(x)));

String inventarioHistoricoToJson(List<InventarioHistorico> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class InventarioHistorico {
  String folio;
  String fechaInicio;
  String hInicio;
  String fechaFin;
  String hfin;
  String fechaInicio2;
  String hInicio2;
  String fechaFin2;
  String hfin2;
  String almacen;
  String material;
  int claveProducto;
  int entradas;
  int estadoMercancia;
  double stockTotal;
  double totalRegistrado;

  InventarioHistorico({
    required this.folio,
    required this.fechaInicio,
    required this.hInicio,
    required this.fechaFin,
    required this.hfin,
    required this.fechaInicio2,
    required this.hInicio2,
    required this.fechaFin2,
    required this.hfin2,
    required this.almacen,
    required this.material,
    required this.claveProducto,
    required this.entradas,
    required this.estadoMercancia,
    required this.stockTotal,
    required this.totalRegistrado,
  });

  factory InventarioHistorico.fromJson(Map<String, dynamic> json) => InventarioHistorico(
    folio: json["folio"],
    fechaInicio: json["fechaInicio"],
    hInicio: json["hInicio"],
    fechaFin: json["fechaFin"],
    hfin: json["hfin"],
    fechaInicio2: json["fechaInicio2"],
    hInicio2: json["hInicio2"],
    fechaFin2: json["fechaFin2"],
    hfin2: json["hfin2"],
    almacen: json["almacen"],
    material: json["material"],
    claveProducto: json["claveProducto"],
    entradas: json["entradas"],
    estadoMercancia: json["estadoMercancia"],
    stockTotal: json["stockTotal"],
    totalRegistrado: json["total_registrado"],
  );

  Map<String, dynamic> toJson() => {
    "folio": folio,
    "fechaInicio": fechaInicio,
    "hInicio": hInicio,
    "fechaFin": fechaFin,
    "hfin": hfin,
    "fechaInicio2": fechaInicio2,
    "hInicio2": hInicio2,
    "fechaFin2": fechaFin2,
    "hfin2": hfin2,
    "almacen": almacen,
    "material": material,
    "claveProducto": claveProducto,
    "entradas": entradas,
    "estadoMercancia": estadoMercancia,
    "stockTotal": stockTotal,
    "total_registrado": totalRegistrado,
  };
}
