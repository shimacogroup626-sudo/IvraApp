import 'package:flutter/material.dart';
import 'package:ivra_app/utils/color_palette.dart';
import '../../models/RecepcionMaterialesModels/conteoIncidencias.dart';
import '../../models/RecepcionMaterialesModels/conteoTarima.dart';
import '../../models/RecepcionMaterialesModels/listCapturaMatetrial.dart';
import '../../models/RecepcionMaterialesModels/listIncidenciasMaterial.dart';
import '../../utils/icon_library.dart';
import '../../utils/texts.dart';
import '../../widgets/ElevatedButton.dart';
import '../../widgets/MySwipeTileCard.dart';
import '../../widgets/customAlertDialog.dart';
import '../../widgets/customLongButton.dart';
import '../../widgets/customSnackBar.dart';
import '../../widgets/dropdown_decoration.dart';
import '../../widgets/my_textfieldicon.dart';
import '../../widgets/outlinedButton.dart';

class IncidenciaMaterial extends StatefulWidget {
  List<ListaRegistroMaterial> listCegMaterial;
   IncidenciaMaterial({ super.key, required this.listCegMaterial });

  @override
  _IncidenciaMaterialState createState() => _IncidenciaMaterialState();
}
class _IncidenciaMaterialState extends State<IncidenciaMaterial> {

List<ListaRegistroMaterial> _selectedItems = [];
  late Size size;
  //variables para editar registro
  final inputMaterialEditPrimary = TextEditingController();
  final inputColorEditPrimary = TextEditingController();
  final inputCountEditPrimary = TextEditingController();
  final inputIncidentsEditPrimary = TextEditingController();
  final inputActionToTakeEditPrimary = TextEditingController();
  final inputDeliveredToQualityEditPrimary = TextEditingController();
  final inputtotalPackagesEditPrimary= TextEditingController();
  final inputmeasurementUnitEditPrimary= TextEditingController();
  final NombreMaterial= TextEditingController();
  final ColorMaterial= TextEditingController();
  final ConteoMaterial1= TextEditingController();
  final ConteoMaterial2= TextEditingController();
  final Incidencias = TextEditingController();
  final Accion_Realizar = TextEditingController();
  final Se_Entrega_Calidad = TextEditingController();
  final CantidadMaterial= TextEditingController();



  String selectItem = "Metros";
  String totalEdit ="";
  List<ConteoTarima> listConteoTarima =  [];
  int index = 0;
  String entregaCalidadString = "";

  //Variables para Editar CheckPoints
  bool _checkHumedo = false;
  bool _checkBolsaDanada = false;
  bool _checkSinEtiqProv= false;
  bool _checkEtiqNVisi= false;
  bool _checkDanado = false;
  bool _checkHongo = false;
  bool _checkOtro = false;
  bool _checkMedir = false;
  bool _checkIdentificar = false;
  bool _checkInspeccionar= false;
  bool _checkEmpaquetar= false;
  bool _seEntregaCalidadCheck = false;
  // Listas ConteoInicidencias
  List<ConteoIncidencias> listConteoIncidencias = [];
  List<ListaRegistroMaterial> registrosMateriales = [];
  List<ListaIncidenciaMaterial> incidenciasMateriales = [];

  List<String> listIncidencias = [];
  List<String> listAccionRealizar = [];
  List<ListaRegistroMaterial> listTarimas = [];
  List<ListaRegistroMaterial> listTarimaIncidencia = [];
  @override
  void initState(){
    listTarimas = widget.listCegMaterial!;
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    size = MediaQuery.of(context).size;
    return Scaffold(
        appBar: AppBar(
          title: const Center(
            child: Text(
              'Incidencias de Contenedor',
                style: TextStyle(
                fontSize: 18.0,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          backgroundColor: ColorPalette.amber,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back,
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
            padding: const EdgeInsets.symmetric(
                horizontal: 10.0,
                vertical: 8.0
            ),
            child: Row(
              children: [
                SizedBox(
                  height: MediaQuery.of(context).size.height-100,
                  width: ((MediaQuery.of(context).size.width/5)*4)-20,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10.0),
                      color: Colors.grey[200],
                    ),
                    child: tableCode(),
                  ),
                ),
                const SizedBox(width: 8.0,),
                SizedBox(height: MediaQuery.of(context).size.height-100,
                  width: ((MediaQuery.of(context).size.width/5)*1)-20,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      CustomLongButton(
                        text: 'Registrar',
                        color: ColorPalette.purpleColor2,
                        onPressed: () {
                          _seleccionTarima();
                          //logica del funcionamiento del boton
                        },
                        icon: IconLibrary.iconAddCapture,
                      ),
                      const SizedBox(height: 8.0),
                         CustomLongButton(
                           text: 'Siguiente',
                           onPressed: () {
                           Navigator.of(context).pop();
                        },
                        icon: IconLibrary.iconNext,
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        )
    );
  }
  _seleccionIncidencia(){
    return showDialog(
        context: context,
        builder: (context,){
          return StatefulBuilder(
              builder: (context, setStateDialog){
                return alertDialogAccionARealizarMaterial(setStateDialog, context);
              }
          );
        }
    );
  }
_seleccionTarima() {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return StatefulBuilder(
        builder: (context, setStateDialog) {
          return CustomAlertDialog(
            title: 'Seleccione una tarima',
            actions: [
              Text("Elementos seleccionados: ${listTarimaIncidencia.length} / ${listTarimas.length}"),
              Spacer(),
              ElevatedButtonIVRA(
                text: 'Salir',
                onPressed: () {
                  listTarimaIncidencia.clear();
                  Navigator.pop(context); // Cerrar diálogo
                },
              ),
              ElevatedButtonIVRA(
                text: 'Siguiente',
                onPressed: () {
                  setState(() {}); // Asegurar actualización en la pantalla principal
                  Navigator.pop(context);
                  _seleccionIncidencia();
                  alertDialogIncidenciasMaterial( setStateDialog, context );
                },
              ),
            ],
            content: Row(
              children: [
                SizedBox(
                  width: 500,
                  height: 500,
                  child: ListView.builder(
                    itemCount: listTarimas.length,
                    controller: ScrollController(),
                    itemBuilder: (context, index) {
                      final tarima = listTarimas[index];
                      return _cardTarima(tarima, index, setStateDialog);
                    },
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}


  Widget _cardTarima (ListaRegistroMaterial regMat, index, Function setStateDialog) {
    bool isSelectedContainer = listTarimaIncidencia.contains(regMat);
    return GestureDetector(
      onTap: (){
        print(listTarimaIncidencia);
        setStateDialog((){
          if(isSelectedContainer){
            listTarimaIncidencia.remove(regMat);
          } else {
            listTarimaIncidencia.add(regMat);
          }
        });
      },
      child: Container(
        height: 50,
        width: 200,
        margin: const EdgeInsets.only(bottom:5),
        decoration: BoxDecoration(
        color: isSelectedContainer? ColorPalette.primaryColor: Colors.blue,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
           color: isSelectedContainer? Colors.blue: Colors.grey,
           width: isSelectedContainer? 2.5:1
          )
        ),
        child: Row(
          //mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(width: 10),
            Expanded(
                child: Text(regMat.tarima.toString(), style: TextStyle(color: Colors.white),)),
            Expanded(
                child: Text(regMat.material, style: TextStyle(color: Colors.white))),
            Expanded(
                child: Text(regMat.unidad_medida, style: TextStyle(color: Colors.white))),
            Expanded(
                child: Text(regMat.listConteo.length.toString(), style: TextStyle(color: Colors.white))),
            Expanded(
                child: Text(regMat.material.length as String, style: TextStyle(color: Colors.white)))
          ],
        ),
      ),
    );
  }
  //tabla para mostrar los productos registrados
  Widget tableCode() {
    return Column(
      children: [
        Container(
            decoration: BoxDecoration(
              color: ColorPalette.amber,
              borderRadius: BorderRadius.circular(10.0),
            ),
            // inicio de encabezado
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              child:  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(
                    width: 110.0,
                    child: Text(
                      Texts.materials,
                      style: TextStyle(color: ColorPalette.backgroundColor),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Container(height: 20, color: ColorPalette.backgroundColor,width: 2,),
                  const SizedBox(
                    width: 90.0,
                    child: Text(
                      Texts.color,
                      style: TextStyle(color: ColorPalette.backgroundColor),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Container(height: 20, color: ColorPalette.backgroundColor,width: 2,),
                  const SizedBox(
                    width: 90.0,
                    child: Text(
                      Texts.count,
                      style: TextStyle(color: ColorPalette.backgroundColor),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Container(height: 20, color: ColorPalette.backgroundColor,width: 2,),
                  const SizedBox(
                    width: 90.0,
                    child: Text(
                      Texts.incidents,
                      style: TextStyle(color: ColorPalette.backgroundColor),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Container(height: 20, color: ColorPalette.backgroundColor,width: 2,),
                  const SizedBox(
                    width: 90.0,
                    child: Text(
                      Texts.actionToTake,
                      style: TextStyle(color: ColorPalette.backgroundColor),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Container(height: 20, color: ColorPalette.backgroundColor,width: 2,),
                  const SizedBox(
                    width: 90.0,
                    child: Text(
                      Texts.deliveredToQuality,
                      style: TextStyle(color: ColorPalette.backgroundColor),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),)
        ),
        const SizedBox(height: 5,),
        //fin de encabezado
        Container(
          decoration: BoxDecoration(
            color: ColorPalette.LightYellowColor2,
            borderRadius: BorderRadius.circular(10.0),
            border: Border.all(
              color: ColorPalette.amber, // Set your preferred border color
              width: 6.0, // Set your preferred border width
            ),
          ),
          height: MediaQuery.of(context).size.height-200,
          //crear lists de cards
          child: ListView.builder(
            itemCount: incidenciasMateriales.length,
            itemBuilder: (BuildContext context, int index) {
              return Column(
                children: [
                MySwipeTileCard(
                  colorBasico: ColorPalette.LightYellowColor2,
                  colorLR: ColorPalette.yellowColor,
                  colorRL: ColorPalette.redColor,
                  colorFondo: ColorPalette.backgroundSecondaryColor,
                  containerB: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 9,vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      //inicio de datos de la tabla
                      children: [
                        Container(height: 20, color: ColorPalette.backgroundColor,width: 2,),
                        SizedBox(width: 90,child: Text(
                          incidenciasMateriales[index].material!,
                          textAlign: TextAlign.center,
                        ),),
                        Container(height: 20, color: ColorPalette.backgroundColor,width: 2,),
                        SizedBox(width: 90,child: Text(
                          incidenciasMateriales[index].color!,
                          textAlign: TextAlign.center,
                        ),),
                        Container(height: 20, color: ColorPalette.backgroundColor,width: 2,),
                        SizedBox(width: 90,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Column(
                              children: [
                                for (int i = 0; i < incidenciasMateriales[index].listConteo.length; i ++)...[
                                  Row(
                                    children: [
                                      Text(
                                         incidenciasMateriales[index].listConteo[i].cantidadRollos.toString(),
                                        textAlign: TextAlign.center,
                                      ),
                                      const SizedBox(width: 5.0),
                                      const Text(
                                        'X',
                                        textAlign: TextAlign.center,
                                      ),
                                      const SizedBox(width: 5.0),
                                      Text(
                                        incidenciasMateriales[index].listConteo[i].metraje.toString(),
                                        textAlign: TextAlign.center,
                                      ),
                                      const SizedBox(width: 5.0),
                                      Text(
                                        incidenciasMateriales[index].listConteo[i].unidadMedida,
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                  if(i+1 != incidenciasMateriales[index].listConteo.length)...[
                                    Container(height: 1, width: 90, color: ColorPalette.backgroundThirdColor,)
                                  ]
                                ]
                              ],
                            )
                          ],
                        ),),
                        Container(height: 20, color: ColorPalette.backgroundColor,width: 2,),
                        SizedBox(width: 90,
                          child: Text(
                            incidenciasMateriales[index].listIncidencias.join(', '),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        Container(height: 20, color: ColorPalette.backgroundColor,width: 2,),
                        SizedBox(width: 90,
                          child: Text(
                            incidenciasMateriales[index].listAccionRealizar.join(', '),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        Container(height: 20, color: ColorPalette.backgroundColor,width: 2,),
                        SizedBox(width: 90,
                          child: Switch(
                            value: incidenciasMateriales[index].seEntregaCalidad == 'Si',
                            onChanged: (bool value) {
                              setState(() {
                                incidenciasMateriales[index].seEntregaCalidad = value ? 'Si' : 'No';
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  onTapLR: () {
                    setState(() {
                      inputMaterialEditPrimary.text=incidenciasMateriales[index].material.toString();
                      inputColorEditPrimary.text=incidenciasMateriales[index].color;
                      inputIncidentsEditPrimary.text=incidenciasMateriales[index].listIncidencias.toString();
                      inputActionToTakeEditPrimary.text=incidenciasMateriales[index].listAccionRealizar.toString();
                      inputDeliveredToQualityEditPrimary.text=incidenciasMateriales[index].seEntregaCalidad;
                    });
                    //alertEdit(index);
                    alertEditMaterial(index);
                  },
                  onTapRL: () {
                    // alertDelete(index);
                  },
                  containerRL: const Row(
                    children: [
                      Icon(
                        IconLibrary.iconDelete,
                        color: ColorPalette.textColor,
                      )
                    ],
                  ),
                  containerLR: const Row(
                    children: [
                      Icon(
                        IconLibrary.iconEdit,
                        color: ColorPalette.textColor,
                      )
                    ],
                  ),
                ),
                if(index+1 != incidenciasMateriales.length)...[
                  const Padding(padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Divider(height: 2, color: ColorPalette.backgroundColor, thickness: 2,),)
                ]
              ],);
            },
          ),
        ),
      ],
    );
  }
  Widget alertDialogNombreMaterial(StateSetter setState, BuildContext context){
    return CustomAlertDialog(
      title: 'Introduce el nombre del material',
      content: Padding(
        padding: const EdgeInsets.all(1),
        child: Form(
          child: Column(
            children: [
              const SizedBox(height: 15,),
              MyTextfieldIcon(labelText: 'Nombre del material',
                labelStyle: const TextStyle(fontSize: 15, color: ColorPalette.primaryColor),
                textController: NombreMaterial, colorLine: ColorPalette.primaryColor,
                suffixIcon: const Icon(IconLibrary.iconFile, color: ColorPalette.primaryColor,),
                textStyle: const TextStyle(fontSize: 15), enabled: true, onTap: (){}, toUpperCase: false,
                onChanged: null, ),
            ],
          ),
        ),
      ),
      actions: [
        ElevatedButtonIVRA(
            text: Texts.accept,
            onPressed: () async {
              if(NombreMaterial.text != ""){
               // textEditingControllerNombreMaterial.text = "";
                Navigator.pop(context);
                await showDialog(context: context, barrierDismissible: false,
                    builder:(BuildContext context){
                      return StatefulBuilder(
                          builder: (BuildContext context, StateSetter setState)
                          {
                            return ScaffoldMessenger(child: Builder(
                              builder: (context) => Scaffold(
                                  backgroundColor: Colors.transparent,
                                  body: alertDialogColorMaterial(setState, context)
                              ),
                            )
                            );
                          }
                      );
                    });
              } else {
                CustomSnackBar.showInfoSnackBar(context, "Completa los campos para continuar");
              }
            }
        )
      ],
    );
  }
  Widget alertDialogColorMaterial(StateSetter setState, BuildContext context){
    return CustomAlertDialog(
      title: 'Introduce el color del material',
      content: Padding(
        padding: const EdgeInsets.all(1),
        child: Form(
          child: Column(
            children: [
              const SizedBox(height: 15,),
              MyTextfieldIcon(labelText: 'Color del material',
                labelStyle: const TextStyle(fontSize: 15, color: ColorPalette.primaryColor),
                textController: ColorMaterial, colorLine: ColorPalette.primaryColor,
                suffixIcon: const Icon(IconLibrary.iconEdit, color: ColorPalette.primaryColor,),
                textStyle: const TextStyle(fontSize: 15), enabled: true, onTap: (){}, toUpperCase: false,
                onChanged: null, ),
            ],
          ),
        ),
      ),
      actions: [
        ElevatedButtonIVRA(
            text: Texts.accept,
            onPressed: () async {
              if(ColorMaterial.text != ""){
                //textEditingControllerColorMaterial.text = "";
                Navigator.pop(context);
                await showDialog(context: context, barrierDismissible: false,
                    builder:(BuildContext context){
                      return StatefulBuilder(
                          builder: (BuildContext context, StateSetter setState)
                          {
                            return ScaffoldMessenger(child: Builder(
                              builder: (context) => Scaffold(
                                  backgroundColor: Colors.transparent,
                                  body: alertDialogConteoMaterial(setState, context)
                              ),
                            )//4771760158
                            );
                          }
                      );
                    });

              }else{
                CustomSnackBar.showInfoSnackBar(context, "Completa los campos para continuar");
              }
            }
        )
      ],
    );
  }
  Widget alertDialogConteoMaterial(StateSetter setState, BuildContext context){
    return CustomAlertDialog(
      title: 'Introduce el conteo de materiales',
      content: Padding(
        padding: const EdgeInsets.all(1),
        child: Form(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 350, height: 50, child:
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                SizedBox(width: 50, child:  MyTextfieldIcon(labelText: '',
                  labelStyle: const TextStyle(fontSize: 15, color: ColorPalette.primaryColor),
                  textController: ConteoMaterial1, colorLine: ColorPalette.primaryColor,
                  keyboardType: const TextInputType.numberWithOptions(decimal: false), onChanged: null,
                  textStyle: const TextStyle(fontSize: 15), enabled: true, onTap: (){}, toUpperCase: false,
                ),),
                const Icon(IconLibrary.iconX, color: ColorPalette.textColor,),
                SizedBox(width: 50, child:  MyTextfieldIcon(labelText: '',
                  labelStyle: const TextStyle(fontSize: 15, color: ColorPalette.primaryColor),
                  textController: ConteoMaterial2, colorLine: ColorPalette.primaryColor,
                  keyboardType: const TextInputType.numberWithOptions(decimal: false), onChanged: null,
                  textStyle: const TextStyle(fontSize: 15), enabled: true, onTap: (){}, toUpperCase: false,
                ),),
                SizedBox(width: 100, child: MyDropdown(dropdownItems: const ["Metros", "Piezas"], lugarController: ConteoMaterial1,
                  onPressed: (newValue) {
                    setState(() {
                      selectItem = newValue!;
                    });
                  },
                  selectedItem: selectItem,suffixIcon: const Icon(IconLibrary.iconInventory),
                  textStyle: const TextStyle(color: ColorPalette.primaryColor),
                )),
                GestureDetector(child: Container(decoration: BoxDecoration(color: ColorPalette.primaryColor, borderRadius: BorderRadius.circular(20)),
                  child: const Icon(IconLibrary.iconAdd, color: ColorPalette.backgroundColor,),),onTap: (){
                  String unidadMedida;
                  if(selectItem == "Metros"){
                    unidadMedida = "m";
                  }else{
                    unidadMedida = "pza";
                  }
                  listConteoIncidencias.add(ConteoIncidencias( cantidadRollos:
                  int.parse(ConteoMaterial1.text), metraje:
                  int.parse(ConteoMaterial2.text),
                      unidadMedida: unidadMedida));
                  ConteoMaterial1.text = "";
                  ConteoMaterial2.text = "";
                  setState((){});
                },),
              ],),),
              const SizedBox(height: 15,),
              Container(height: 200, width: 350, decoration: BoxDecoration(color: ColorPalette.backgroundSecondaryColor, borderRadius: BorderRadius.circular(10)),
                child: SingleChildScrollView(
                    child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                      child: Column(mainAxisAlignment: MainAxisAlignment.start,children: [
                        for(int i = 0; i < listConteoIncidencias.length; i++)...[
                          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                            Text(listConteoIncidencias[i].cantidadRollos.toString()),
                            const Text("X"),
                            Text(listConteoIncidencias[i].metraje.toString()),
                            Text(listConteoIncidencias[i].unidadMedida),
                          ],),
                          if(i+1 != listConteoIncidencias.length)...[
                            const Padding(padding: EdgeInsets.symmetric(horizontal: 10),
                              child: Divider(height: 2, color: ColorPalette.backgroundThirdColor, thickness: 2,),)
                          ]
                        ]
                      ],
                      ),)),)
            ],
          ),
        ),
      ),
      actions: [
        OutlinedButtonIVRA(
            text: Texts.accept,
            onPressed: () async {
              Navigator.pop(context);
              await showDialog(context: context, barrierDismissible: false,
                  builder:(BuildContext context){
                    return StatefulBuilder(
                        builder: (BuildContext context, StateSetter setState)
                        {
                          return ScaffoldMessenger(child: Builder(
                            builder: (context) => Scaffold(
                                backgroundColor: Colors.transparent,
                                body: alertDialogAccionARealizarMaterial(setState, context)
                            ),
                          )
                          );
                        }
                    );
                  });
            }
        )
      ],
    );
  }
  Widget alertDialogIncidenciasMaterial(StateSetter setState, BuildContext context){
    return CustomAlertDialog(
      title: 'Seleccionar Incidencia',
      content: Padding(
        padding: const EdgeInsets.all(1),
        child: Column(
          children: [
            const SizedBox(height: 15,),
            CheckboxListTile(
              title: const Text('Humedo'),
              value: _checkHumedo,
              onChanged: (value) {
                setState(() {
                  if(value!){
                    listIncidencias.add("Humedo");
                  }else{
                    listIncidencias.remove("Humdedo");
                  }
                  _checkHumedo = value ?? false;
                });
              },
            ),
            CheckboxListTile(
              title: const Text('Bolsa Dañada'),
              value: _checkBolsaDanada,
              onChanged: (value) {
                setState(() {
                  if(value!){
                    listIncidencias.add("Bolsa Dañada");
                  }else{
                    listIncidencias.remove("Bolsa Dañada");
                  }
                  _checkBolsaDanada = value ?? false;
                });
              },
            ),
            CheckboxListTile(
             title: const Text('Etiqueta No Visible'),
             value: _checkEtiqNVisi,
              onChanged: (value) {
               setState(() {
                 if(value!){
                   listIncidencias.add("Etiqueta No Visible");
                 }else{
                   listIncidencias.remove("Etiqueta No Visible");
                 }
                 _checkEtiqNVisi = value ?? false;
                });
              },
            ),
            CheckboxListTile(
              title: const Text('Sin Etiqueta de Proveedor'),
              value: _checkSinEtiqProv,
              onChanged: (value) {
                setState(() {
                  if(value!){
                    listIncidencias.add("Sin Etiqueta de Proveedor");
                  }else{
                    listIncidencias.remove("Sin Etiqueta de Proveedor");
                  }
                  _checkSinEtiqProv = value ?? false;
                });
              },
            ),
            CheckboxListTile(
              title: const Text('Dañado'),
              value: _checkDanado,
              onChanged: (value) {
                setState(() {
                  if(value!){
                    listIncidencias.add("Dañado");
                  }else{
                    listIncidencias.remove("Dañado");
                  }
                  _checkDanado = value ?? false;
                });
              },
            ),
            CheckboxListTile(
              title: const Text('Por Hongo'),
              value: _checkHongo,
              onChanged: (value) {
                setState(() {
                  if(value!){
                    listIncidencias.add("Por Hongo");
                  }else{
                    listIncidencias.remove("Por Hongo");
                  }
                  _checkHongo = value ?? false;
                });
              },
            ),
            CheckboxListTile(
              title: const Text('Otro'),
              value: _checkOtro,
              onChanged: (value) {
                setState(() {
                  if(value!){
                    listIncidencias.add("Otro");
                  }else{
                    listIncidencias.remove("Otro");
                  }
                  _checkOtro = value ?? false;
                });
              },
            ),
          ],
        ),
      ),
      actions: [
        ElevatedButtonIVRA(
            text: Texts.accept,
            onPressed: () async {
              Incidencias.text = "";
              Incidencias.text = "";
              Navigator.pop(context);
              if(_checkSinEtiqProv == true && _checkEtiqNVisi == false) {
                await showDialog(context: context, barrierDismissible: false,
                    builder: (BuildContext context) {
                      return StatefulBuilder(
                          builder: (BuildContext context,
                              StateSetter setState) {
                            return ScaffoldMessenger(child: Builder(
                              builder: (context) => Scaffold(
                                  backgroundColor: Colors.transparent,
                                  body: alertDialogAccionARealizarMaterial(setState, context)
                                  ),
                            )
                            );
                          }
                      );
                    });
              }else if(_checkSinEtiqProv == false && _checkEtiqNVisi == true) {
                await showDialog(context: context, barrierDismissible: false,
                    builder: (BuildContext context) {
                      return StatefulBuilder(
                          builder: (BuildContext context,
                              StateSetter setState) {
                            return ScaffoldMessenger(child: Builder(
                              builder: (context) => Scaffold(backgroundColor: Colors.transparent,
                                  body: alertDialogAccionARealizarMaterial(setState, context)
                                  ),
                            )
                            );
                          }
                      );
                    });
              }else if(_checkHumedo == true && _checkBolsaDanada == false && _checkDanado == false && _checkHongo == false){
                await showDialog(context: context, barrierDismissible: false,
                    builder: (BuildContext context) {
                      return StatefulBuilder(
                          builder: (BuildContext context,
                              StateSetter setState) {
                            return ScaffoldMessenger(child: Builder(
                              builder: (context) => Scaffold(backgroundColor: Colors.transparent, body: alertDialogNombreMaterial(setState, context)
                                  ),
                            )
                            );
                          }
                      );
                    });
              }else if(_checkHumedo == false && _checkBolsaDanada == true && _checkDanado == false && _checkHongo == false){
                await showDialog(context: context, barrierDismissible: false,
                    builder: (BuildContext context) {
                      return StatefulBuilder(
                          builder: (BuildContext context,
                              StateSetter setState) {
                            return ScaffoldMessenger(child: Builder(
                              builder: (context) => Scaffold(backgroundColor: Colors.transparent, body: alertDialogNombreMaterial(setState, context)
                                  ),
                            )
                            );
                          }
                      );
                    });
              }else if(_checkHumedo == false && _checkBolsaDanada == false && _checkDanado == true && _checkHongo == false){
                await showDialog(context: context, barrierDismissible: false,
                    builder: (BuildContext context) {
                      return StatefulBuilder(
                          builder: (BuildContext context,
                              StateSetter setState) {
                            return ScaffoldMessenger(child: Builder(
                              builder: (context) => Scaffold(backgroundColor: Colors.transparent, body: alertDialogNombreMaterial(setState, context)
                                  ),
                            )
                            );
                          }
                      );
                    });
              }else if(_checkHumedo == false && _checkBolsaDanada == false && _checkDanado == false && _checkHongo == true){
                await showDialog(context: context, barrierDismissible: false,
                    builder: (BuildContext context) {
                      return StatefulBuilder(
                          builder: (BuildContext context,
                              StateSetter setState) {
                            return ScaffoldMessenger(child: Builder(
                              builder: (context) => Scaffold(backgroundColor: Colors.transparent, body: alertDialogNombreMaterial(setState, context)
                                  ),
                            )
                            );
                          }
                      );
                    });
                    }else if(_checkHumedo == true  && _checkBolsaDanada == true && _checkDanado == false  && _checkHongo == false ){
                await showDialog(context: context, barrierDismissible: false,
                    builder: (BuildContext context) {
                      return StatefulBuilder(
                          builder: (BuildContext context,
                              StateSetter setState) {
                            return ScaffoldMessenger(child: Builder(
                              builder: (context) => Scaffold(backgroundColor: Colors.transparent, body: alertDialogNombreMaterial(setState, context)
                                  ),
                            )
                            );
                          }
                      );
                    });
              }else if(_checkHumedo == true  && _checkBolsaDanada == false && _checkDanado == true  && _checkHongo == false ){
                await showDialog(context: context, barrierDismissible: false,
                    builder: (BuildContext context) {
                      return StatefulBuilder(
                          builder: (BuildContext context,
                              StateSetter setState) {
                            return ScaffoldMessenger(child: Builder(
                              builder: (context) => Scaffold(backgroundColor: Colors.transparent, body: alertDialogNombreMaterial(setState, context)
                                  ),
                            )
                            );
                          }
                      );
                    });
              }else if(_checkHumedo == true  && _checkBolsaDanada == false && _checkDanado == false  && _checkHongo == true ){
                await showDialog(context: context, barrierDismissible: false,
                    builder: (BuildContext context) {
                      return StatefulBuilder(
                          builder: (BuildContext context,
                              StateSetter setState) {
                            return ScaffoldMessenger(child: Builder(
                              builder: (context) => Scaffold(backgroundColor: Colors.transparent, body: alertDialogNombreMaterial(setState, context)
                                  ),
                            )
                            );
                          }
                      );
                    });
              }
              else if(_checkHumedo == true  && _checkBolsaDanada == false && _checkDanado == false  && _checkHongo == true ){
                await showDialog(context: context, barrierDismissible: false,
                    builder: (BuildContext context) {
                      return StatefulBuilder(
                          builder: (BuildContext context,
                              StateSetter setState) {
                            return ScaffoldMessenger(child: Builder(
                              builder: (context) => Scaffold(backgroundColor: Colors.transparent, body: alertDialogNombreMaterial(setState, context)
                                  ),
                            )
                            );
                          }
                      );
                    });
              }else if(_checkHumedo == false  && _checkBolsaDanada == true && _checkDanado == true  && _checkHongo == false ){
                await showDialog(context: context, barrierDismissible: false,
                    builder: (BuildContext context) {
                      return StatefulBuilder(
                          builder: (BuildContext context,
                              StateSetter setState) {
                            return ScaffoldMessenger(child: Builder(
                              builder: (context) => Scaffold(backgroundColor: Colors.transparent, body: alertDialogNombreMaterial(setState, context)
                                  ),
                            )
                            );
                          }
                      );
                    });
              }else if(_checkHumedo == false  && _checkBolsaDanada == true && _checkDanado == false  && _checkHongo == true ){
                await showDialog(context: context, barrierDismissible: false,
                    builder: (BuildContext context) {
                      return StatefulBuilder(
                          builder: (BuildContext context,
                              StateSetter setState) {
                            return ScaffoldMessenger(child: Builder(
                              builder: (context) => Scaffold(backgroundColor: Colors.transparent, body: alertDialogNombreMaterial(setState, context)
                                  ),
                            )
                            );
                          }
                      );
                    });
              }else if(_checkHumedo == false  && _checkBolsaDanada == false && _checkDanado == true  && _checkHongo == true ){
                await showDialog(context: context, barrierDismissible: false,
                    builder: (BuildContext context) {
                      return StatefulBuilder(
                          builder: (BuildContext context,
                              StateSetter setState) {
                            return ScaffoldMessenger(child: Builder(
                              builder: (context) => Scaffold(backgroundColor: Colors.transparent, body: alertDialogNombreMaterial(setState, context)
                                  ),
                            )
                            );
                          }
                      );
                    });
              }
                  }
              )
            ],
          );
        }
  Widget alertDialogAccionARealizarMaterial(StateSetter setState, BuildContext context){
    return CustomAlertDialog(
      title: 'Seleccionar Acción a Realizar',
      content: Padding(
        padding: const EdgeInsets.all(1),
        child: Column(
          children: [
            const SizedBox(height: 15,),
            CheckboxListTile(
              title: const Text('Medir'),
              value: _checkMedir,
              onChanged: (value) {
                setState(() {
                  if(value!){
                    listAccionRealizar.add("Medir");
                  }else{
                    listAccionRealizar.remove("Medir");
                  }
                  _checkMedir = value;

                });
              },
            ),
            CheckboxListTile(
              title: const Text('Identificar'),
              value: _checkIdentificar,
              onChanged: (value) {
                setState(() {
                  if(value!){
                    listAccionRealizar.add("Identificar");
                  }else{
                    listAccionRealizar.remove("Identificar");
                  }
                  _checkIdentificar = value;
                });
              },
            ),
            CheckboxListTile(
              title: const Text('Inspeccionar'),
              value: _checkInspeccionar,
              onChanged: (value) {
                setState(() {
                  if(value!){
                    listAccionRealizar.add("Inspeccionar");
                  }else{
                    listAccionRealizar.remove("Inspeccionar");
                  }
                  _checkInspeccionar = value;
                });
              },
            ),
            CheckboxListTile(
              title: const Text('Empaquetar'),
              value: _checkEmpaquetar,
              onChanged: (value) {
                setState(() {
                  if(value!){
                    listAccionRealizar.add("Empaquetar");
                  }else{
                    listAccionRealizar.remove("Empaquetar");
                  }
                  _checkEmpaquetar = value;
                });
              },
            ),
            CheckboxListTile(
              title: const Text('Otro'),
              value: _checkOtro,
              onChanged: (value) {
                setState(() {
                  if(value!){
                    listAccionRealizar.add("Otro");
                  }else{
                    listAccionRealizar.remove("Otro");
                  }
                  _checkOtro = value ;
                });
              },
            ),
          Divider(
            height: 2,
            color: ColorPalette.backgroundThirdColor,
            thickness: 2,
          ),
            CheckboxListTile(
              title: const Text('Se entrega a calidad'),
              value: _seEntregaCalidadCheck,
              onChanged: (value) {
                setState(() {
                  if(value!){
                    entregaCalidadString = 'Se entrregara a calidad';
                  }else if(!value){
                    entregaCalidadString = ' Nose entregara a calidad';
                  }
                  _seEntregaCalidadCheck = value ;
                });
              },
            ),

          ],
        ),
      ),
      actions: [
        ElevatedButtonIVRA(
            text: Texts.accept,
            onPressed: () async {
              addIncidencia(
              material: listTarimaIncidencia.first.material,
              color: listTarimaIncidencia.first.color,
              listConteoIncidencias: listTarimaIncidencia.first.listConteo.toList(),
              listIncidencias: listAccionRealizar ,
              listAccionRealizar: listAccionRealizar,
              seEntregaCalidad: Se_Entrega_Calidad.text,
              );
              // ColorMaterial.text = "";
              // ConteoMaterial1.text = "";
              // ConteoMaterial2.text = "";
              // NombreMaterial.text = "";
              // Se_Entrega_Calidad.text = '';
              // Accion_Realizar.text = "";
              // listConteoIncidencias = [];
              // listIncidencias = [];
              // listAccionRealizar = [];
              Navigator.pop(context);
              if(_checkSinEtiqProv || _checkEtiqNVisi) {
                await showDialog(context: context, barrierDismissible: false,
                    builder: (BuildContext context) {
                      return StatefulBuilder(
                          builder: (BuildContext context,
                              StateSetter setState) {
                            return ScaffoldMessenger(child: Builder(
                              builder: (context) =>
                                  Scaffold(
                                      backgroundColor: Colors.transparent,
                                      body: alertDialogCantidadMaterial(
                                          setState, context)
                                  ),
                            )
                            );
                          }
                      );
                    });
              }else{
              }
            }
        )
      ],
    );
  }
  void addIncidencia(
      {required String material,
      required String color,
      required List<ConteoTarima> listConteoIncidencias,
      required List<String> listIncidencias,
      required List<String> listAccionRealizar,
      required String seEntregaCalidad}){
    ListaIncidenciaMaterial listaIncidenciaMaterial =  ListaIncidenciaMaterial(
        material: material,
        color: color,
        listConteo: listConteoIncidencias,
        listIncidencias: listIncidencias,
        listAccionRealizar: listAccionRealizar,
        seEntregaCalidad: seEntregaCalidad
    );
  }
  Widget alertDialogCantidadMaterial(StateSetter setState, BuildContext context){
    return CustomAlertDialog(
      title: 'Cantidad de Rollos',
      content: Padding(
        padding: const EdgeInsets.all(1),
        child: Form(
          child: Column(
            children: [
              const SizedBox(height: 15,),
              MyTextfieldIcon(labelText: 'Ingrese la Cantidad',
                labelStyle: const TextStyle(fontSize: 15, color: ColorPalette.primaryColor),
                textController: NombreMaterial, colorLine: ColorPalette.primaryColor,
                suffixIcon: const Icon(IconLibrary.iconFile, color: ColorPalette.primaryColor,),
                textStyle: const TextStyle(fontSize: 15), enabled: true, onTap: (){}, toUpperCase: false,
                onChanged: null, ),
            ],
          ),
        ),
      ),
      actions: [
        OutlinedButtonIVRA(
            text: Texts.cancel,
            onPressed: () {
              Navigator.pop(context);
            }),
        ElevatedButtonIVRA(
            text: Texts.accept,
            onPressed: () async {
              Navigator.of(context).pop();
            }
        )
      ],
    );
  }
  Future<dynamic> alertEditMaterial(int index) {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState1) {
            return CustomAlertDialog(
              title: 'Editar registro',
              content:Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Text('Tarima',style: TextStyle(fontSize: 16,color: ColorPalette.primaryColor),),
                            Text('1', style: const TextStyle(fontSize: 16)),
                          ],
                        ),
                      ),
                      Expanded(
                        child:
                        MyTextfieldIcon(
                          labelText: 'Material',
                          labelStyle: const TextStyle(
                            color: ColorPalette.primaryColor,
                          ),
                          textStyle: const TextStyle(
                            fontSize: 14,
                            color: ColorPalette.primaryColor,
                          ),
                          textController: inputMaterialEditPrimary,
                          colorLine: ColorPalette.primaryColor,
                          enabled: true,
                          toUpperCase: false,
                          keyboardType: TextInputType.number,
                          onChanged: (text) {
                            setState1(() {
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child:
                        MyTextfieldIcon(
                          labelText: 'Color',
                          labelStyle: const TextStyle(
                            color: ColorPalette.primaryColor,
                          ),
                          textStyle: const TextStyle(
                            fontSize: 14,
                            color: ColorPalette.primaryColor,
                          ),
                          textController: inputColorEditPrimary,
                          colorLine: ColorPalette.buttonColorOutilined,
                          enabled: true,
                          toUpperCase: true,
                          keyboardType: TextInputType.number,
                        ),
                      ),

                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child:
                        MyTextfieldIcon(
                          labelText: 'Bultos',
                          labelStyle: const TextStyle(
                            color: ColorPalette.primaryColor,
                          ),
                          textStyle: const TextStyle(
                            fontSize: 14,
                            color: ColorPalette.primaryColor,
                          ),
                          textController:  inputtotalPackagesEditPrimary,
                          colorLine: ColorPalette.primaryColor,
                          enabled: true,
                          toUpperCase: false,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child:
                        MyTextfieldIcon(
                          labelText: 'Unidad de medida',
                          labelStyle: const TextStyle(
                            color: ColorPalette.primaryColor,
                          ),
                          textStyle: const TextStyle(
                            fontSize: 14,
                            color: ColorPalette.primaryColor,
                          ),
                          textController:  inputmeasurementUnitEditPrimary,
                          colorLine: ColorPalette.primaryColor,
                          enabled: true,
                          toUpperCase: false,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              actions: <Widget>[
                OutlinedButtonIVRA(
                  text: Texts.cancel,
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
                ElevatedButtonIVRA(
                  text: 'GUARDAR',
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  // void saveMaterial(
  //     List<ConteoIncidencias> listConteoIncidencias,
  //     String material,
  //     String color,
  //     List<String> listIncidencias,
  //     List<String> listAccionRealizar,
  //     String seEntregaCalidad
  //     )  {
  //   ListaIncidenciaMaterial listaIncidenciaMaterial =  ListaIncidenciaMaterial(
  //       material: material,
  //       color: color,
  //       listConteo: listConteoIncidencias,
  //       listIncidencias: listIncidencias,
  //       listAccionRealizar: listAccionRealizar,
  //       seEntregaCalidad: seEntregaCalidad
  //   );
  //       incidenciasMateriales.add(listaIncidenciaMaterial);
  //       setState((){});
  // }

  _addToTable(){
    incidenciasMateriales.add(ListaIncidenciaMaterial(
        material: listTarimaIncidencia[index].material,
        color: listTarimaIncidencia[index].color,
        listConteo: listTarimaIncidencia.first.listConteo.toList(),
        listIncidencias: listIncidencias,
        listAccionRealizar: listAccionRealizar,
        seEntregaCalidad: entregaCalidadString
    ));
  }
  }

class ListaRegistroMaterial2 {
  final String material;
  String color;
  List<ConteoTarima> listConteo;
  List<String> listIncidencias;
  List<String> listAccionRealizar;
  String seEntregaCalidad;
  ListaRegistroMaterial2({
    required this.material,
    required this.color,
    required this.listConteo,
    required this.listIncidencias,
    required this.listAccionRealizar,
    required this.seEntregaCalidad,
  });
}

class ListaIncidencia2{
  String? material;
  String? color;
  List<ConteoTarima> listConteo;
  List<String> listIncidencias;
  List<String> listAccionRealizar;
  String seEntregaCalidad;
  bool selected;

  ListaIncidencia2({
    this.material,
    this.color,
    required this.listConteo,
    required this.listIncidencias,
    required this.listAccionRealizar,
    this.seEntregaCalidad = 'No',
    this.selected = false,
  });
}