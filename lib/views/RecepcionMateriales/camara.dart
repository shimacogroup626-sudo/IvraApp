import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:ivra_app/utils/color_palette.dart';
import 'package:ivra_app/views/RecepcionMateriales/display_screen_temp.dart';

class CameraApp extends StatefulWidget {
  @override
  _CameraAppState createState() => _CameraAppState();
}

class _CameraAppState extends State<CameraApp> {
  late CameraController controller;
  late Future<void> initializeControllerFuture;


  @override
  void initState() {
    super.initState();
    initializeControllerFuture = initializeCamera();
  }

  Future<void> initializeCamera() async {
    final cameras = await availableCameras();
    if (cameras.length > 0) {
      controller = CameraController(cameras[0], ResolutionPreset.medium);
      return controller.initialize();

    } else {
      throw CameraException('No cameras available', 'Camera initialization failed.');
    }
  }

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
        title: const Text('Toma una foto'),
        centerTitle: true,
        backgroundColor: ColorPalette.primaryColor,

      ),
      body: FutureBuilder<void>(
        future: initializeControllerFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            return Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: AspectRatio(
                    aspectRatio: controller.value.aspectRatio,
                    child: CameraPreview(controller),
                  ),
                ),
                Positioned(
                  bottom: 20.0,
                  child:SizedBox(
                    width: 70,
                    height: 70,
                    child:  FloatingActionButton(
                      onPressed: () async {
                        XFile xFile = await controller.takePicture();
                        String pathString = xFile.path;

                        print("Path de la foto tomada: $pathString");
                        String imagePath = "";
                        setState(() {
                          imagePath = pathString;
                        });
                        Navigator.pop(context, imagePath);
                      },
                      backgroundColor: ColorPalette.primaryColor,
                      child: const Icon(Icons.camera,size: 60),
                    ),
                  ),
                ),
              ],
            );
          } else {
            return const Center(child: CircularProgressIndicator());
          }
        },
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}
