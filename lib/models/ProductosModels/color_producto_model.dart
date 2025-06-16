import 'dart:convert';

List<ColorProducto> colorProductoFromJson(String str) => List<ColorProducto>.from(json.decode(str).map((x) => ColorProducto.fromJson(x)));

String colorProductoToJson(List<ColorProducto> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class ColorProducto {
  String colorId;
  String nombre;
  String grupoId;
  bool status;

  ColorProducto({
    required this.colorId,
    required this.nombre,
    required this.grupoId,
    required this.status,
  });

  factory ColorProducto.fromJson(Map<String, dynamic> json) => ColorProducto(
    colorId: json["colorId"],
    nombre: json["nombre"],
    grupoId: json["grupoId"],
    status: json["status"],
  );

  Map<String, dynamic> toJson() => {
    "colorId": colorId,
    "nombre": nombre,
    "grupoId": grupoId,
    "status": status,
  };
}
