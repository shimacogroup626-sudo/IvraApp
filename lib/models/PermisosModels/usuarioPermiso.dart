import 'dart:convert';

List<UsuarioPermiso> usuarioPermisoFromJson(String str) =>
    List<UsuarioPermiso>.from(json.decode(str).map((x) => UsuarioPermiso.fromJson(x)));

String usuarioPermisoToJson(List<UsuarioPermiso> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class UsuarioPermiso {
  UsuarioPermiso({
    required this.IDPermiso,
    required this.IDUsuario,
    required this.IDUsuario_Permiso,
  });

  String? IDPermiso;
  String? IDUsuario;
  String? IDUsuario_Permiso;

  factory UsuarioPermiso.fromJson(Map<String, dynamic> json) =>
      UsuarioPermiso(
          IDPermiso: json["idPermiso"],
          IDUsuario: json["idUsuario"],
          IDUsuario_Permiso: json["idUsuario_Permiso"]
      );

  Map<String, dynamic> toJson() =>
      {
        "idPermiso": IDPermiso,
        "idUsuario": IDUsuario,
        "idUsuario_Permiso": IDUsuario_Permiso
      };
}