import 'dart:convert';

List<FormaPago> formaPagoFromJson(String str) => List<FormaPago>.from(json.decode(str).map((x) => FormaPago.fromJson(x)));

String formaPagoToJson(List<FormaPago> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class FormaPago {
  String cFormaPago;
  String descripcion;

  FormaPago({
    required this.cFormaPago,
    required this.descripcion,
  });

  factory FormaPago.fromJson(Map<String, dynamic> json) => FormaPago(
    cFormaPago: json["c_FormaPago"],
    descripcion: json["descripción"],
  );

  Map<String, dynamic> toJson() => {
    "c_FormaPago": cFormaPago,
    "descripción": descripcion,
  };
}