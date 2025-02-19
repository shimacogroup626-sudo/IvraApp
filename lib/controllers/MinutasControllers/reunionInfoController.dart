import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:ivra_app/models/MinutasModels/reunionInfo.dart';

import '../../models/MinutasModels/reunion.dart';
import '../../widgets/constants.dart';
import '../../widgets/customSnackBar.dart';

const urlapi = url;
class ReunionInfoProvider with ChangeNotifier {

  List<ReunionInfo> reuniones = [];

  ReunionInfoProvider() {
    //getReunionInfo();
  }

  Future<List<ReunionInfo>> getReunionInfo() async {
    List<ReunionInfo> listReunionInfo = [];
    final url1 = Uri.http(urlapi, ivra + 'api/Minuta_ReunionInfo');
    final response = await http.get(url1, headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Credentials": "true",
      'Content-type': 'application/json',
      'Accept': 'application/json'
    });
    if (response.statusCode == 200) {
      listReunionInfo = reunionInfoFromJson(response.body);
      print("a");
    } else {
      print('*Error en la solicitud*: ${response.statusCode}');
    }
    return listReunionInfo;
  }
}