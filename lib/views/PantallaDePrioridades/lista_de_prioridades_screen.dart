import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../controllers/ListaPrioridadesController/ListaPrioridadesApiController.dart';
import '../../models/ListaPrioridadesModels/listaPrioridades.dart';
import '../../utils/color_palette.dart';
import 'package:intl/intl.dart';

import '../../widgets/appBar_decoration.dart';

class ListaPrioridadesScreen extends StatefulWidget {
  const ListaPrioridadesScreen({Key? key}) : super(key: key);

  @override
  _ListaPrioridadesScreenState createState() => _ListaPrioridadesScreenState();
}
//Se inicializan las variables que se utilizarán para los diferentes métodos
class _ListaPrioridadesScreenState extends State<ListaPrioridadesScreen> {
  List<Prioridad> _listaPrioridades = [];
  List<String> _referencias = [];
  String _referenciaSeleccionada = '';
  bool _isLoading = true;
  late Timer _timer;
  late String _fechaHora = '';

  @override
  void initState() {
    super.initState();
    _getPrioridades();
    _startTimer();
    _updateReferencia();
    _fechaHora = DateFormat('d MMM yyyy \n hh:mm a').format(DateTime.now());
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight
    ]);
  }


  @override
  void dispose() {
    //Para que la disposición de la ventana sea en modo tableta, o de lo contrario marque error
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    _timer.cancel();
    super.dispose();
  }

  @override
  //El widget principal donde se contruye las ventana y donde se mandan llamar los demás widgets
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: myAppBar("Lista de prioridades", null, context),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: 10,),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            // Referencia y Fecha
            child: Container(
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: ColorPalette.backgroundSecondaryColor),
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'REFERENCIA: ${_referenciaSeleccionada ?? 'Cargando...'}', // Mostrar el valor de referencia seleccionada
                      style: TextStyle(fontSize: 20, color: Colors.black),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      "$_fechaHora",
                      style: TextStyle(fontSize: 20, color: Colors.black),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Pedidos actuales
          FutureBuilder<int>(
            future: _sumarPedidos(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }
              int countPedidos = snapshot.data ?? 0;
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Container(
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: ColorPalette.primaryColor),
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    'Pedidos actuales: $countPedidos', // Mostrar la cantidad de pedidos
                    textAlign: TextAlign.start,
                    style: TextStyle(fontSize: 20, color: Colors.white),
                  ),
                ),
              );
            },
          ),
          // Lista de prioridades
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator())
                : _listaPrioridades.isNotEmpty
                ? ListView.builder(
              itemCount: _listaPrioridades.length,
              itemBuilder: (BuildContext context, int index) {
                final prioridad = _listaPrioridades[index];
                if (_referenciaSeleccionada.isEmpty ||
                    prioridad.referencia == _referenciaSeleccionada) {
                  return cardPrioridad(prioridad, index); // Pasar el índice aquí
                } else {
                  return SizedBox.shrink();
                }
              },
            )
                : Center(child: Text('No hay prioridades disponibles')),
          ),
        ],
      ),
    );
  }

  Widget cardPrioridad(Prioridad prioridad, int index) {
    String formatoFechaEntrega = DateFormat('yyyy-MM-dd').format(prioridad.entrega);
    String mensaje = mensajeEntrega(formatoFechaEntrega);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Container(
        width: MediaQuery.of(context).size.width / 2 - 20, // Tamaño de la mitad de la pantalla
        decoration: BoxDecoration(
          color: Colors.blue[50], // Color de fondo azul
          borderRadius: BorderRadius.circular(12), // Bordes redondeados
        ),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              // Columna 1: Cliente y Serie
              Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "CLIENTE:",
                      style: TextStyle(
                        color: ColorPalette.primaryColor,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      prioridad.cliente,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      "Serie:",
                      style: TextStyle(
                        color: ColorPalette.primaryColor,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      prioridad.serie,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              // Columna 2: Pedido y Fecha de entrega
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Pedido:",
                      style: TextStyle(
                        color: ColorPalette.primaryColor,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      prioridad.pedido.toString(),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      "Fecha de entrega:",
                      style: TextStyle(
                        color: ColorPalette.primaryColor,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      formatoFechaEntrega,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              // Columna 3: Icono y mensaje de entrega
              Expanded(
                flex: 3,
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.local_shipping,
                          color: ColorPalette.primaryColor,
                          size: 75.0,
                        ),
                        SizedBox(width: 5), // Espacio entre el icono y el mensaje
                        mensajeEntregaWidget(mensaje),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String mensajeEntrega(String fecha) {
    // Convertir la fecha de entrega a objeto DateTime
    List<String> fechas = fecha.split("-");
    int anio = int.parse(fechas[0]); // Concatenar correctamente el año
    DateTime date = DateTime(anio, int.parse(fechas[1]), int.parse(fechas[2]));

    // Obtener la fecha actual
    DateTime today = DateTime.now();

    // Imprimir las fechas para diagnosticar
    print('Fecha de entrega: $date');
    print('Fecha actual: $today');

    // Calcular la diferencia en días entre la fecha de entrega y la fecha actual
    int diferenciaEnDias = date.difference(today).inDays;
    print('Diferencia en días: $diferenciaEnDias');

    // Comparar las fechas y determinar el mensaje
    if (diferenciaEnDias == 0) {
    return 'On Time';
    } else if (diferenciaEnDias < 0) {
    return 'On Delay';
    } else {
    return 'On Time';
    }
  }

  //Para definir el color que tendra el mensaje sea rojo o verde dependiendo del caso
  Widget mensajeEntregaWidget(String mensaje) {
    Color color;
    if (mensaje == 'On Delay') {
      color = ColorPalette.redYColor;
    } else {
      color = ColorPalette.greenMenuColor;
    }
    return Text(
      mensaje,
      style: TextStyle(
        color: color,
        fontSize: 23,
        fontWeight: FontWeight.bold,
      ),
    );
  }

//Para contar los pedidos dependiendo de la referencia que tengan
  Future<int> _sumarPedidos() async {
    int countPedidos = 0;
    for (var prioridad in _listaPrioridades) {
      if (_referenciaSeleccionada.isEmpty || prioridad.referencia == _referenciaSeleccionada) {
        countPedidos++;
      }
    }
    return countPedidos;
  }

  //Para obtener el tipo de prioridad que es C1, Enviar, etc...
  Future<void> _getPrioridades() async {
    try {
      final controller = ListaPrioridadesApiController();
      final lista = await controller.getPrioridades();
      setState(() {
        _listaPrioridades = lista;
        // Obtener la lista de referencias
        _referencias = lista.map((prioridad) => prioridad.referencia).toSet().toList();
        // Si hay al menos una referencia, mostrar la primera por defecto
        if (_referencias.isNotEmpty) {
          _referenciaSeleccionada = _referencias[0];
        }
        _isLoading = false;
      });
    } catch (e) {
      print('Error al obtener las prioridades: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  //Actualiza la fecha y hora cada minuto
  void _startTimer() {
    _timer = Timer.periodic(Duration(minutes: 1), (timer) {
      // Actualizar la fecha y hora cada segundo
      setState(() {
        _fechaHora = DateFormat('d MMM yyyy\n hh:mm a').format(DateTime.now());
      });
    });
  }
  void _updateReferencia() {
    _timer = Timer.periodic(Duration(seconds: 15), (timer) {
      // Actualizar la fecha y hora cada segundo
      setState(() {
        _changeReferencia(); // Llamar a _changeReferencia() aquí
      });
    });
  }

  //Nos sirve para hacer el cambio de referencia
  void _changeReferencia() {
    int currentIndex = _referencias.indexOf(_referenciaSeleccionada);
    // Calcular el índice de la próxima referencia
    int nextIndex = (currentIndex + 1) % _referencias.length;
    // Actualizar la referencia seleccionada
    _referenciaSeleccionada = _referencias[nextIndex];
  }
}
