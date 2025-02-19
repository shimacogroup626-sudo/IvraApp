import 'dart:convert';

List<CrearCompra> crearCompraFromJson(String str) =>
    List<CrearCompra>.from(json.decode(str).map((x) => CrearCompra.fromJson(x)));

String crearCompraToJson(List<CrearCompra> data ) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class CrearCompra {
CrearCompra({

  required this.empresaId,
  required this.documentoId,
  required this.etapa,
  required this.fechaRegistro,
  required this.clienteId,
  required this.clienteNombre,
  required this.vendedorId,
  required this.direccionEntrega,
  required this.total,
  required this.usuarioId,
  required this.tipoDocumento,
  required this.tipoPedido,
  required this.observaciones,
  required this.fechaEntrega,
  required this.almacenId,
  required this.cajaId,
  required this.monedaId,
  required this.razonCadenaId,
  required this.piezas,
  required this.valorSat,
  required this.super2,
  required this.diasCredito
} );

  final String empresaId;
  final String documentoId;
  final String etapa;
  final String fechaRegistro;
  final String clienteId;
  final String clienteNombre;
  final String vendedorId;
  final String direccionEntrega;
  final String total;
  final String usuarioId;
  final String tipoDocumento;
  final String tipoPedido;
  final String observaciones;
  final String fechaEntrega;
  final String almacenId;
  final String cajaId;
  final String monedaId;
  final String razonCadenaId;
  final String piezas;
  final String valorSat;
  final int super2;
  final int diasCredito;


  factory CrearCompra.fromJson( Map< String, dynamic> json  ) =>
          CrearCompra(
          empresaId: json["empresaID"],
          documentoId: json["documentoID"],
          etapa: json["etapa"],
          fechaRegistro: json["fechaRegistro"],
          clienteId:  json ["clienteID"],
          clienteNombre: json["clienteNombre"],
          vendedorId:   json["vendedorID"],
          direccionEntrega: json["direccionEntrega"],
          total:  json["total"],
          usuarioId:  json["usuarioId"],
          tipoDocumento: json["tipoDocumento"],
          tipoPedido:   json["tipoPedido"],
          observaciones: json["observaciones"],
          fechaEntrega: json["fechaEntrega"],
          almacenId:  json["almacenId"],
          cajaId:   json["cajaId"],
          monedaId: json["monedaId"],
          razonCadenaId: json["razonCadena"],
            piezas: json["piezas"],
            valorSat: json["valorSat"],
            super2: json["super2"],
            diasCredito: json["diasCredito"],
      );



  Map<String, dynamic> toJson()  =>
{
  "empresaID": empresaId,
  "documentoId": documentoId,
  "etapa": etapa,
  "fechaRegistro": fechaRegistro,
  "clienteId": clienteId,
  "clienteNombre": clienteNombre,
  "vendedorId": vendedorId,
  "direccionEntrega": direccionEntrega,
  "total": total,
  "usuarioId": usuarioId,
  "tipodocumento": tipoDocumento,
  "tipoPedido": tipoPedido,
  "observaciones": observaciones,
  "fechaEntrega": fechaEntrega,
  "almacenId": almacenId,
  "cajaId": cajaId,
  "monedaId": monedaId,
  "razonCadenaId":razonCadenaId,
  "piezas":piezas,
  "valorSat":valorSat,
  "super2":super2,
  "diasCredito":diasCredito,
};
}