import 'dart:async';

import 'package:flutter/material.dart';
import 'package:ivra_app/controllers/RecepcionControllers/videoController.dart';
import 'package:ivra_app/utils/color_palette.dart';
import 'package:ivra_app/utils/texts.dart';
import 'package:ivra_app/widgets/MySwipeTileCard.dart';
import 'package:ivra_app/widgets/customSnackBar.dart';
import 'package:shimmer/shimmer.dart';

import '../../models/RecepcionModels/videoPantalla.dart';
import '../../utils/icon_library.dart';
import '../../widgets/ElevatedButton.dart';
import '../../widgets/customAlertDialog.dart';
import '../../widgets/customNoData.dart';
import '../../widgets/handleException.dart';
import '../../widgets/my_textfieldicon.dart';
import '../../widgets/outlinedButton.dart';

class AdministracionScreen extends StatefulWidget {
  const AdministracionScreen({Key? key,
  }) : super(key:key);
  @override
  _AdministracionScreen createState() => _AdministracionScreen();
}

class _AdministracionScreen extends State<AdministracionScreen> {

  final videoProvider = VideoProvider();
  List<Video> listVideos = [];

  final urlController = TextEditingController();
  final nombreController = TextEditingController();

  final urlEditarController = TextEditingController();
  final nombreEditarController = TextEditingController();

  bool _isLoading = true;
  @override
  void initState (){
    _getDatos();
    const timeLimit = Duration(seconds: 10);
    Timer(timeLimit, () {
      if(listVideos.isEmpty){
        setState(() {
          _isLoading = false;
        });
      }else{
        _isLoading = false;
      }
    });
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Padding(padding: const EdgeInsets.symmetric(horizontal: 20)
          ,child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
              const Text('Administración'),
              ElevatedButton(
                style: ButtonStyle(
                  backgroundColor: MaterialStateProperty.all<Color>(Colors.white),
                  foregroundColor: MaterialStateProperty.all<Color>(
                      ColorPalette.primaryColor),
                ),
                onPressed: () {
                  _mostrarFormulario(context);
                },
                child: const Text('Agregar Canción'),
              ),
            ],),),
        backgroundColor: ColorPalette.primaryColor,
      ),
      body: RefreshIndicator(onRefresh: (() async {
        _getDatos();

      }), color: ColorPalette.primaryColor, child: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 10,),
            SingleChildScrollView(
              child: FutureBuilder<List<Video>>(
                future: getDatos(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: _buildLoadingIndicator(10));
                  } else {
                    final filteredUsuariosList = snapshot.data ?? [];
                    if (filteredUsuariosList.isNotEmpty) {
                      return tablaCanciones(context);
                    } else {
                      if(_isLoading){
                        return Center(child: _buildLoadingIndicator(10));
                      }else{
                        return Center(child: NoDataWidget());
                      }
                    }
                  }
                },
              ),
            ),
          ],
        ),
      ),)
      /*bottomNavigationBar: BottomAppBar(
        child: Container(
          height: 70.0,
          color: ColorPalette.primaryColor,
          child: Center(
            child: ElevatedButton(
              style: ButtonStyle(
                backgroundColor: MaterialStateProperty.all<Color>(Colors.white),
                foregroundColor: MaterialStateProperty.all<Color>(
                    ColorPalette.primaryColor),
              ),
              onPressed: () {
                _mostrarFormulario(context);
              },
              child: const Text('Agregar Canción'),
            ),
          ),
        ),
      ),*/
    );
  }
  Widget cardEsqueleto(){
    return
      SizedBox(width: MediaQuery.of(context).size.width/2,child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
        child: Card(shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
            color: Colors.white,
            borderOnForeground: true,
            elevation: 5,
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Shimmer.fromColors(
                        baseColor: Colors.grey.shade300,
                        highlightColor: Colors.grey.shade100,
                        enabled: true,
                        child: Row(mainAxisSize: MainAxisSize.max, mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                          Column(crossAxisAlignment: CrossAxisAlignment.start,children: [
                            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                              Container(
                                height: 17, margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
                                width: 200, decoration:
                              BoxDecoration(
                                color: Colors.grey,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              ),
                            ],),
                            const SizedBox(height: 10,),
                            Row(children: [
                              Container(
                                height: 17, margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
                                width: 300, decoration:
                              BoxDecoration(
                                color: Colors.grey,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              ),
                            ],),
                          ],
                          ),
                          Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            child:  Column(crossAxisAlignment: CrossAxisAlignment.start,children: [
                              Row(children: [
                                Container(
                                  height: 80, margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
                                  width: 110, decoration:
                                BoxDecoration(
                                  color: Colors.grey,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                ),
                              ],),
                            ],)),
                        ],)
                    ),
                  ],
                )
            )
        ),),);
  }
  Widget _buildLoadingIndicator(int n) {
    List<Widget> buttonList = List.generate(n, (index) {
      return Row(children: [
        cardEsqueleto(),
        cardEsqueleto()
      ],);
    });
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.max,
        children: buttonList,
      ),
    );
  }
  Widget tablaCanciones(BuildContext context) {
    return Column(children: [
      /*Container(height: 70, width: MediaQuery.of(context).size.width-50,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(15), color: ColorPalette.backgroundSecondaryColor,),
          child: const Padding(padding: EdgeInsets.symmetric(horizontal: 20),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
              Text(
                'Num.',
                style:
                TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              Text(
                'Nombre',
                style:
                TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              Text(
                'IDCorto',
                style:
                TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              Text(
                'Eliminar',
                style:
                TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],),)
      ),*/
      for(int i = 0; i < listVideos.length; i++)...[
        Row(children: [
          if(i%2==0)...[
            swipeCard(i),
            if(i+1 < listVideos.length)...[
              swipeCard(i+1)
            ]
          ],

        ],)
      ]
    ],);
  }
  Widget swipeCard(int i){
    return SizedBox(width: MediaQuery.of(context).size.width/2,child: MySwipeTileCard(colorBasico: ColorPalette.backgroundColor, colorLR: ColorPalette.yellowColor, colorRL: ColorPalette.redColor,
        colorFondo: ColorPalette.backgroundColor, radius: 10, horizontalPadding: 15, verticalPadding: 5,
        blur: 1, opacity: 0.35, offset: 1,
        containerB: Padding(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
            Column(mainAxisAlignment: MainAxisAlignment.start, crossAxisAlignment: CrossAxisAlignment.start,children: [
              Row(mainAxisAlignment: MainAxisAlignment.start, crossAxisAlignment: CrossAxisAlignment.start,children: [
                const Text(
                  "Núm: ",
                  style: TextStyle(fontSize: 17, color: ColorPalette.primaryColor, fontWeight: FontWeight.bold), textAlign: TextAlign.start,
                ),
                Text(
                  (i+1).toString(),
                  style: const TextStyle(fontSize: 16),
                ),
              ],),
              /*Row(children: [
                const Text(
                  "URL: ",
                  style: TextStyle(fontSize: 16),
                ),
                SizedBox(width: MediaQuery.of(context).size.width/3, child: Row(children: [
                  Flexible(child: Text(
                    listVideos[i].url,
                    style: const TextStyle(fontSize: 12),
                  ),)
                ],),)
              ],),*/
              Row(children: [
                const Text(
                  "Nombre: ",
                  style: TextStyle(fontSize: 17, color: ColorPalette.primaryColor, fontWeight: FontWeight.bold),
                ),
                Text(
                  listVideos[i].nombre,
                  style: const TextStyle(fontSize: 16),
                ),
              ],),
            ],),

            //const Icon(IconLibrary.iconMusic, size: 30,),
            Container(height: 80, width: 100,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: ColorPalette.primaryColor,), child:
            Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Image.network(videoProvider.getURLImage(listVideos[i].url), fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Image.asset('assets/icon.png'),
            ),),),
          ],),),
        onTapLR: (){
          urlEditarController.text = listVideos[i].url;
          nombreEditarController.text = listVideos[i].nombre;
          showDialog(context: context, barrierDismissible: false, builder: (BuildContext context2){
            return StatefulBuilder(
                builder: (BuildContext context1, StateSetter setState)
                {return ScaffoldMessenger(child: Builder(
                    builder: (context1) => Scaffold(
                        backgroundColor: Colors.transparent,
                        body: alertDialogEditarCancion(context1, listVideos[i].videoID, context)
                    )
                )
                );
                });
          });
        }, onTapRL: (){
          showDialog(context: context, barrierDismissible: false, builder: (BuildContext context2){
            return StatefulBuilder(
                builder: (BuildContext context1, StateSetter setState)
                {return ScaffoldMessenger(child: Builder(
                    builder: (context1) => Scaffold(
                        backgroundColor: Colors.transparent,
                        body: alertDialogConfirmar("Eliminar video", () async {
                          bool eliminarVideo = await videoProvider.deleteVideo(listVideos[i].videoID);
                          if(eliminarVideo){
                            CustomSnackBar.showSuccessSnackBar(context, "Registro eliminado con exito");
                            Navigator.pop(context1);
                            _getDatos();
                          }else{
                            CustomSnackBar.showErrorSnackBar(context1, "Error al eliminar al registro");
                          }
                        })
                    )
                )
                );
                });
          });
      
        },
        containerRL: const Row(children: [Icon(IconLibrary.iconDelete, color: ColorPalette.textColor,)],),
        containerLR: const Row(children: [Icon(IconLibrary.iconEdit, color: ColorPalette.textColor,)],)
    ),);
  }

  void _mostrarFormulario(BuildContext context) {
    // Obtener la instancia de VideoProvider
    showDialog(context: context, barrierDismissible: false, builder: (BuildContext context2){
      return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState)
          {return ScaffoldMessenger(child: Builder(
              builder: (context) => Scaffold(
                  backgroundColor: Colors.transparent,
                  body: alertDialogAgregarCancion(context)
              )
          )
          );
          });
    });
  }
  Widget alertDialogAgregarCancion(BuildContext context){
    return CustomAlertDialog(
      title: 'Nueva canción',
      content: Padding(
        padding: const EdgeInsets.all(1),
        child: Form(
          child: Column(
            children: [
              const SizedBox(height: 15,),
              MyTextfieldIcon(labelText: 'URL',
                labelStyle: const TextStyle(fontSize: 15, color: ColorPalette.primaryColor),
                textController: urlController, colorLine: ColorPalette.primaryColor,
                suffixIcon: const Icon(IconLibrary.iconUrl, color: ColorPalette.primaryColor,),
                textStyle: const TextStyle(fontSize: 15), enabled: true, onTap: (){}, toUpperCase: false,
                keyboardType: null, onChanged: null, formatting: false,),
              const SizedBox(height: 20,),
              MyTextfieldIcon(
                textController: nombreController,
                labelText: "Nombre",
                labelStyle: const TextStyle(fontSize: 14, color: ColorPalette.primaryColor),
                suffixIcon: const Icon(IconLibrary.iconMusic, color: ColorPalette.primaryColor,),
                textStyle: const TextStyle(fontSize: 14), colorLine: ColorPalette.primaryColor,
                enabled: true, toUpperCase: false,
                onTap: ()  {},keyboardType: null, onChanged: null,
              ),
            ],
          ),
        ),
      ),

      actions: [
        OutlinedButtonIVRA(
          text: Texts.cancel,
          onPressed: () {
            urlController.text = "";
            nombreController.text = "";
            Navigator.of(context).pop();
          },
        ),
        ElevatedButtonIVRA(
          text: Texts.accept,
          onPressed: () async {
            final url = urlController.text;
            final nombre = nombreController.text;
            if (url.isNotEmpty && nombre.isNotEmpty) {
              // Llamar al método agregarCancion del VideoProvider
              //videoProvider.agregarCancion(url, idCorto, nombre, img,context);
              bool postCancion = await videoProvider.postVideo(nombre, url);
              if(postCancion){
                urlController.text = "";
                nombreController.text = "";
                CustomSnackBar.showSuccessSnackBar(context, "Video guardado con exito");
                Navigator.of(context).pop();
                _getDatos();
              }
            } else {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                CustomSnackBar.showInfoSnackBar(context, Texts.completeError);
              });
            }
          },
        ),

      ],
    );
  }
  Widget alertDialogEditarCancion(BuildContext context, String videoId, BuildContext context1){
    //print(videoId);
    return CustomAlertDialog(
      title: 'Editar canción',
      content: Padding(
        padding: const EdgeInsets.all(1),
        child: Form(
          child: Column(
            children: [
              const SizedBox(height: 15,),
              MyTextfieldIcon(labelText: 'URL',
                labelStyle: const TextStyle(fontSize: 15, color: ColorPalette.primaryColor),
                textController: urlEditarController, colorLine: ColorPalette.primaryColor,
                suffixIcon: const Icon(IconLibrary.iconUrl, color: ColorPalette.primaryColor,),
                textStyle: const TextStyle(fontSize: 15), enabled: true, onTap: (){}, toUpperCase: false,
                keyboardType: null, onChanged: null, formatting: false,),
              const SizedBox(height: 20,),
              MyTextfieldIcon(
                textController: nombreEditarController,
                labelText: "Nombre",
                labelStyle: const TextStyle(fontSize: 14, color: ColorPalette.primaryColor),
                suffixIcon: const Icon(IconLibrary.iconMusic, color: ColorPalette.primaryColor,),
                textStyle: const TextStyle(fontSize: 14), colorLine: ColorPalette.primaryColor,
                enabled: true, toUpperCase: false,
                onTap: ()  {},keyboardType: null, onChanged: null,
              ),
            ],
          ),
        ),
      ),

      actions: [
        OutlinedButtonIVRA(
          text: Texts.cancel,
          onPressed: () {
            urlEditarController.text = "";
            nombreEditarController.text = "";
            Navigator.of(context).pop();
          },
        ),
        ElevatedButtonIVRA(
          text: Texts.accept,
          onPressed: () async {
            final url = urlEditarController.text;
            final nombre = nombreEditarController.text;
            if (url.isNotEmpty && nombre.isNotEmpty) {
              // Llamar al método agregarCancion del VideoProvider
              //videoProvider.agregarCancion(url, idCorto, nombre, img,context);
              bool postCancion = await videoProvider.putVideo(nombre, url,videoId);
              if(postCancion){
                Navigator.pop(context);
                CustomSnackBar.showSuccessSnackBar(context1, "Video guardado con exito");
                _getDatos();
              }else{
                CustomSnackBar.showSuccessSnackBar(context, "Error al guardar el video");
              }
            } else {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                CustomSnackBar.showInfoSnackBar(context, Texts.completeError);
              });
            }
          },
        ),

      ],
    );
  }

  Widget alertDialogConfirmar(String title,Function() onPressed) {
    return CustomAlertDialog(
      title: title,
      content: const Text(Texts.askConfirm),
      actions: <Widget>[
        OutlinedButtonIVRA(
          text: Texts.cancel,
          onPressed: () {
            // Cerrar el diálogo sin realizar la acción de confirmación
            Navigator.of(context).pop(); // Cierra el diálogo
          },
        ),
        ElevatedButtonIVRA(
          text: Texts.accept,
          onPressed:onPressed, // Botón de Aceptar
        ),
      ],
    );
  }
  Future<List<Video>> getDatos() async {
    try {
      return listVideos;
    } catch (e) {
      print('Error al obtener videos: $e');
      return [];
    }
  }
  Future<void> _getDatos() async {
    try{
      listVideos = await videoProvider.getVideos();
      setState(() {});
    }catch(e){
      CustomSnackBar.showErrorSnackBar(context, "Error al obtener videos");
      final connectionExceptionHandler = ConnectionExceptionHandler();
      connectionExceptionHandler.handleConnectionException(context, e);
      print('Error al obtener usuarios: $e');
    }
  }
}
