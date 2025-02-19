import 'dart:convert';

List<Pedidos> pedidosFromJson(String str) =>
    List<Pedidos>.from(json.decode(str).map((x) => Pedidos.fromJson(x)));

String pedidosToJson(List<Pedidos> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class Pedidos {
  Pedidos({
    required this.comprasID,
    required this.empresaID,
    required this.documentoID,
    required this.etapa,
    required this.fecha,
    required this.hora,
    required this.numero,
    this.nota,
    required this.clienteID,
    required this.cliente,
    required this.vendedorID,
    required this.vendedor,
    this.entregar_a,
    required this.total,
    required this.usuarioID,
    required this.enviarNombre,
    required this.enviarDireccion,
    required this.referencia,
    required this.productos,
    this.notaID,
  });

  String comprasID;
  String empresaID;
  int documentoID;
  int etapa;
  String fecha;
  String hora;
  int numero;
  int? nota;
  String clienteID;
  String cliente;
  String vendedorID;
  String vendedor;
  String? entregar_a;
  double total;
  String usuarioID;//SILVASOFTID
  String enviarNombre;
  String enviarDireccion;
  String referencia;
  int productos;
  String? notaID;
  factory Pedidos.fromJson(Map<String, dynamic> json) =>
      Pedidos(
          comprasID: json["comprasID"],
          empresaID: json["empresaID"],
          documentoID: json["documentoID"],
          etapa: json["etapa"],
          fecha: json["fecha"],
          hora: json["hora"],
          numero: json["numero"],
          nota: json["nota"],
          clienteID: json["clienteID"],
          cliente: json["cliente"],
          vendedorID: json["vendedorID"],
          vendedor: json["vendedor"],
          entregar_a: json["entregar_a"],
          total: json["total"],
          usuarioID: json["usuarioID"],
          enviarNombre: json["enviarNombre"],
          enviarDireccion: json["enviarDireccion"],
          referencia: json["referencia"],
          productos: json["productos"],
          notaID: json["notaID"]
      );

  Map<String, dynamic> toJson() =>
      {
        "comprasID": comprasID,
        "empresaID": empresaID,
        "documentoID": documentoID,
        "etapa": etapa,
        "fecha": fecha,
        "hora": hora,
        "numero": numero,
        "nota": nota,
        "clienteID": clienteID,
        "cliente": cliente,
        "vendedorID": vendedorID,
        "vendedor": vendedor,
        "entregar_a": entregar_a,
        "total": total,
        "usuarioID": usuarioID,
        "enviarNombre": enviarNombre,
        "enviarDireccion": enviarDireccion,
        "referencia": referencia,
        "productos": productos,
        "notaID": notaID
      };
}