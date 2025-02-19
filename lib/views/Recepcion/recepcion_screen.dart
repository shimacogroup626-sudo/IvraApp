import 'package:flutter/material.dart';
import 'package:getwidget/components/progress_bar/gf_progress_bar.dart';
import 'package:ivra_app/models/RecepcionModels/PAPantallaR.dart';
import 'package:ivra_app/controllers/RecepcionControllers/pantallaRecepcionController.dart';
import 'package:ivra_app/utils/color_palette.dart';
import 'dart:async';
import 'package:ivra_app/views/Recepcion/youtubeRecepcion.dart';
import 'package:flutter/services.dart';


class Cliente {
  String nombre;
  int estadoActual;

  Cliente({
    required this.nombre,
    required this.estadoActual,
  });
}

class EstadoPedidoScreen extends StatefulWidget {
  const EstadoPedidoScreen({Key? key}) : super(key: key);

  @override
  _EstadoPedidoScreenState createState() => _EstadoPedidoScreenState();
}

class _EstadoPedidoScreenState extends State<EstadoPedidoScreen>
    with TickerProviderStateMixin {
  ProcedimeintoProvider procedimientoProvider = ProcedimeintoProvider();
  List<Procedimiento> pedidos = [];
  Timer? _timer;
  YoutubeRecepcion llamarYoutube = YoutubeRecepcion();
  List<String> estados = [
    'Registrando pedido', //1
    'Autorizando pedido', //2
    'Surtiendo pedido', //3
    'Generando Nota', //4
  ];
  List<double> porcentajes = [0.25, 0.45, 0.65, 1.0];
  late AnimationController _animationController;
  DateTime currentDate = DateTime.now();

  @override
  void initState() {
    super.initState();
// carpag pedidos al inicio
    fetchPedidos();

    _animationController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );
    _animationController.addListener(() {
      setState(() {});
    });
    // recargar los pedidos cada 1 min
    _timer = Timer.periodic(const Duration(minutes: 1), (timer) {
      fetchPedidos();
      print('Paso 1 minutos');
      //print(DateTime.now().minute);
      //print(DateTime.now().second);
    });
    llamarYoutube.initStateYoutubre();
    //pantalla de forma horizontal 
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  }

  Future<void> fetchPedidos() async {
    await procedimientoProvider.getPedidos();
    setState(() {
      pedidos = procedimientoProvider.pedidos;
    });
  }

//cancelar servcios
  @override
  void dispose() {
    _animationController.dispose();
    _timer?.cancel();
    llamarYoutube.disposeYoutube();
      /*SystemChrome.setPreferredOrientations(
    DeviceOrientation.values,
  );*/
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double fillHeight = 20.0; // Altura de la barra de carga
    // barra superior
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recepción'),
        backgroundColor: ColorPalette.primaryColor,
      ),
      body: Container(
        child: EstadosPedidos(fillHeight),
      ),
      floatingActionButton: llamarYoutube.botonYoutube(context),
      bottomNavigationBar: BottomAppBar(
        child: Container(
          height: 0.0,
          color: ColorPalette.backgroundColor,
          child: const Center(),
        ),
      ),
    );
  }

  SingleChildScrollView EstadosPedidos(double fillHeight) {
    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Column(
            children: [
              for(int i = 0; i < pedidos.length; i++)...[
                Row(children: [
                  if(i%2==0)...[
                    SizedBox(width: MediaQuery.of(context).size.width/2,child: Column(children: [
                      Card(shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
                        elevation: 10,child:
                        Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                const Text(
                                  ' Cliente: ',
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: ColorPalette.primaryColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  pedidos[i].cliente,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.normal,
                                  ),
                                ),

                              ],),
                              const SizedBox(height: 10),
                              /*Container(
                        height: fillHeight,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.black),
                        ),
                        //Animacion
                        child: AnimatedBuilder(
                          animation: _animationController,
                          builder: (context, child) {
                            double fillPercentage = pedido.estado_Clave > 0
                                ? _animationController
                                .drive(Tween(
                                begin: porcentajes[pedido.estado_Clave - 1],
                                end: porcentajes[pedido.estado_Clave - 1]))
                                .value
                                : 0.0;
                            //barra
                            return Stack(
                              children: [
                                Positioned(
                                  top: 0,
                                  bottom: 0,
                                  child: Container(
                                    width: MediaQuery.of(context).size.width *
                                        fillPercentage,
                                    color: ColorPalette.primaryColor,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),*/
                              GFProgressBar(
                                animationDuration: 2500,
                                animation: true,
                                percentage: (pedidos[i].estado_Clave/4),
                                lineHeight: 25,
                                alignment: MainAxisAlignment.spaceBetween,
                                backgroundColor: ColorPalette.backgroundSecondaryColor,
                                progressBarColor: ColorPalette.primaryColor,
                                /*child: Text('${((pedido.estado_Clave/4)*100).toString()}%', textAlign: TextAlign.end,
                          style: const TextStyle(fontSize: 16, color: Colors.white),
                        ),*/
                              ),
                              const SizedBox(height: 10),
                              // Estados
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: estados.map((estado) {
                                  int index = estados.indexOf(estado);
                                  bool isCurrentState = index == pedidos[i].estado_Clave - 1;
                                  IconData iconData;
                                  Color iconColor;
                                  Color textColor;
                                  switch (index) {
                                    case 0:
                                      iconData = Icons.assignment;
                                      iconColor = isCurrentState
                                          ? ColorPalette.primaryColor
                                          : ColorPalette.disabled;
                                      textColor = isCurrentState
                                          ? ColorPalette.primaryColor
                                          : ColorPalette.disabled;
                                      break;
                                    case 1:
                                      iconData = Icons.check;
                                      iconColor = isCurrentState
                                          ? ColorPalette.primaryColor
                                          : ColorPalette.disabled;
                                      textColor = isCurrentState
                                          ? ColorPalette.primaryColor
                                          : ColorPalette.disabled;
                                      break;
                                    case 2:
                                      iconData = Icons.build;
                                      iconColor = isCurrentState
                                          ? ColorPalette.primaryColor
                                          : ColorPalette.disabled;
                                      textColor = isCurrentState
                                          ? ColorPalette.primaryColor
                                          : ColorPalette.disabled;
                                      break;
                                    case 3:
                                      iconData = Icons.note;
                                      iconColor =
                                      isCurrentState ? ColorPalette.greenMenuColor : ColorPalette.disabled;
                                      textColor =
                                      isCurrentState ? ColorPalette.greenMenuColor : ColorPalette.disabled;
                                      break;
                                    case 4:
                                      iconData = Icons.note;
                                      iconColor =
                                      isCurrentState ? ColorPalette.greenMenuColor : ColorPalette.disabled;
                                      textColor =
                                      isCurrentState ? ColorPalette.greenMenuColor : ColorPalette.disabled;
                                      break;
                                    default:
                                      iconData = Icons.circle;
                                      iconColor = Colors.grey;
                                      textColor = Colors.grey;
                                  }
                                  return Column(
                                    children: [
                                      Icon(
                                        iconData,
                                        color: iconColor,
                                      ),
                                      SizedBox(width: 100,child:
                                      Row(children: [
                                        Flexible(child: Text(
                                          estado,
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: isCurrentState
                                                ? FontWeight.bold
                                                : FontWeight.normal,
                                            color: textColor,
                                          ),textAlign: TextAlign.center,
                                        ),)
                                      ],)
                                        ,)
                                    ],
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 20),
                            ],
                          ),),)
                    ],),),
                    if(i+1 < pedidos.length)...[
                      SizedBox(width: MediaQuery.of(context).size.width/2,child: Column(children: [
                        Card(shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
                          elevation: 10,child:
                          Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(children: [
                                  const Text(
                                    ' Cliente: ',
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: ColorPalette.primaryColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    pedidos[i+1].cliente,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.normal,
                                    ),
                                  ),

                                ],),
                                const SizedBox(height: 10),
                                /*Container(
                        height: fillHeight,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.black),
                        ),
                        //Animacion
                        child: AnimatedBuilder(
                          animation: _animationController,
                          builder: (context, child) {
                            double fillPercentage = pedido.estado_Clave > 0
                                ? _animationController
                                .drive(Tween(
                                begin: porcentajes[pedido.estado_Clave - 1],
                                end: porcentajes[pedido.estado_Clave - 1]))
                                .value
                                : 0.0;
                            //barra
                            return Stack(
                              children: [
                                Positioned(
                                  top: 0,
                                  bottom: 0,
                                  child: Container(
                                    width: MediaQuery.of(context).size.width *
                                        fillPercentage,
                                    color: ColorPalette.primaryColor,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),*/
                                GFProgressBar(
                                  animationDuration: 2500,
                                  animation: true,
                                  percentage: (pedidos[i+1].estado_Clave/4),
                                  lineHeight: 25,
                                  alignment: MainAxisAlignment.spaceBetween,
                                  backgroundColor: ColorPalette.backgroundSecondaryColor,
                                  progressBarColor: ColorPalette.primaryColor,
                                  /*child: Text('${((pedido.estado_Clave/4)*100).toString()}%', textAlign: TextAlign.end,
                          style: const TextStyle(fontSize: 16, color: Colors.white),
                        ),*/
                                ),
                                const SizedBox(height: 10),
                                // Estados
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  children: estados.map((estado) {
                                    int index = estados.indexOf(estado);
                                    bool isCurrentState = index == pedidos[i+1].estado_Clave - 1;
                                    IconData iconData;
                                    Color iconColor;
                                    Color textColor;
                                    switch (index) {
                                      case 0:
                                        iconData = Icons.assignment;
                                        iconColor = isCurrentState
                                            ? ColorPalette.primaryColor
                                            : ColorPalette.disabled;
                                        textColor = isCurrentState
                                            ? ColorPalette.primaryColor
                                            : ColorPalette.disabled;
                                        break;
                                      case 1:
                                        iconData = Icons.check;
                                        iconColor = isCurrentState
                                            ? ColorPalette.primaryColor
                                            : ColorPalette.disabled;
                                        textColor = isCurrentState
                                            ? ColorPalette.primaryColor
                                            : ColorPalette.disabled;
                                        break;
                                      case 2:
                                        iconData = Icons.build;
                                        iconColor = isCurrentState
                                            ? ColorPalette.primaryColor
                                            : ColorPalette.disabled;
                                        textColor = isCurrentState
                                            ? ColorPalette.primaryColor
                                            : ColorPalette.disabled;
                                        break;
                                      case 3:
                                        iconData = Icons.note;
                                        iconColor =
                                        isCurrentState ? ColorPalette.greenMenuColor : ColorPalette.disabled;
                                        textColor =
                                        isCurrentState ? ColorPalette.greenMenuColor : ColorPalette.disabled;
                                        break;
                                      case 4:
                                        iconData = Icons.note;
                                        iconColor =
                                        isCurrentState ? ColorPalette.greenMenuColor : ColorPalette.disabled;
                                        textColor =
                                        isCurrentState ? ColorPalette.greenMenuColor : ColorPalette.disabled;
                                        break;
                                      default:
                                        iconData = Icons.circle;
                                        iconColor = Colors.grey;
                                        textColor = Colors.grey;
                                    }
                                    return Column(
                                      children: [
                                        Icon(
                                          iconData,
                                          color: iconColor,
                                        ),
                                        SizedBox(width: 100,child:
                                        Row(children: [
                                          Flexible(child: Text(
                                            estado,
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: isCurrentState
                                                  ? FontWeight.bold
                                                  : FontWeight.normal,
                                              color: textColor,
                                            ),textAlign: TextAlign.center,
                                          ),)
                                        ],)
                                          ,)
                                      ],
                                    );
                                  }).toList(),
                                ),
                                const SizedBox(height: 20),
                              ],
                            ),),)
                      ],),)
                    ]
                  ],

                ],)
              ],
            ]
          ),
        ],
      ),
    );
  }
}
