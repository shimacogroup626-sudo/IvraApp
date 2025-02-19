import 'dart:convert';

List<Area> areaFromJson(String str) =>
    List<Area>.from(json.decode(str).map((x) => Area.fromJson(x)));

String areaToJson(List<Area> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class Area {
  Area({
    required this.IDArea,
    required this.nombre
  });

  String nombre;
  String IDArea;

  factory Area.fromJson(Map<String, dynamic> json) =>
      Area(
          IDArea: json["idArea"],
          nombre: json["nombre"]
      );

  Map<String, dynamic> toJson() =>
      {
        "idArea": IDArea,
        "nombre": nombre
      };
}