import 'package:http/http.dart' as http;
import 'package:ivra_app/models/RecepcionModels/videoPantalla.dart';
import 'package:ivra_app/widgets/constants.dart';
import 'package:flutter/widgets.dart';
import 'package:ivra_app/widgets/customSnackBar.dart';
import 'dart:convert';
import 'package:flutter/material.dart';

import '../AreaController/areaController.dart';

const URL_API = url;

class VideoProvider with ChangeNotifier {
  //List<Video> videos = [];
  String url3 = "";
  VideoProvider() {
    //getVideos();
  }

  Future<List<Video>> getVideos() async {
    List<Video> videos = [];
    final url = Uri.http(URL_API, ivra+'api/Videos');
    final resp = await http.get(url, headers: {
      'Content-type': 'application/json',
      'Accept': 'application/json',
    });

    if (resp.statusCode == 200) {
      final response = videoFromJson(resp.body);
      videos = response;
      notifyListeners();
      return videos;
    } else {
      // Manejar el error en caso de una respuesta no exitosa
      print(
          'Error al obtener los videos. Código de estado: ${resp.statusCode}');
    }
    return videos;
  }
  Future<bool> postVideo(String nombre, String urlString) async {
    final url = Uri.http(urlapi, ivra+'api/Videos', {'nombre' : nombre, 'url' : urlString});

    final resp = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
    if (resp.statusCode == 200 || resp.statusCode == 201) {
      /*WidgetsBinding.instance.addPostFrameCallback((_) {
        CustomSnackBar.showSuccessSnackBar(context, 'Agregado con éxito !!');
      });*/
      return true;
    }else{
      print(resp.body);
      return false;
    }
  }
  Future<bool> putVideo(String nombre, String urlString, String videoID) async {
    final url = Uri.http(urlapi, ivra+'api/Videos/Actualizar', {'id' : videoID,'nombre' : nombre, 'url' : urlString});
    final resp = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
    if (resp.statusCode == 200 || resp.statusCode == 201) {
      /*WidgetsBinding.instance.addPostFrameCallback((_) {
        CustomSnackBar.showSuccessSnackBar(context, 'Agregado con éxito !!');
      });*/
      return true;
    }else{
      print(resp.body);
      return false;
    }
  }
  Future<bool> deleteVideo(String videoID) async {
    final url = Uri.http(urlapi, ivra+'api/Videos/Delete', {'id' : videoID});
    final resp = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
    if (resp.statusCode == 200 || resp.statusCode == 201) {
      /*WidgetsBinding.instance.addPostFrameCallback((_) {
        CustomSnackBar.showSuccessSnackBar(context, 'Agregado con éxito !!');
      });*/
      return true;
    }else{
      print(resp.body);
      return false;
    }
  }

  List<Video> getVideosWithStatus1(List<Video> videos) {
    final filteredVideos = videos.where((video) => video.status == 1).toList();
    return filteredVideos;
  }
  String getURLImage(String url){
    String selectedSongImage = url;
    if(selectedSongImage.contains("&list=")){
      List<String> listString = selectedSongImage.split("&list=");
      if(listString.first.contains("https://www.youtube.com/watch?v=")){
        selectedSongImage = listString.first.replaceAll("https://www.youtube.com/watch?v=", "");
        print(selectedSongImage);
      }
    }else{
      if(selectedSongImage.contains("https://www.youtube.com/watch?v=")){
        selectedSongImage = selectedSongImage.replaceAll("https://www.youtube.com/watch?v=", "");
        print(selectedSongImage);
      }
    }
    selectedSongImage = "https://img.youtube.com/vi/$selectedSongImage/0.jpg";
    return selectedSongImage;
  }
  /*Future<void> updateStatus(
      String videoID, String url3, /*String idCorto,*/ String nombre,BuildContext context) async {
    print(videoID);
    final url = Uri.http(URL_API, ivra+'api/Video/$videoID');
    print(url);
    final resp = await http.put(
      url,
      body: jsonEncode({
        "videoID": videoID,
        'url': "https://www.youtube.com/" + url3,
        //'idCorto': idCorto,
        'nombre': nombre,
        'status': 0,
      }),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
    if (resp.statusCode == 200 || resp.statusCode == 204) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
        CustomSnackBar.showSuccessSnackBar(context, 'Eliminado con éxito !!');
      });
      // Actualización exitosa
      videos.removeWhere(
          (video) => video.videoID == videoID); // Eliminar el video de la lista
      notifyListeners(); // Notificar a los oyentes sobre el cambio
    } else {
            WidgetsBinding.instance.addPostFrameCallback((_) {
        CustomSnackBar.showErrorSnackBar(context, 'Error al elimiar la canciòn. Código de estado:${resp.statusCode}');
      });
      print(
          'Error al actualizar el estado del video a 0. Código de estado: ${resp.statusCode}');
      print('Cuerpo de la respuesta: ${resp.body}');
    }
  }*/

  /*Future<void> agregarCancion(String url3, String idCorto, String nombre,
      String img, BuildContext context) async {
    print(context);
    final url = Uri.http(URL_API,ivra+'api/Video');
    final resp = await http.post(
      url,
      body: jsonEncode({
        'url': "https://www.youtube.com/" + idCorto,
        'idCorto': idCorto,
        'nombre': nombre,
        'linkImagen': img,
        'status': 1,
      }),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );

    if (resp.statusCode == 200 || resp.statusCode == 201) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        CustomSnackBar.showSuccessSnackBar(context, 'Agregado con éxito !!');
      });
      // Obtener la lista actualizada de videos
      await getVideos();
      // Filtrar los videos con estado igual a 1
      final filteredVideos = getVideosWithStatus1();
      // Actualizar la lista de videos en el VideoProvider
      videos = filteredVideos;
      notifyListeners();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        CustomSnackBar.showErrorSnackBar(context, 'Error al agregar la canción. Código de estado:${resp.statusCode}');
      });
    }
  }*/
}
