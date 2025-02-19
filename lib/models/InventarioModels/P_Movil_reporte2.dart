import 'dart:convert';

import 'package:http/http.dart';

List<P_Movil_Reporte2> PMovilReporte2FromJson(String str) =>
    List<P_Movil_Reporte2>.from(json.decode(str).map((x) => P_Movil_Reporte2.fromJson(x)));

String pMovilReporte2ToJson(List<P_Movil_Reporte2> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class P_Movil_Reporte2 {
  P_Movil_Reporte2({
    required this.cantidad,
    required this.contenido,
    required this.total_registrado,
    required this.ubicacion,
    required this.estado,
    required this.usuario,
    required this.folio,
    required this.material,
    required this.fecha,
    required this.stocktotal,
    required this.almacen,
    required this.observaciones,
    required this.id_registro,
    required this.horainicio,
    required this.horafin,
    required this.productoId,
    required this.ubicacionId,
    required this.statusConteo,
  });

  String cantidad;
  String contenido;
  String total_registrado;
  String ubicacion;
  String estado;
  String usuario;
  String folio;
  String material;
  String fecha;
  String stocktotal;
  String almacen;
  String observaciones;
  String id_registro;
  String horainicio;
  String horafin;
  String productoId;
  String ubicacionId;
  String statusConteo;

  factory P_Movil_Reporte2.fromJson(Map<String, dynamic> json) => P_Movil_Reporte2(
    cantidad: json["cantidad"],
    contenido: json["contenido"],
    total_registrado: json["total_registrado"],
    ubicacion: json["ubicacion"],
    estado: json["estado"],
    usuario: json["usuario"],
    folio: json["folio"],
    material: json["material"],
    fecha: json["fecha"],
    stocktotal: json["stocktotal"],
    almacen: json["almacen"],
    observaciones: json["observaciones"],
    id_registro: json["id_registro"],
    horainicio: json["horainicio"],
    horafin: json["horafin"],
    productoId: json["productoId"],
    ubicacionId: json["ubicacionId"],
    statusConteo: json["statusConteo"],
  );

  Map<String, dynamic> toJson() => {
    "cantidad": cantidad,
    "contenido": contenido,
    "total_registrado": total_registrado,
    "ubicacion": ubicacion,
    "estado": estado,
    "usuario": usuario,
    "folio": folio,
    "material": material,
    "fecha": fecha,
    "stocktotal": stocktotal,
    "almacen": almacen,
    "observaciones": observaciones,
    "id_registro": id_registro,
    "horainicio": horainicio,
    "horafin": horafin,
    "productoId": productoId,
    "ubicacionId": ubicacionId,
    "statusConteo": statusConteo,
  };
}