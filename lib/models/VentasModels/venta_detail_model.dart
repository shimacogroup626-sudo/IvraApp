// To parse this JSON data, do
//
//     final ventaDetails = ventaDetailsFromJson(jsonString);

import 'package:meta/meta.dart';
import 'dart:convert';

List<VentaDetails> ventaDetailsFromJson(String str) =>
    List<VentaDetails>.from(json.decode(str).map((x) => VentaDetails.fromJson(x)));

String ventaDetailsToJson(List<VentaDetails> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class VentaDetails {
  String comprasDetailsId;
  String comprasId;
  String codigo;
  String productoId;
  String nombre;
  double precio;
  double p1;
  String unidadId;
  String unidadMedida;
  String fCaptura;
  String? cliente;
  String? entregarA;
  int piezas;
  int numero;
  String moneda;
  String referencia;
  String razonSocial;
  String enviarNombre;
  int etapa;
  String enviarDireccion;

  VentaDetails({
    required this.comprasDetailsId,
    required this.comprasId,
    required this.codigo,
    required this.productoId,
    required this.nombre,
    required this.precio,
    required this.p1,
    required this.unidadId,
    required this.unidadMedida,
    required this.fCaptura,
    this.cliente,
    this.entregarA,
    required this.piezas,
    required this.numero,
    required this.moneda,
    required this.referencia,
    required this.razonSocial,
    required this.enviarNombre,
    required this.etapa,
    required this.enviarDireccion,
  });

  factory VentaDetails.fromJson(Map<String, dynamic> json) => VentaDetails(

    comprasDetailsId: json["compras_detailsID"],
    comprasId: json["comprasID"],
    codigo: json["codigo"],
    productoId: json["productoID"],
    nombre: json["nombre"],
    precio: json["precio"],
    p1: json["p1"],
    unidadId: json["unidadID"],
    unidadMedida: json["unidadMedida"],
    fCaptura: json["fCaptura"],
    cliente: json["cliente"],
    entregarA: json["entregar_a"],
    piezas: json["piezas"],
    numero: json["numero"],
    moneda: json["moneda"],
    referencia: json["referencia"],
    razonSocial: json["razonSocial"],
    enviarNombre: json["enviarNombre"],
    etapa: json["etapa"],
    enviarDireccion: json["enviarDireccion"],
  );

  Map<String, dynamic> toJson() => {
    "compras_detailsID": comprasDetailsId,
    "comprasID": comprasId,
    "codigo": codigo,
    "productoID": productoId,
    "nombre": nombre,
    "precio": precio,
    "p1": p1,
    "unidadID": unidadId,
    "unidadMedida": unidadMedida,
    "fCaptura": fCaptura,
    "cliente": cliente,
    "entregar_a": entregarA,
    "piezas": piezas,
    "numero": numero,
    "moneda": moneda,
    "referencia": referencia,
    "razonSocial": razonSocial,
    "enviarNombre": enviarNombre,
    "etapa": etapa,
    "enviarDireccion": enviarDireccion,
  };
}
