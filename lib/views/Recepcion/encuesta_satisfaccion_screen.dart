/*
@autor: Fabrizio Moreno Mejía
@contacto: fabriziomm2001@gmail.com
@fecha creación: 17-01-2023
 */
import 'package:card_swiper/card_swiper.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:getwidget/components/rating/gf_rating.dart';
import '../../utils/color_palette.dart';
import '../../utils/icon_library.dart';
import '../../widgets/ElevatedButton.dart';
import '../../widgets/outlinedButton.dart';

class EncuestaSatisfaccionScreen extends StatefulWidget{
  EncuestaSatisfaccionScreen({Key? key}) : super(key:key);
  @override
  _EncuestaSatisfaccionScreen createState() => _EncuestaSatisfaccionScreen();
}

class _EncuestaSatisfaccionScreen extends State<EncuestaSatisfaccionScreen> with TickerProviderStateMixin {
  List<String> images = ["assets/satisfaccion.png", "assets/pantalla.png", "assets/pantalla.png"];
  List<String> titles = [
    'Flutter Swiper is awesome',
    'Really nice',
    'Yeah'
  ];
  List<Widget> listWidgets = [];
  List<double> listRating = [3,3,3,0];
  final _ratingController = TextEditingController();
  late AnimationController _animationController1;
  late AnimationController _animationController2;
  late Animation<double> _animation1;
  late Animation<double> _animation2;
  late Animation<Color?> _colorTween1;
  late Animation<Color?> _colorTween2;
  late Animation<Color?> _colorTween1S;
  late Animation<Color?> _colorTween2S;
  List<bool> listBool = [false, false, false, false];
  TextEditingController textObservacionesEditingController = TextEditingController();
  @override
  void dispose() {
    _animationController1.dispose();
    _animationController2.dispose();
    super.dispose();
  }
  @override
  void initState(){
    super.initState();
    _animationController1 = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    )..addListener(() {
      setState(() {});
    });
    _animationController2 = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    )..addListener(() {
      setState(() {});
    });
    _animation1 = Tween<double>(begin: 1, end: 1.2)
        .chain(CurveTween(curve: Curves.easeOut))
        .animate(_animationController1);
    _animation2 = Tween<double>(begin: 1, end: 1.2)
        .chain(CurveTween(curve: Curves.easeOut))
        .animate(_animationController2);
    _colorTween1 = ColorTween(begin: ColorPalette.backgroundSecondaryColor, end: ColorPalette.buttonColorOutilined)
        .animate(_animationController1);
    _colorTween2 = ColorTween(begin: ColorPalette.backgroundSecondaryColor, end: ColorPalette.primaryColor)
        .animate(_animationController2);
    _colorTween1S = ColorTween(begin: ColorPalette.buttonColorOutilined, end: ColorPalette.backgroundSecondaryColor)
        .animate(_animationController1);
    _colorTween2S = ColorTween(begin: ColorPalette.primaryColor, end: ColorPalette.backgroundSecondaryColor)
        .animate(_animationController2);
  }

  @override
  Widget build(BuildContext context){
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    return Scaffold(
        backgroundColor: ColorPalette.primaryColor,
        body: WillPopScope(
            onWillPop: () async {
              bool confirmacion = await mostrarDialogoDeConfirmacion(context);
              return confirmacion;
            },
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  backgroundColor: ColorPalette.primaryColor,
                  pinned: true,
                  flexibleSpace: const FlexibleSpaceBar(
                    title: Text("Encuesta de satisfacción", style: TextStyle(color: ColorPalette.backgroundColor)),
                    centerTitle: true,
                  ),
                  leading: GestureDetector(
                    onTap: irAtras,
                    child: const Icon(IconLibrary.iconBack, color: ColorPalette.backgroundColor),
                  ),
                ),
                SliverToBoxAdapter(
                  child:  Container(
                      width:MediaQuery.of(context).size.width,
                      height:MediaQuery.of(context).size.height,
                      decoration: BoxDecoration(
                        color: ColorPalette.backgroundSecondaryColor,
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                      child: Column(
                        children: <Widget>[
                          Expanded(
                            child: Swiper(
                              loop: false,
                              itemBuilder: (context, index) {
                                switch(index){
                                  case 0:
                                    return pregunta("Experencia en general", 0);
                                  case 1:
                                    return pregunta("Atención del representante de ventas", 1);
                                  case 2:
                                    return pregunta("Tiempo de espera", 2);
                                  case 3:
                                    return preguntaCerrada("¿Recomendarias nuestros productos?", 3);
                                  case 4:
                                    return preguntaAbierta("Observaciones o Sugerencias",textObservacionesEditingController);
                                  default:
                                    return pregunta("Experencia en general", 3);
                                }
                              },
                              itemCount: 5,
                              pagination: const SwiperPagination(
                                  margin: EdgeInsets.symmetric(vertical: 100),),
                              control: const SwiperControl(),
                            ),
                          ),
                        ],
                      ))
                  ),
              ],
            )
        )
    );
  }
  void irAtras(){
    Navigator.pop(context);
  }
  Future<bool> mostrarDialogoDeConfirmacion(BuildContext context) async {
    return await showDialog(
      barrierDismissible: false,
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('¿Quieres salir?'),
          content: const Text('¿Estás seguro de que quieres salir del registro?'),
          actions: <Widget>[
            OutlinedButtonIVRA(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              text: "No",
            ),
            ElevatedButtonIVRA(
              onPressed: () {
                Navigator.of(context).pop(true);
              },
              text: "Sí",
            ),
          ],
        );
      },
    );
  }
  Widget pregunta(String title, int i){
    return Column(children: [
      Container(height: 200, width: MediaQuery.of(context).size.width-200,
          decoration: const BoxDecoration(borderRadius: BorderRadius.vertical(bottom: Radius.circular(200)), color: ColorPalette.backgroundSecondary2Color),
          child: Column(mainAxisAlignment: MainAxisAlignment.center,children: [
            const Text("Opina sobre", style: TextStyle(fontSize: 25),),
            Text(title, style: const TextStyle(fontSize: 35),)
          ],)),
      const SizedBox(height: 80,),
      const Text("¿Qué te ha parecido?", style: TextStyle(fontSize: 30),),
      const SizedBox(height: 20,),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(mainAxisAlignment: MainAxisAlignment.center,children: [
          const Text("Deficiente", style: TextStyle(fontSize: 30),),
          const SizedBox(width: 30,),
          GFRating(
            value: listRating[i],
            onChanged: (value) {
              setState(() {
                listRating[i] = value;
                print(listRating[i]);
              });
            },
          ),
          const SizedBox(width: 30,),
          const Text("Excelente", style: TextStyle(fontSize: 30),),
        ],),)
    ],);
  }
  Widget preguntaCerrada(String title, int i){
    return Column(children: [
      Container(height: 200, width: MediaQuery.of(context).size.width-200,
          decoration: const BoxDecoration(borderRadius: BorderRadius.vertical(bottom: Radius.circular(200)), color: ColorPalette.backgroundSecondary2Color),
          child: Column(mainAxisAlignment: MainAxisAlignment.center,children: [
            const Text("Opina sobre", style: TextStyle(fontSize: 25),),
            Text(title, style: const TextStyle(fontSize: 35),)
          ],)),
      const SizedBox(height: 100,),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(mainAxisAlignment: MainAxisAlignment.center,children: [
          const SizedBox(width: 30,),
          Row(children: [
            GestureDetector(child: Transform(
              transform: Matrix4.identity()
                ..setEntry(3,1,0)
            ..rotateX(0.0),
            child: Container(
              height: 80, width: 80,
              decoration: BoxDecoration(
                color: _colorTween1.value,
                borderRadius: BorderRadius.circular(30.0*(_animation1.value*_animation1.value)),
                border: Border.all(
                  color: ColorPalette.buttonColorOutilined, // Set your preferred border color
                  width: 6.0, // Set your preferred border width
                ),
              ),
              child: Center(child: Text("NO",
                style: TextStyle(color: _colorTween1S.value,
                    fontWeight: FontWeight.bold, fontSize: 20),),),)
            ),onTap: (){
              if(listRating[i] == 1){
                listRating[i] = 0;
                _animationController1.reverse();
              }else{
                listRating[i] = 1;
                _animationController2.reverse();
                _animationController1.forward();
              }
              setState(() {});
            },),
            const SizedBox(width: 50,),
            GestureDetector(child: Transform.scale(
                scale: _animation2.value,
                child: Container(
                  height: 80, width: 80,
                  decoration: BoxDecoration(
                    color: _colorTween2.value,
                    borderRadius: BorderRadius.circular(30.0*(_animation2.value*_animation2.value)),
                    border: Border.all(
                      color: ColorPalette.primaryColor, // Set your preferred border color
                      width: 6.0, // Set your preferred border width
                    ),
                  ),
                  child: Center(child: Text("SI", style: TextStyle(color: _colorTween2S.value,
                      fontWeight: FontWeight.bold, fontSize: 20),),),)
            ),onTap: (){
              if(listRating[i] == 2){
                listRating[i] = 0;
                _animationController2.reverse();
              }else{
                listRating[i] = 2;
                _animationController1.reverse();
                _animationController2.forward();

              }
              setState(() {});
            },),
          ],),
          const SizedBox(width: 30,),
        ],),)
    ],);
  }
  Widget preguntaAbierta(String title,  TextEditingController controller){
    return Column(children: [
      Container(height: 200, width: MediaQuery.of(context).size.width-200,
          decoration: const BoxDecoration(borderRadius: BorderRadius.vertical(bottom: Radius.circular(200)), color: ColorPalette.backgroundSecondary2Color),
          child: Column(mainAxisAlignment: MainAxisAlignment.center,children: [
            const Text("Opina sobre", style: TextStyle(fontSize: 25),),
            Text(title, style: const TextStyle(fontSize: 35),)
          ],)),
      const SizedBox(height: 20,),
      const Text("¿Qué debemos mejorar en nuestro servicio?", style: TextStyle(fontSize: 30),),
      const SizedBox(height: 20,),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.center,children: [
            Container(width: 200, decoration: const BoxDecoration(color: ColorPalette.shading, borderRadius: BorderRadius.all(Radius.circular(20))),child:
              Padding(padding: const EdgeInsets.all(5),child: Row(children: [
                const Flexible(child: Text("Tiempo de atención"),),
                Checkbox(activeColor: ColorPalette.primaryColor,value: listBool[0], onChanged: (bool? value){
                  listBool[0] = value!;
                  setState(() {});
                })
              ],),),),
            const SizedBox(width: 10,),
            Container(width: 200, decoration: const BoxDecoration(color: ColorPalette.shading, borderRadius: BorderRadius.all(Radius.circular(20))),child:
            Padding(padding: const EdgeInsets.all(5),child: Row(children: [
              const Flexible(child: Text("Calidad de atención"),),
              Checkbox(activeColor: ColorPalette.primaryColor,value: listBool[1], onChanged: (bool? value){
                listBool[1] = value!;
                setState(() {});
              })
            ],),),),
            const SizedBox(width: 10,),
            Container(width: 200, decoration: const BoxDecoration(color: ColorPalette.shading, borderRadius: BorderRadius.all(Radius.circular(20))),child:
            Padding(padding: const EdgeInsets.all(5),child: Row(children: [
              const Flexible(child: Text("Calidad de material"),),
              Checkbox(activeColor: ColorPalette.primaryColor,value: listBool[2], onChanged: (bool? value){
                listBool[2] = value!;
                setState(() {});
              })
            ],),),)
          ],),
          const SizedBox(height: 10,),
          Row(mainAxisAlignment: MainAxisAlignment.center,children: [
            const SizedBox(width: 30,),
            SizedBox(width: MediaQuery.of(context).size.width-300,
              child: TextField(
                controller: controller,
                cursorColor: ColorPalette.primaryColor,
                maxLines: null, // or specify a number, e.g.,  5
                keyboardType: TextInputType.multiline,
                decoration: const InputDecoration(
                  focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: ColorPalette.primaryColor),
                      borderRadius: BorderRadius.all(Radius.circular(20))),
                  enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: ColorPalette.primaryColor),
                      borderRadius: BorderRadius.all(Radius.circular(20))),
                  hintText: 'Introduce tus comentarios aquí',
                ),
              ),),
            const SizedBox(width: 30,),
          ],),
        ],))
    ],);
  }
}

