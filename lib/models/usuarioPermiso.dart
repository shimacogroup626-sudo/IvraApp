import 'dart:convert';

List<UsuarioPermiso> usuarioPermisoFromJson(String str) =>
    List<UsuarioPermiso>.from(json.decode(str).map((x) => UsuarioPermiso.fromJson(x)));

String usuarioPermisoToJson(List<UsuarioPermiso> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class UsuarioPermiso {
  UsuarioPermiso({
    required this.idUsuario_Permiso,
    required this.idPermiso,
    required this.idUsuario,
  });

  String idUsuario_Permiso;
  String idPermiso;
  String idUsuario;

  factory UsuarioPermiso.fromJson(Map<String, dynamic> json) =>
      UsuarioPermiso(
        idUsuario_Permiso: json["idUsuario_Permiso"],
        idPermiso: json["idPermiso"],
        idUsuario: json["idUsuario"],
      );

  Map<String, dynamic> toJson() =>
      {
        "idUsuario_Permiso": idUsuario_Permiso,
        "idPermiso": idPermiso,
        "idUsuario": idUsuario,
      };
}