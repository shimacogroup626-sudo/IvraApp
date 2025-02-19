import 'dart:convert';

import 'package:flutter/material.dart';

List<ReunionInfo> reunionInfoFromJson(String str) =>
    List<ReunionInfo>.from(json.decode(str).map((x) => ReunionInfo.fromJson(x)));

String reunionInfoToJson(List<ReunionInfo> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class ReunionInfo {
  ReunionInfo({
    required this.reunionID,
    required this.horaInicio,
    required this.horaFin,
    required this.fecha,
    required this.lugar,
    required this.nombreCompleto
  });

  int reunionID;
  String horaInicio;
  String horaFin;
  String fecha;
  String lugar;
  String nombreCompleto;

  factory ReunionInfo.fromJson(Map<String, dynamic> json) =>
      ReunionInfo(
          reunionID: json["reunionID"],
          horaInicio: json["horaInicio"],
          horaFin: json["horaFin"],
          fecha: json["fecha"],
          lugar: json["lugar"],
          nombreCompleto: json["nombreCompleto"]
      );

  Map<String, dynamic> toJson() =>
      {
        "reunionID": reunionID,
        "horaInicio": horaInicio,
        "horaFin": horaFin,
        "fecha": fecha,
        "lugar": lugar,
        "nombreCompleto": nombreCompleto
      };
}