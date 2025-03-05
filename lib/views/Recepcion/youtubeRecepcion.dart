import 'package:flutter/material.dart';
import 'package:ivra_app/models/RecepcionModels/videoPantalla.dart';
import 'package:ivra_app/utils/color_palette.dart';
import 'package:ivra_app/utils/icon_library.dart';
import 'package:ivra_app/utils/texts.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:ivra_app/views/Recepcion/admin_youtube_screen.dart';
import 'package:ivra_app/controllers/RecepcionControllers/videoController.dart';

import '../../widgets/ElevatedButton.dart';
import '../../widgets/customAlertDialog.dart';
import '../../widgets/customSnackBar.dart';
import '../../widgets/my_textfieldicon.dart';
import '../../widgets/outlinedButton.dart';

class YoutubeRecepcion {
  late YoutubePlayerController _controller;
  YoutubePlayerController? newController;
  final VideoProvider _videoProvider = VideoProvider();
  bool isDialogOpen = false;

  List<Video> songs = [];
  late Video selectedSong;
  //opciones en alerta
  List<String> dropdownOptions = [];
  TextEditingController textPasswordEditingController = TextEditingController();

  double widthSize = 0;

  void initStateYoutubre() async {
    List <Video> listVideos = await _videoProvider.getVideos();
    final videosWithStatus1List = _videoProvider.getVideosWithStatus1(listVideos);
    print(videosWithStatus1List);
    songs = videosWithStatus1List;
    if (songs.isNotEmpty) {
      selectedSong = songs[0];
      _controller = YoutubePlayerController(
        initialVideoId: selectedSong.url,
        flags: const YoutubePlayerFlags(
          autoPlay: true,
          mute: false,
          loop: false,
        ),
      );
    } else {
      print("La lista se encuentra vacía");
    }
  }

  void disposeYoutube() {
    _controller.dispose();
  }

  FloatingActionButton botonYoutube(BuildContext context) {
    return FloatingActionButton(
      onPressed: () {
        //Mostrar alerta
        elegirPlaylist(context);
      },
      backgroundColor: ColorPalette.redYColor,
      child: const Icon(
        IconLibrary.iconPlay,
        color: Colors.white,
      ),
    );
  }

  void elegirPlaylist(BuildContext context) {
    final originalContext = context;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              insetPadding: EdgeInsets.zero,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 10,
                    color: ColorPalette.primaryColor,
                  ),
                  Container(
                    color: ColorPalette.primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(left: 16),
                          child: Text(
                            'Reproductor',
                            style: TextStyle(color: Colors.white, fontSize: 18),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(right: 16),
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                              _mostrarAlertaContrasena(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ColorPalette.backgroundColor,
                            ),
                            child: const Text(
                              'ADMINISTRAR',
                              style:
                                  TextStyle(color: ColorPalette.primaryColor, fontSize: 18),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  bodyAlerta(originalContext, setState),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Container bodyAlerta(
      BuildContext context, Function(void Function()) setState) {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: ColorPalette.primaryColor),
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),child: Image.network(
              getSelectedImage(),
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Image.asset('assets/icon.png'),
            ),),
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: songs.map((song) {
                final isSelected = song == selectedSong;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        print(song);
                        selectedSong = song;
                      });
                    },
                    child: Chip(
                      label: Text(song.nombre),
                      backgroundColor: isSelected
                          ? const Color.fromRGBO(69, 110, 156, 1)
                          : Colors.grey,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButtonIVRA(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  text: 'Cerrar',
                )
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButtonIVRA(
                  onPressed: () {
                    print('Opción seleccionada: ${selectedSong.nombre}');
                    Navigator.of(context).pop(); // Cerrar el diálogo
                    if (selectedSong != null) {
                      mostrarReproductor(context);
                    }
                  },
                  text: "Aceptar",
                )
              ),
            ],
          ),
        ],
      ),
    );
  }

  void mostrarReproductor(BuildContext context) {
    isDialogOpen = true;
    widthSize = MediaQuery.of(context).size.width;
    newController = YoutubePlayerController(
      initialVideoId: selectedSong.url,
      flags: const YoutubePlayerFlags(
        autoPlay: true,
        mute: false,
      ),
    );
/*showDialog(context: context, barrierDismissible: false,
                                  builder:(BuildContext context){
                                    return StatefulBuilder(
                                        builder: (BuildContext context, StateSetter setState)
                                        {
                                          return ScaffoldMessenger(child: Builder(
                                            builder: (context) => Scaffold(
                                                backgroundColor: Colors.transparent,
                                                body: alertDialogAgregarAsistente(setState, context)
                                            ),
                                          )
                                          );
                                        }
                                    );
                                  });*/
    showDialog(context: context, barrierDismissible: false,
        barrierColor: Colors.black.withOpacity(0.0),
        builder:(BuildContext context){
          return StatefulBuilder(
              builder: (BuildContext context, StateSetter setState)
              {
                return ScaffoldMessenger(child: Builder(
                  builder: (context) => WillPopScope(
                    onWillPop: () async {
                      // Evita que se cierre al presionar el botón "Atrás" del dispositivo
                      return false;
                    },
                    child: Stack(
                      children: [

                        Positioned(
                          left: 0,
                          bottom: 16,
                          child: AlertDialog(
                            contentPadding: EdgeInsets.zero,
                            content: SizedBox(
                              width: widthSize * 0.3,
                              child: Stack(
                                children: [
                                  YoutubePlayer(
                                    controller: newController!,
                                    aspectRatio: 2 / 1,
                                    liveUIColor: Colors.amber,
                                  ),
                                  Positioned(
                                    top: 0,
                                    right: 0,
                                    child: IconButton(
                                      icon: const Icon(Icons.close),
                                      color: Colors.white,
                                      onPressed: () {
                                        isDialogOpen = false;
                                        Navigator.of(context).pop();
                                      },
                                    ),
                                  ),
                                  Positioned(
                                    top: 30,
                                    right: 0,
                                    child: IconButton(
                                      icon: const Icon(IconLibrary.iconAdd),
                                      color: Colors.white,
                                      onPressed: () {
                                        widthSize = widthSize-100;
                                        print(widthSize);
                                        setState((){});
                                      },
                                    ),),
                                  Positioned(
                                    top: 60,
                                    right: 0,
                                    child: IconButton(
                                      icon: const Icon(IconLibrary.iconRemove),
                                      color: Colors.white,
                                      onPressed: () {
                                        widthSize = widthSize-100;
                                        print(widthSize);
                                        setState((){});
                                      },
                                    ),)
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                )
                );
              }
          );
        });
  }

  void _mostrarAlertaContrasena(BuildContext context) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return CustomAlertDialog(
        title: 'Ingrese la contraseña',
        content:
        MyTextfieldIcon(labelText: "Contraseña",
          labelStyle: const TextStyle(fontSize: 15, color: ColorPalette.primaryColor),
          textController: textPasswordEditingController, colorLine: ColorPalette.primaryColor,
          suffixIcon: const Icon(IconLibrary.iconLock, color: ColorPalette.primaryColor,),
          textStyle: const TextStyle(fontSize: 15), enabled: true, onTap: (){}, toUpperCase: false,
          onChanged: null, formatting: false, ),
        actions: [
          OutlinedButtonIVRA(
              text: Texts.cancel,
              onPressed: () {
                Navigator.pop(context);
              }),
          ElevatedButtonIVRA(
            text: Texts.accept,
            onPressed: () {
              if (textPasswordEditingController.text == 'AdminVideos') {
                // Contraseña correcta, navegar a la pantalla de administración
                Navigator.of(context).pop();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => AdministracionScreen()),
                );
              } else {
                // Contraseña incorrecta, mostrar mensaje de error
                CustomSnackBar.showErrorSnackBar(context, Texts.errorGettingData);
              }
            },
          ),
        ],
      );
    },
  );
}

  String getSelectedImage() {
    if (selectedSong == null) {
      return 'assets/icon.png';
    }
    String selectedSongImage = selectedSong.url;

    if (selectedSongImage.isNotEmpty) {
      return _videoProvider.getURLImage(selectedSongImage);
    } else {
      return 'assets/icon.png';
    }
  }
}
