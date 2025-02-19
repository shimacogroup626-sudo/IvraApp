import 'dart:convert';

List<ReferenciaEntrega> referenciaEntregaFromJson(String str) =>
    List<ReferenciaEntrega>.from(json.decode(str).map((x) => ReferenciaEntrega.fromJson(x)));

String referenciaEntregaToJson(List<ReferenciaEntrega> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class ReferenciaEntrega {
  ReferenciaEntrega({
    required this.referencia,
    required this.numero,
    required this.documentoID
  });
  String referencia;
  int numero;
  int documentoID;
  factory ReferenciaEntrega.fromJson(Map<String, dynamic> json) =>
      ReferenciaEntrega(
        referencia: json["referencia"],
        numero: json["numero"],
        documentoID: json["documentoID"]
      );

  Map<String, dynamic> toJson() =>
      {
        "referencia": referencia,
        "numero": numero,
        "documentoID": documentoID
      };
}