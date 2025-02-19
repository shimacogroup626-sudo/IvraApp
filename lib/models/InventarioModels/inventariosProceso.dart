import 'dart:convert';

List<InventariosProceso> inventariosProcesoFromJson(String str) =>
    List<InventariosProceso>.from(json.decode(str).map((x) =>InventariosProceso.fromJson(x)));

String inventariosProcesoToJson(List<InventariosProceso> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class InventariosProceso {
  InventariosProceso({
    required this.folio,
    required this.fecha,
    this.fechaInicio2,
    required this.usuario,
    required this.material,
    required this.total_registrado,
    required this.stockTotal,
    required this.almacen,
    required this.bloqueado,
    required this.statusConteo,
    required this.productoID,
    required this.estadoMercancia
  });

  String folio;
  String fecha;
  String? fechaInicio2;
  String usuario;
  String material;
  double total_registrado;
  double stockTotal;
  String almacen;
  bool bloqueado;
  int statusConteo;
  String productoID;
  int estadoMercancia;


  factory InventariosProceso.fromJson(Map<String, dynamic> json) =>
      InventariosProceso(
          folio: json["folio"],
          fecha: json["fecha"],
          fechaInicio2: json["fechaInicio2"],
          usuario: json["usuario"],
          material: json["material"],
          total_registrado: json["total_registrado"],
          stockTotal: json["stockTotal"],
          almacen: json["almacen"],
          bloqueado: json["bloqueado"],
          statusConteo: json["statusConteo"],
          productoID: json["productoID"],
          estadoMercancia: json["estadoMercancia"]
      );

  Map<String, dynamic> toJson() =>
      {
        "folio":folio,
        "fecha": fecha,
        "fechaInicio2": fechaInicio2,
        "usuario": usuario,
        "material": material,
        "total_registrado": total_registrado,
        "stockTotal": stockTotal,
        "almacen": almacen,
        "bloqueado": bloqueado,
        "statusConteo": statusConteo,
        "productoID": productoID,
        "estadoMercancia": estadoMercancia,
      };
}