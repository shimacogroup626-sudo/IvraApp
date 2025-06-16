/*
@autor: Fernanda Pastrano
@contacto: fernandadelacruz1002@gmail.com
@fecha creación: 01-12-2023
 */
import 'package:flutter/material.dart';
import 'package:ivra_app/utils/color_palette.dart';
import 'package:ivra_app/utils/icon_library.dart';
import 'package:ivra_app/views/RecepcionMateriales/registro_materiales_detalle.dart';
import '../../widgets/MyDateUtils.dart';
import '../../widgets/my_textfieldicon.dart';
import 'package:ivra_app/widgets/elevatedButton.dart';
import 'package:ivra_app/widgets/customAlertDialog.dart';
import 'package:ivra_app/widgets/outlinedButton.dart';


class Captura_Final_Material extends StatefulWidget {
  const Captura_Final_Material({super.key});
  @override
  _Captura_Final_MaterialState createState() => _Captura_Final_MaterialState();
}

class _Captura_Final_MaterialState extends State<Captura_Final_Material> {
  bool _checkExterior1 = false;
  bool _checkExterior2 = false;
  bool _checkExterior3 = false;
  bool _checkExterior4 = false;
  bool _checkInterior1 = false;
  bool _checkInterior2 = false;
  bool _checkInterior3 = false;
  bool _checkInterior4 = false;
  bool _showChecklist = false;
  bool _isEditingPedido = false;
  bool _isEditingCandado = false;
  bool _isEditingRecibe = false;
  bool _isEditingEtiqueta = false;
  bool _isEditingPlacas = false;
  TextEditingController inputController = TextEditingController();
  TextEditingController inputtController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: const Center(
            child: const Text(
              'Recepción y Registro de Mercancía por Contenedor',
              style: TextStyle(
                fontSize: 18.0,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          backgroundColor: ColorPalette.primaryColor,
          leading: IconButton(
            icon: const Icon(
              IconLibrary.iconBack,
              color: Colors.white,
              size: 30.0,
            ),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            child: Column(
              children: [
                const SizedBox(height: 15),
                const Divider(
                  color: ColorPalette.primaryColor,
                  thickness: 20.0,
                ),
                const SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8.0),
                            decoration: BoxDecoration(
                              color: ColorPalette.backgroundSecondaryColor,
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 2),
                                Container(decoration: BoxDecoration(color: ColorPalette.primaryColor, borderRadius: BorderRadius.circular(10)),
                                  child: const Padding(padding: EdgeInsets.all(5),child: Text(
                                    'EXTERIOR',
                                    style: TextStyle(
                                      color: ColorPalette.backgroundColor,
                                    ),
                                  ),),),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    Checkbox(
                                      value: _checkExterior1,
                                      onChanged: (bool? value) {
                                        setState(() {
                                          _checkExterior1 = value ?? false;
                                        });
                                      },
                                    ),
                                    Text('Daños(abolladuras,etc)'),
                                  ],
                                ),
                                SizedBox(height: 5),
                                Row(
                                  children: [
                                    Checkbox(
                                      value: _checkExterior2,
                                      onChanged: (bool? value) {
                                        setState(() {
                                          _checkExterior2 = value ?? false;
                                        });
                                      },
                                    ),
                                    Text('Candado Manipulado'),
                                  ],
                                ),
                                SizedBox(height: 2),
                                Row(
                                  children: [
                                    Checkbox(
                                      value: _checkExterior3,
                                      onChanged: (bool? value) {
                                        setState(() {
                                          _checkExterior3 = value ?? false;
                                        });
                                      },
                                    ),
                                    Text('Golpes'),
                                  ],
                                ),
                                SizedBox(height: 2),
                                Row(
                                  children: [
                                    Checkbox(
                                      value: _checkExterior4,
                                      onChanged: (bool? value) {
                                        setState(() {
                                          _checkExterior4 = value ?? false;
                                        });
                                      },
                                    ),
                                    Text('En buenas condiciones'),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: EdgeInsets.fromLTRB(16, 16, 16, 150),
                            child: MyTextfieldIcon(
                              colorLine: ColorPalette.textColor,
                              enabled: true,
                              labelStyle: TextStyle(),
                              labelText: 'Otros',
                              onTap: () {},
                              suffixIcon: null,
                              textController: inputController,
                              textStyle: TextStyle(),
                              toUpperCase: false,
                              onChanged: (value) {
                                // Acciones al cambiar el contenido del campo de texto
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: EdgeInsets.all(8.0),
                            decoration: BoxDecoration(
                              color: ColorPalette.backgroundSecondaryColor,
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 2),
                                Container(decoration: BoxDecoration(
                                    color: ColorPalette.primaryColor,
                                    borderRadius: BorderRadius.circular(10)),
                                  child: const Padding(padding: EdgeInsets.all(5),child: Text(
                                    'INTERIOR',
                                    style: TextStyle(
                                      color: ColorPalette.backgroundColor,
                                    ),
                                  ),),),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    Checkbox(
                                      value: _checkInterior1,
                                      onChanged: (bool? value) {
                                        setState(() {
                                          _checkInterior1 = value ?? false;
                                        });
                                      },
                                    ),
                                    Text('Sucio'),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Row(
                                  children: [
                                    Checkbox(
                                      value: _checkInterior2,
                                      onChanged: (bool? value) {
                                        setState(() {
                                          _checkInterior2 = value ?? false;
                                        });
                                      },
                                    ),
                                    const Text('Golpeado por dentro'),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    Checkbox(
                                      value: _checkInterior3,
                                      onChanged: (bool? value) {
                                        setState(() {
                                          _checkInterior3 = value ?? false;
                                        });
                                      },
                                    ),
                                    const Text('Mojado'),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    Checkbox(
                                      value: _checkInterior4,
                                      onChanged: (bool? value) {
                                        setState(() {
                                          _checkInterior4 = value ?? false;
                                        });
                                      },
                                    ),
                                    const Text('En buenas condiciones'),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: EdgeInsets.fromLTRB(16, 16, 16, 16),
                            child: MyTextfieldIcon(
                              colorLine: ColorPalette.textColor,
                              enabled: true,
                              labelStyle: TextStyle(),
                              labelText: 'Otros',
                              onTap: () {
                              },
                              suffixIcon: null,
                              textController: inputtController,
                              textStyle: TextStyle(),
                              toUpperCase: false,
                              onChanged: (value) {
                                // Acciones al cambiar el contenido del campo de texto
                              },
                            ),
                          ),
                          Container(
                            margin: EdgeInsets.fromLTRB(100, 50, 16, 16),
                            child: ElevatedButtonIVRA(
                              text: 'SIGUIENTE',
                              onPressed: () {
                                showDialog(
                                  context: context, barrierDismissible: false,
                                  builder: (BuildContext context) {
                                    return CustomAlertDialog(
                                      title: 'ENVIAR FORMULARIO',
                                      content: const Text(
                                          '¿Estas seguro de querer enviar el formulario?'),
                                      actions: [
                                        OutlinedButtonIVRA(
                                          text: 'CANCELAR',
                                          onPressed: () {
                                            Navigator.of(context).pop();
                                          },
                                        ),
                                        ElevatedButtonIVRA(
                                          text: 'ACEPTAR',
                                          onPressed: () {
                                            // Add your logic for accepting the alert here
                                            //Navigator.of(context).pop();
                                            Navigator.pushReplacement(
                                              context,
                                              MaterialPageRoute(builder: (context) => RegistroMaterial(idContenedor: '',)),
                                              //MaterialPageRoute(builder: (context) => InventoryRecords()),
                                            );
                                          },
                                        ),
                                      ],
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        )
    );
  }
  Widget myContainer(TextEditingController textEditingController, String label, double width, IconData icon, Function()? onTap, bool enable){
    return Container(
      width: width,
      height: 50.0,
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: Colors.black12,
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: ColorPalette.primaryColor, fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: width/3*1.8,
            child:
            MyTextfieldIcon(
              textController: textEditingController,
              labelText: "",
              suffixIcon: Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: Icon(icon, color: ColorPalette.primaryColor, size: 25),
              ),
              textStyle: const TextStyle(fontSize: 14),
              colorLine: ColorPalette.primaryColor,
              enabled: enable, toUpperCase: false, onTap: onTap,
            ),
          ),
        ],
      ),
    );
  }
}