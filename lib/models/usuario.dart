import 'dart:convert';

List<Usuario> usuarioFromJson(String str) =>
    List<Usuario>.from(json.decode(str).map((x) => Usuario.fromJson(x)));

String usuarioToJson(List<Usuario> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

Usuario usuarioFromJsonS(String str) => Usuario.fromJson(json.decode(str));
class Usuario {
  Usuario({
    required this.idUsuario,
    required this.contrasea,
    required this.usuario,
    required this.nombre_Completo,
    required this.area,
  });

  String contrasea;
  String usuario;
  String? idUsuario;
  String nombre_Completo;
  String area;

  factory Usuario.fromJson(Map<String, dynamic> json) => Usuario(
        idUsuario: json["idUsuario"],
        usuario: json["usuario"],
        contrasea: json["contraseña"],
        nombre_Completo: json["nombre_Completo"],
        area: json["area"],
      );

  Map<String, dynamic> toJson() => {
        "idUsuario": idUsuario,
        "usuario": usuario,
        "contraseña": contrasea,
        "nombre_Completo": nombre_Completo,
        "area": area,
      };
}
