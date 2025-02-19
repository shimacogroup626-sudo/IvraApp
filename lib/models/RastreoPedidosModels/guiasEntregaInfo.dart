import 'dart:convert';

List<GuiaEntregaInfo> guiaEntregaInfoFromJson(String str) =>
    List<GuiaEntregaInfo>.from(json.decode(str).map((x) => GuiaEntregaInfo.fromJson(x)));

String guiaEntregaInfoToJson(List<GuiaEntregaInfo> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class GuiaEntregaInfo {
  GuiaEntregaInfo({
    required this.guiaDeEntrega_DetailsID,
    required this.numero,
    required this.nombre,
    required this.statusEntrega,
    required this.tipo
  });
  String guiaDeEntrega_DetailsID;
  int numero;
  String? nombre;
  String? statusEntrega;
  int? tipo;
  factory GuiaEntregaInfo.fromJson(Map<String, dynamic> json) =>
      GuiaEntregaInfo(
          guiaDeEntrega_DetailsID: json["guiaDeEntrega_DetailsID"],
          numero: json["numero"],
          nombre: json["nombre"],
          statusEntrega: json["statusEntrega"],
          tipo: json["tipo"]
      );

  Map<String, dynamic> toJson() =>
      {
        "guiaDeEntrega_DetailsID": guiaDeEntrega_DetailsID,
        "numero": numero,
        "nombre": nombre,
        "statusEntrega": statusEntrega,
        "tipo": tipo
      };
}