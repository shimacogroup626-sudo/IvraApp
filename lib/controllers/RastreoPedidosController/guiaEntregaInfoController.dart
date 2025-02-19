//Clase controlador para guias de entrega
 //Fabrizio Moreno Mejia
 //Fecha de creación: 15/12/2023
 //Contacto: fabriziomm2001@gmail.com

 import 'package:flutter/cupertino.dart';
 import 'package:http/http.dart' as http;
import 'package:ivra_app/models/RastreoPedidosModels/guiasEntregaInfo.dart';
 import '../../widgets/constants.dart';

 const urlapi = url;
 class GuiasEntregaInfoProvider with ChangeNotifier {

   GuiasEntregaInfoProvider() {
     //getPermisos();
   }

   Future<List<GuiaEntregaInfo>> getGuiasEntregaInfo(String id) async {
     List<GuiaEntregaInfo> listGuiaEntregas = [];
     final url1 = Uri.http(urlapi, ivra + 'api/GuiaEntregasInfo/' + id);
     final response = await http.get(url1, headers: {
       "Access-Control-Allow-Origin": "*",
       "Access-Control-Allow-Credentials": "true",
       'Content-type': 'application/json',
       'Accept': 'application/json'
     });

     if (response.statusCode == 200) {
       listGuiaEntregas = guiaEntregaInfoFromJson(response.body);
     } else {
       print('*Error en la solicitud*: ${response.statusCode}');
     }
     return listGuiaEntregas;
   }
 }