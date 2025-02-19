import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import 'package:ivra_app/views/RecepcionMateriales/camara.dart';


class DisplayPictureScreen extends StatefulWidget {
  String? imagePath;
  DisplayPictureScreen({this.imagePath});
  @override
  _DisplayPictureScreen createState() => _DisplayPictureScreen();
}

class _DisplayPictureScreen extends State<DisplayPictureScreen>{
  List<String> imagePaths = [];
  @override
  Widget build(BuildContext context) {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
      DeviceOrientation.portraitDown,
      DeviceOrientation.portraitUp,
    ]);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Display Pictures'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: List.generate(
                imagePaths.length,
                    (index) {
                  String imagePath = imagePaths[index];
                  if (imagePath.isNotEmpty) {
                    return Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10.0),
                        child: Image.file(
                          File(imagePath),
                          height: 100,
                          width: 100,
                          fit: BoxFit.contain,
                        ),
                      ),
                    );

                  } else {
                    return Container();
                  }
                },
              ),
            ),
          ),
          FloatingActionButton(
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CameraApp(),
                ),
              );
              if (result != null) {
                // Utilizar la ruta de la imagen resultante
                String imagePath = result as String;
                imagePaths.add(imagePath);
                setState((){});
                // ... hacer algo con la imagen ...
              }
            },
            child: Icon(Icons.camera),
          ),
        ],
      ),
    );
  }
}

