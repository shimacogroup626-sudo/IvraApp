import 'dart:convert';
import 'dart:ffi';

List<Video> videoFromJson(String str) =>
    List<Video>.from(json.decode(str).map((x) => Video.fromJson(x)));

String videoToJson(List<Video> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class Video {
  Video({
    required this.videoID,
    required this.url,
    //required this.idCorto,
    required this.status,
    //this.img,
    required this.nombre,

  });

  String videoID;
  String url;
  //String idCorto;
  int status;
  //String? img;
  String nombre; 

  factory Video.fromJson(Map<String, dynamic> json) => Video(
        videoID: json["videoID"],
        url: json["url"],
        //idCorto: json["idCorto"],
        status: json["status"],
        //img: json["img"],
        nombre: json["nombre"],
      );

  Map<String, dynamic> toJson() => {
        "videoID": videoID,
        "url": url,
        //"idCorto": idCorto,
        "status": status,
        //"img": img,
        "nombre":nombre,
      };
}
