import 'dart:convert';

ContenedoresId contenedoresIdFromJson(String str) => ContenedoresId.fromJson(json.decode(str));
String contenedoresIdToJson(ContenedoresId data) => json.encode(data.toJson());

class ContenedoresId {
  String idContenedor;
  String almacenId;
  DateTime fecha;
  String noPedido;
  String noCandado;
  String nomRecibe;
  String nomEtiqueta;
  String placas;
  List<String> detallesRecibir;
  String detallesSalida;
  String ordenCompra;

  ContenedoresId({
    required this.idContenedor,
    required this.almacenId,
    required this.fecha,
    required this.noPedido,
    required this.noCandado,
    required this.nomRecibe,
    required this.nomEtiqueta,
    required this.placas,
    required this.detallesRecibir,
    required this.detallesSalida,
    required this.ordenCompra,
  });

  factory ContenedoresId.fromJson(Map<String, dynamic> json) => ContenedoresId(
    idContenedor: json["idContenedor"],
    almacenId: json["almacenID"],
    fecha: DateTime.parse(json["fecha"]),
    noPedido: json["noPedido"],
    noCandado: json["noCandado"],
    nomRecibe: json["nomRecibe"],
    nomEtiqueta: json["nomEtiqueta"],
    placas: json["placas"],
    detallesRecibir: json["detalles_Recibir"].split(','),
    detallesSalida: json["detalles_Salida"],
    ordenCompra: json["ordenCompra"],
  );

  Map<String, dynamic> toJson() => {
    "idContenedor": idContenedor,
    "almacenID": almacenId,
    "fecha": fecha.toIso8601String(),
    "noPedido": noPedido,
    "noCandado": noCandado,
    "nomRecibe": nomRecibe,
    "nomEtiqueta": nomEtiqueta,
    "placas": placas,
    "detalles_Recibir": detallesRecibir.join(','),
    "detalles_Salida": detallesSalida,
    "ordenCompra": ordenCompra,
  };
}
