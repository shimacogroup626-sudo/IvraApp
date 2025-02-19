import 'dart:convert';

import 'package:flutter/material.dart';

List<Reunion> reunionFromJson(String str) =>
    List<Reunion>.from(json.decode(str).map((x) => Reunion.fromJson(x)));

String reunionToJson(List<Reunion> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class Reunion {
  Reunion({
    required this.reunionID,
    required this.horaInicio,
    required this.horaFin,
    required this.fecha,
    required this.proximaFecha,
    required this.lugarID,
    required this.empleadoID
  });

  int reunionID;
  /*TimeOfDay horaInicio;
  TimeOfDay horaFin;
  DateTime fecha;
  DateTime proximaFecha;*/
  String horaInicio;
  String horaFin;
  String fecha;
  String? proximaFecha;
  int lugarID;
  String empleadoID;

  factory Reunion.fromJson(Map<String, dynamic> json) =>
      Reunion(
          reunionID: json["reunionID"],
          horaInicio: json["horaInicio"],
          horaFin: json["horaFin"],
          fecha: json["fecha"],
          proximaFecha: json["proximaFecha"],
          lugarID: json["lugarID"],
          empleadoID: json["empleadoID"]
      );

  Map<String, dynamic> toJson() =>
      {
        "reunionID": reunionID,
        "horaInicio": horaInicio,
        "horaFin": horaFin,
        "fecha": fecha,
        "proximaFecha": proximaFecha,
        "lugarID": lugarID,
        "empleadoID": empleadoID
      };
}