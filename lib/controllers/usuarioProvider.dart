import 'dart:convert';

import 'package:ivra_app/widgets/constants.dart';
import 'package:ivra_app/models/usuario.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

const urlapi = url;
const waitTime1 = waitTime;

class UsuarioProvider with ChangeNotifier {
  String usuario = "";
  String usuario1 = "";
  String contrasea = "";
  String nombre_Completo = "";
  String area = "";

  List<Usuario> usuarios = [];

  UsuarioProvider() {
    //getUsuarios();
  }

  getUsuarios() async {
    final url1 = Uri.http(urlapi, ivra+'api/Usuario');
    final resp = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });

    final response = usuarioFromJson(resp.body);
    usuarios = response;
    notifyListeners();
  }
  Future<List<Usuario>> getUsuariosAdmin() async {
    List<Usuario> usuarios = [];
    final url1 = Uri.http(urlapi, ivra+'api/Usuario');
    const int maxAttempts = 3;
    int attempts = 0;

    while (attempts < maxAttempts) {
      try {
        final response = await http.get(url1, headers: {
          'Content-type': 'application/json',
          'Accept': 'application/json'
        }).timeout(const Duration(seconds: 10));

        if (response.statusCode == 200) {
          usuarios = usuarioFromJson(response.body.toString());
          return usuarios;
        } else {
          attempts++;
          if (attempts >= maxAttempts) {
            print('*Error en la solicitud*: ${response.statusCode}');
            return usuarios;
          }
        }
      } catch (e) {
        print('Error al enviar la solicitud: $e');
        attempts++;
        if (attempts >= maxAttempts) {
          return usuarios;
        }
      }
      await Future.delayed(const Duration(seconds: waitTime1));
    }
    return usuarios;
  }

  String getNombreCompleto(String usuario1) {
    Usuario usuario = usuarios.firstWhere((e) => e.usuario == usuario1);
    return usuario.nombre_Completo;
  }

  String getArea(String usuario1) {
    Usuario usuario = usuarios.firstWhere((e) => e.usuario == usuario1);
    return usuario.area;
  }

  Future<void> guardarUsuario(Usuario usuario) async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.setString("user", usuario.usuario);
    await preferences.setString("pass", usuario.contrasea);
    await preferences.setString("area", usuario.area);
    await preferences.setString("idUser", usuario.idUsuario!);
    await preferences.setString("nombreCompleto", usuario.nombre_Completo);
  }
  Future<String?> obtenerNombreCompletoUsuarioGuardado() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();

    // Obtener el nombre completo del usuario guardado desde SharedPreferences
    return preferences.getString("nombreCompleto");
  }

  Future<Usuario?> getUsuario() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    Usuario? usuario;
    final String user = preferences.getString("user") ?? "";
    if(user!= ""){
      final String contrasea = preferences.getString("pass") ?? "";
      final String usuarioId = preferences.getString("idUser") ?? "";
      final String area = preferences.getString("area") ?? "";
      final String nombreCompleto = preferences.getString("nombreCompleto") ?? "";
      usuario = new Usuario(idUsuario: usuarioId, contrasea: contrasea, usuario: user, nombre_Completo: nombreCompleto, area: area);
    }
    return usuario;
  }
  Future<String> getUsuarioNombre() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    final String user = await preferences.getString("nombreCompleto") ?? "";

    return user;
  }
  Future<void> borrarUsuario() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.remove("user");
    await preferences.remove("pass");
    await preferences.remove("area");
    await preferences.remove("idUser");
    await preferences.remove("nombreCompleto");
  }
  Future<Usuario?> getUsuarioWS(String user, String contrasena) async {
    Usuario? usuario;

    final url1 = Uri.http(urlapi, ivra + 'api/usuario/Login', {

      'username': '$user',
      'password': '$contrasena',
    });
    print('URL: $url1');
    final response = await http.get(url1, headers: {
      'Content-type': 'application/json',
      'Accept': 'application/json'
    }).timeout(const Duration(seconds: 10));
    if (response.statusCode == 200) {
      usuario = usuarioFromJsonS(response.body.toString());
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return usuario;
  }


  Future<Usuario?> getUsuarioID(String userID) async {
    Usuario? usuario;

    final url1 = Uri.http(urlapi, ivra + 'api/Usuario/' +userID);
    final response = await http.get(url1, headers: {
      'Content-type': 'application/json',
      'Accept': 'application/json'
    }).timeout(const Duration(seconds: 10));
    if (response.statusCode == 200) {
      usuario = usuarioFromJsonS(response.body);
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return usuario;
  }
  Future<bool> postUsuario (Usuario user) async {
    final url = Uri.http(urlapi, ivra+'api/Usuario/Admin');
    if(user.idUsuario == null){
      final resp = await http.post(
        url,
        body: jsonEncode({
          "nombre_Completo": '${user.nombre_Completo}',
          "contraseña": '${user.contrasea}',
          "usuario": '${user.usuario}',
          "area": '${user.area}',
          "idUsuario": null
        }),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );
      if (resp.statusCode == 200 || resp.statusCode == 201) {
        return true;
      }else{
        print(resp.statusCode);
        return false;
      }
    }else{
      final resp = await http.post(
        url,
        body: jsonEncode({
          "nombre_Completo": '${user.nombre_Completo}',
          "contraseña": '${user.contrasea}',
          "usuario": '${user.usuario}',
          "area": '${user.area}',
          "idUsuario": '${user.idUsuario}'
        }),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );
      if (resp.statusCode == 200 || resp.statusCode == 201) {
        return true;
      }else{
        print(resp.statusCode);
        return false;
      }
    }
  }

  Future<bool> deleteUsuario (String idUser) async {
    final url = Uri.http(urlapi, ivra+'api/Usuario/Delete/' + idUser);
    final resp = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
    if (resp.statusCode == 200 || resp.statusCode == 201) {
      return true;
    }else{
      print(resp.statusCode);
      return false;
    }
  }
}
