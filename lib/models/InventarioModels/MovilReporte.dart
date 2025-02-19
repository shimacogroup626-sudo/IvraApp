import 'dart:convert';

List<MovilReporte> movilReporteFromJson(String str) =>
    List<MovilReporte>.from(json.decode(str).map((x) => MovilReporte.fromJson(x)));

String movilReporteToJson(List<MovilReporte> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class MovilReporte {
  MovilReporte({
    this.codigoUnico,
    required this.cantidad,
    required this.ubicacion,
    required this.observaciones,
    required this.estado,
    required this.usuario,
    required this.folio,
    required this.material,
    this.fecha,
    this.bloqueado,
    this.pausado,
    this.stockTotal,
    this.almacen,
    this.total_Registrado,
    this.idRegistro,
    this.horainicio,
    this.horafin,
    this.terminado,
    this.historico,
    this.productoID,
    this.ubicacionID,
    this.status,
    this.folioAjuste,
    this.renglon,
    this.statusConteo,
    this.fechaInicio2,
    this.fechaFin2,
    this.horaFin2,
  });

  int? codigoUnico;
  double cantidad;
  String ubicacion;
  String observaciones;
  String estado;
  String usuario;
  String folio;
  String material;
  String? fecha;
  String? bloqueado;
  String? pausado;
  double? stockTotal;
  String? almacen;
  double? total_Registrado;
  String? idRegistro;
  String? horainicio;
  String? horafin;
  String? terminado;
  int? historico;
  String? productoID;
  String? ubicacionID;
  int? status;
  int? folioAjuste;
  int? renglon;
  int? statusConteo;
  String? fechaInicio2;
  String? fechaFin2;
  String? horaFin2;

  factory MovilReporte.fromJson(Map<String, dynamic> json) => MovilReporte(
    codigoUnico: json["codigo_unico"],
    cantidad: json["cantidad"],
    ubicacion: json["ubicacion"],
    observaciones: json["observaciones"],
    estado: json["estado"],
    usuario: json["usuario"],
    folio: json["folio"],
    material: json["material"],
    fecha: json["fecha"],
    bloqueado: json["bloqueado"],
    pausado: json["pausado"],
    stockTotal: json["stockTotal"],
    almacen: json["almacen"],
    total_Registrado: json["total_registrado"],
    idRegistro: json["id_registro"],
    horainicio: json["horainicio"],
    horafin: json["horafin"],
    terminado: json["terminado"],
    historico: json["historico"],
    productoID: json["productoID"],
    ubicacionID: json["ubicacionID"],
    status: json["status"],
    folioAjuste: json["folioAjuste"],
    renglon: json["renglon"],
    statusConteo: json["statusConteo"],
    fechaInicio2: json["fechaInicio_2"],
    fechaFin2: json["fechaFin_2"],
    horaFin2: json["horaFin_2"],
  );

  Map<String, dynamic> toJson() => {
    "Codigo_unico": codigoUnico,
    "Cantidad": cantidad,
    "Ubicacion": ubicacion,
    "Observaciones": observaciones,
    "Estado": estado,
    "Usuario": usuario,
    "Folio": folio,
    "Material": material,
    "Fecha": fecha,
    "Bloqueado": bloqueado,
    "Pausado": pausado,
    "StockTotal": stockTotal,
    "Almacen": almacen,
    "Total_registrado": total_Registrado,
    "Id_registro": idRegistro,
    "horainicio": horainicio,
    "horafin": horafin,
    "Terminado": terminado,
    "historico": historico,
    "ProductoID": productoID,
    "UbicacionID": ubicacionID,
    "Status": status,
    "FolioAjuste": folioAjuste,
    "Renglon": renglon,
    "statusConteo": statusConteo,
    "fechaInicio_2": fechaInicio2,
    "fechaFin_2": fechaFin2,
    "horaFin_2": horaFin2
  };
}
