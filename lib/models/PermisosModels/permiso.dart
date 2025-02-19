import 'dart:convert';

List<Permiso> permisoFromJson(String str) =>
    List<Permiso>.from(json.decode(str).map((x) => Permiso.fromJson(x)));

String permisoToJson(List<Permiso> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class Permiso {
  Permiso({
    required this.IDPermiso,
    required this.nombrePermiso,
    required this.area,
    required this.descripcion
  });

  String? IDPermiso;
  String? nombrePermiso;
  String area;
  String descripcion;

  factory Permiso.fromJson(Map<String, dynamic> json) =>
      Permiso(
        IDPermiso: json["idPermiso"],
        nombrePermiso: json["nombrePermiso"],
        area: json["area"],
        descripcion: json["descripcion"]
      );

  Map<String, dynamic> toJson() =>
      {
        "idPermiso": IDPermiso,
        "nombrePermiso": nombrePermiso,
        "area": area,
        "descripcion": descripcion
      };
}