import 'dart:convert';

List<CambiarHistoricosConteo3> cambiarHistoricosConteo3FromJson(String str) =>
    List<CambiarHistoricosConteo3>.from(json.decode(str).map((x) => CambiarHistoricosConteo3.fromJson(x)));

String cambiarHistoricosConteo3ToJson(List<CambiarHistoricosConteo3> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class CambiarHistoricosConteo3 {
  String ubicacion;
  double cantidad;
  String productoId;
  String ubicacionId;

  CambiarHistoricosConteo3({
    required this.ubicacion,
    required this.cantidad,
    required this.productoId,
    required this.ubicacionId,
  });

  factory CambiarHistoricosConteo3.fromJson(Map<String, dynamic> json) => CambiarHistoricosConteo3(
    ubicacion: json["ubicacion"],
    cantidad: json["cantidad"],
    productoId: json["productoID"],
    ubicacionId: json["ubicacionID"],
  );

  Map<String, dynamic> toJson() => {
    "ubicacion": ubicacion,
    "cantidad": cantidad,
    "productoID": productoId,
    "ubicacionID": ubicacionId,
  };
}
