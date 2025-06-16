import 'package:flutter/material.dart';
import 'package:ivra_app/controllers/ProductosController/almacenProductoController.dart';
import 'package:ivra_app/controllers/ProductosController/color_producto_controller.dart';
import 'package:ivra_app/controllers/RecepcionMaterialesControllers/contenedorDetailsController.dart';
import 'package:ivra_app/models/ProductosModels/almacenProducto.dart';
import 'package:ivra_app/models/ProductosModels/color_producto_model.dart';
import 'package:ivra_app/models/RecepcionMaterialesModels/conteoTarima.dart';
import 'package:ivra_app/utils/color_palette.dart';
import 'package:ivra_app/utils/texts.dart';
import 'package:ivra_app/widgets/autocomplete_decoration.dart';
import 'package:ivra_app/widgets/customLongButton.dart';
import 'package:ivra_app/widgets/handleException.dart';
import '../../controllers/ProductosController/productoController.dart';
import '../../controllers/RecepcionMaterialesControllers/conteoController.dart';
import '../../models/ProductosModels/producto.dart';
import '../../models/RecepcionMaterialesModels/contenedorConteo_id_model.dart';
import '../../models/RecepcionMaterialesModels/contenedorDetails_id_Model.dart';
import 'package:ivra_app/widgets/dropdown_decoration.dart';
import '../../models/RecepcionMaterialesModels/listCapturaMatetrial.dart';
import '../../utils/icon_library.dart';
import '../../widgets/ElevatedButton.dart';
import '../../widgets/MySwipeTileCard.dart';
import '../../widgets/customAlertDialog.dart';
import '../../widgets/customSnackBar.dart';
import '../../widgets/my_textfieldicon.dart';
import '../../widgets/outlinedButton.dart';
import 'incidencia_materiales.dart';

class RegistroMaterial extends StatefulWidget {
  final String idContenedor;
  const RegistroMaterial({Key? key, required this.idContenedor}) : super(key: key);

  @override
  _RegistroMaterialState createState() => _RegistroMaterialState();
}
class _RegistroMaterialState extends State<RegistroMaterial> {

  List<String> productoString = [];
  List<String> productoColorString = [];
  String nombreMaterial="", colorMaterial = "";

  Producto? productoEncontrado;

  //variables para editar registro
  final TextEditingController inputMaterialEditPrimary = TextEditingController();
  final TextEditingController inputColorEditPrimary = TextEditingController();
  final TextEditingController inputCountEditPrimary = TextEditingController();
  final TextEditingController inputtotalPackagesEditPrimary= TextEditingController();
  final TextEditingController inputmeasurementUnitEditPrimary= TextEditingController();
  final TextEditingController _idContendorD = TextEditingController();
  final TextEditingController _idContenedor = TextEditingController();
  final TextEditingController _nombreMaterial = TextEditingController();
  final TextEditingController _colorMaterial = TextEditingController();
  final TextEditingController _conteoMaterial1 = TextEditingController();
  final TextEditingController _conteoMaterial2 = TextEditingController();
  final TextEditingController _conteo = TextEditingController();
  final TextEditingController _bultosTotales =  TextEditingController();
  final TextEditingController _cantidadTotal = TextEditingController();
  final TextEditingController _tarima = TextEditingController();
  final TextEditingController _conteoMaterial = TextEditingController();

  String selectItem = "Metros";
  String totalEdit ="";
  List<ConteoTarima> listConteoTarima =  [];
  int numTarima = 1;
  List<ListaRegistroMaterial> registrosMateriales = [];
  List<Producto> listProducto = [];
  List<ColorProducto> listColorProducto = [];
  @override
  void initState(){
    _getProducto();
    _getColorProducto();
  super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Center(
          child: Text(
            'Recepción y registro de Mercancía por Contenedor',
              style: TextStyle(
              fontSize: 18.0,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        backgroundColor: ColorPalette.primaryColor,
        actions: const [
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Código:',
                style: TextStyle(
                    fontSize: 10.0,
                    color: Colors.white,
                    fontWeight: FontWeight.bold),
              ),
              Text(
                'Versión:',
                style: TextStyle(
                    fontSize: 10.0,
                    color: Colors.white,
                    fontWeight: FontWeight.bold),
              ),
              Text(
                'Elabora:',
                style: TextStyle(
                    fontSize: 10.0,
                    color: Colors.white,
                    fontWeight: FontWeight.bold),
              ),
            ],
          ),
          SizedBox(width: 8.0),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'R1POPE03',
                style: TextStyle(fontSize: 10.0, color: Colors.white),
              ),
              Text(
                '01',
                style: TextStyle(fontSize: 10.0, color: Colors.white),
              ),
              Text(
                'Lider de Recibo',
                style: TextStyle(fontSize: 10.0, color: Colors.white),
              ),
            ],
          ),
        ],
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
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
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
                      text: 'Capturar',
                      color: ColorPalette.purpleColor2,
                      onPressed: () {
                        showDialog(context: context, barrierDismissible: false,
                            builder:(BuildContext context){
                              return StatefulBuilder(
                                  builder: (BuildContext context, StateSetter setState)
                                  {
                                    return ScaffoldMessenger(child: Builder(
                                      builder: (context) => Scaffold(
                                          backgroundColor: Colors.transparent,
                                          body: alertDialogNombreMaterial(setState, context)
                                      ),
                                    )
                                    );
                                  }
                              );
                            });
                        //logica del funcionamiento del boton
                      },
                       icon: IconLibrary.iconAddCapture,
                    ),
                    const SizedBox(
                        height: 8.0
                    ),
                    CustomLongButton(
                      text: 'Incidencia',
                      color: ColorPalette.amber,
                      onPressed: () {
                        print(registrosMateriales);
                        if(registrosMateriales.isEmpty){
                          CustomSnackBar.showInfoSnackBar(context, 'Por favor agrega contenido a la tarima');
                        } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => IncidenciaMaterial(   listCegMaterial:registrosMateriales,)),
                        );
                        }
                      },
                      icon: IconLibrary.iconIncidence,
                    ),
                    const SizedBox(height: 8.0),
                    CustomLongButton(
                      text: 'Siguiente',
                      onPressed: () {
                        showDialog(
                          context: context, barrierDismissible: false,
                          builder: (BuildContext context) {
                            return CustomAlertDialog(
                              title: 'Finalizar Captura de Datos',
                              content: const Text(
                                  '¿Estas seguro de querer''\n'
                                      'finalizar con la captura de datos?'),
                              actions: [
                                OutlinedButtonIVRA(
                                  text: 'CANCELAR',
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                  },
                                ),
                                ElevatedButtonIVRA(
                                  text: 'ACEPTAR',
                                  onPressed: () async {
                                    // Instanciar los controladores
                                    ContenedorDetailsController contenedorDetailsController = ContenedorDetailsController();
                                    ConteoController conteoController = ConteoController();
                                    for (var registro in registrosMateriales) {
                                      // Crear los objetos de detalles del contenedor y conteo
                                      ContenedoresDetails contenedorDetails = ContenedoresDetails(
                                        idContenedorD: "",
                                        idContenedor: widget.idContenedor,
                                        color: registro.color,
                                        conteo: registro.listConteo.length,
                                        material: registro.material,
                                        bultosTotales: registro.bultosTotales,
                                        cantidadTotal: registro.cantidadTotal,
                                        tarima: "",
                                      );
                                      ContenedorConteo contenedorConteo = ContenedorConteo(
                                        idConteo: "",
                                        idContenedor: "",
                                        cantidad: registro.cantidadTotal,
                                        provision: "",
                                        unidad: "",
                                       );
                                      // Guardar los detalles del contenedor y el conteo
                                      bool guardadoContenedorDetails = await contenedorDetailsController.guardarContenedorDetails(
                                          _idContendorD.text,
                                          _idContenedor.text,
                                          registro.color,
                                          registro.listConteo.length,
                                          registro.material,
                                          registro.bultosTotales,
                                          registro.cantidadTotal,
                                          _tarima.text
                                      );
                                      bool guardadoConteo = await conteoController.guardarConteo(
                                          contenedorConteo.idConteo,
                                          contenedorConteo.idContenedor,
                                          contenedorConteo.cantidad,
                                          contenedorConteo.provision,
                                          contenedorConteo.unidad
                                      );
                                      if (!guardadoContenedorDetails || !guardadoConteo) {
                                        // Mostrar un mensaje de error
                                        CustomSnackBar.showErrorSnackBar(context, "Error al guardar los datos");
                                        return;
                                      }
                                    }
                                  },
                                ),
                              ],
                            );
                          },
                        );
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

  //Para generar un codigo nuevo cada vez
  void generarCodigo(){

  }

  //tabla para mostrar los productos registrados
  Widget tableCode() {
    return Column(
        children: [
          Container(
            decoration: BoxDecoration(
            color: ColorPalette.primaryColor,
            borderRadius: BorderRadius.circular(10.0),
            ),
            // inicio de encabezado
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 10
              ),
             child:  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(
                  width: 90.0,
                  child: Text(
                    Texts.pallet,
                    style: TextStyle(color: ColorPalette.backgroundColor),
                    textAlign: TextAlign.center,
                  ),
                ),
                Container(height: 20, color: ColorPalette.backgroundColor,width: 2,),
                const SizedBox(
                  width: 90.0,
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
                    Texts.totalPackages,
                    style: TextStyle(color: ColorPalette.backgroundColor),
                    textAlign: TextAlign.center,
                  ),
                ),
                Container(height: 20, color: ColorPalette.backgroundColor,width: 2,),
                const SizedBox(
                  width: 90.0,
                  child: Text(
                    "Cantidad total",
                    style: TextStyle(color: ColorPalette.backgroundColor),
                    textAlign: TextAlign.center,
                  ),
                ),
                //Container(height: 20, color: ColorPalette.backgroundColor,width: 1,),
              ],
            ),)
          ),
          const SizedBox(height: 5,),
          //fin de encabezado
        Container(
            decoration: BoxDecoration(
            color: ColorPalette.backgroundSecondaryColor,
            borderRadius: BorderRadius.circular(10.0),
              border: Border.all(
                color: ColorPalette.primaryColor, // Set your preferred border color
                width: 6.0, // Set your preferred border width
              ),
            ),
            height: MediaQuery.of(context).size.height-200,
            //crear lists de cards
            child: ListView.builder(
              itemCount: registrosMateriales.length,
              itemBuilder: (BuildContext context, int index) {
                return Column(
                  children: [
                  MySwipeTileCard(
                    colorBasico: ColorPalette.backgroundSecondaryColor,
                    colorLR: ColorPalette.yellowColor,
                    colorRL: ColorPalette.redColor,
                    colorFondo: ColorPalette.backgroundSecondaryColor,
                    containerB: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 9,vertical: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        //inicio de datos de la tabla
                        children: [
                          SizedBox(width: 90.0, child: Text(
                            registrosMateriales[index].tarima.toString(),
                            textAlign: TextAlign.center,
                          ),),
                          Container(height: 20, color: ColorPalette.backgroundColor,width: 2,),
                          SizedBox(width: 90,child: Text(
                            registrosMateriales[index].material!,
                            textAlign: TextAlign.center,
                          ),),
                          Container(height: 20, color: ColorPalette.backgroundColor,width: 2,),
                          SizedBox(width: 90,child: Text(
                            registrosMateriales[index].color!,
                            textAlign: TextAlign.center,
                          ),),
                          Container(height: 20, color: ColorPalette.backgroundColor,width: 2,),
                          ///Sin scroll
                          SizedBox(width: 90,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Column(mainAxisAlignment: MainAxisAlignment.center,children: [
                                for (int i = 0; i < registrosMateriales[index].listConteo.length; i ++)...[
                                  Row(
                                    children: [
                                      SizedBox(
                                        width: 90,
                                        child: Text(
                                        '${registrosMateriales[index].listConteo[i].cantidadRollos.toString()} X '
                                            '${registrosMateriales[index].listConteo[i].metraje.toString()} ${registrosMateriales[index].listConteo[i].unidadMedida}',
                                        textAlign: TextAlign.center,
                                      ),)
                                    ],
                                  ),
                                  if(i+1 != registrosMateriales[index].listConteo.length)...[
                                    Container(
                                      height: 1,
                                      width: 90,
                                      color: ColorPalette.backgroundThirdColor,
                                    )
                                  ]
                                ]
                              ],),
                            ],
                          ),),
                          Container(
                            width: 2,
                            height: 20,
                            color: ColorPalette.backgroundColor,
                          ),
                          SizedBox(width: 90,
                            child: Text(
                              registrosMateriales[index].bultosTotales.toString(),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          Container(height: 20, color: ColorPalette.backgroundColor,width: 2,),
                          // Cantidad total
                          SizedBox(width: 90,
                            child: Text(
                              registrosMateriales[index].cantidadTotal.toString(),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),),
                    onTapLR: () {
                      setState(() {
                        inputMaterialEditPrimary.text=registrosMateriales[index].material.toString();
                        inputColorEditPrimary.text=registrosMateriales[index].color;
                        inputCountEditPrimary.text="";
                        inputCountEditPrimary.text='';
                        inputtotalPackagesEditPrimary.text=registrosMateriales[index].bultos_totales;
                        inputmeasurementUnitEditPrimary.text=registrosMateriales[index].unidad_medida;
                      });
                      //alertEdit(index);
                      alertEditMaterial(registrosMateriales[index]);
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
                  if(index+1 != registrosMateriales.length)...[
                    const Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: 10
                      ),
                      child: Divider(
                        height: 2,
                        color: ColorPalette.backgroundColor,
                        thickness: 2,
                      ),
                    )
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
              MyAutocomplete(
                  labelText: 'Material',
                  text: nombreMaterial,
                  toUppercase: true,
                  dropdownItems: productoString,
                  suffixIcon: const Icon(IconLibrary.iconFile,
                    color: ColorPalette.primaryColor,),
                  onValueChanged: (value){
                    nombreMaterial = value ?? "";
                  },
                  onValueChange: (value){}
                  ),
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
              if(nombreMaterial != ""){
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

  ///TODO: complete the autocomplete
  Widget alertDialogColorMaterial(StateSetter setState, BuildContext context){
    return CustomAlertDialog(
      title: 'Introduce el color del material',
      content: Padding(
        padding: const EdgeInsets.all(1),
        child: Form(
          child: Column(
            children: [
              const SizedBox(height: 15,),
             /*MyTextfieldIcon(labelText: 'Color del material',
                labelStyle: const TextStyle(fontSize: 15, color: ColorPalette.primaryColor),
                textController: _colorMaterial, colorLine: ColorPalette.primaryColor,
                suffixIcon: const Icon(IconLibrary.iconEdit, color: ColorPalette.primaryColor,),
                textStyle: const TextStyle(fontSize: 15), enabled: true, onTap: (){}, toUpperCase: false,
                onChanged: null, ),
              */
              MyAutocomplete(
                  labelText: 'Color del material',
                  text: colorMaterial,
                  toUppercase: true,
                  dropdownItems: productoColorString,
                  suffixIcon: const Icon(IconLibrary.iconFile,
                    color: ColorPalette.primaryColor,),
                  onValueChanged: (value){
                    colorMaterial = value ?? "";
                  },
                  onValueChange: (value){}
              ),
            ],
          ),
        ),
      ),
      actions: [
        ElevatedButtonIVRA(
            text: Texts.accept,
            onPressed: () async {
              if(colorMaterial != ""){

                Navigator.pop(context);
                await showDialog(context: context,
                    barrierDismissible: false,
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

              } else {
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
              SizedBox(width: 350, height: 50,
                child:  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                 children: [
                SizedBox(width: 50, child:  MyTextfieldIcon(labelText: '',
                  labelStyle: const TextStyle(
                      fontSize: 15,
                      color: ColorPalette.primaryColor),
                  textController: _conteoMaterial1,
                  colorLine: ColorPalette.primaryColor,
                  keyboardType: const TextInputType.numberWithOptions(
                      decimal: false
                  ),
                  onChanged: null,
                  textStyle: const TextStyle(fontSize: 15),
                  enabled: true,
                  onTap: (){},
                  toUpperCase: false,
                  ),
                ),
                const Icon(IconLibrary.iconX, color: ColorPalette.textColor,),
                SizedBox(width: 50,
                  child:  MyTextfieldIcon(labelText: '',
                  labelStyle: const TextStyle(
                      fontSize: 15,
                      color: ColorPalette.primaryColor
                  ),
                  textController: _conteoMaterial2,
                    colorLine: ColorPalette.primaryColor,
                  keyboardType: const TextInputType.numberWithOptions(decimal: false), onChanged: null,
                  textStyle: const TextStyle(fontSize: 15), enabled: true, onTap: (){}, toUpperCase: false,
                ),),
                SizedBox(width: 100, child: MyDropdown(dropdownItems: const ["Metros", "Piezas", "Pares"], lugarController: _conteoMaterial1,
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
                  }else if(selectItem == "Piezas"){
                    unidadMedida = "pzs";
                  }else{
                    unidadMedida = "prs";
                  }
                  if(int.tryParse(_conteoMaterial1.text) == null){
                    CustomSnackBar.showInfoSnackBar(context, "Ingresa una cantidad de rollos completos");
                  }else{
                    listConteoTarima.add(ConteoTarima(
                        idConteo: listConteoTarima.length+1,
                        numTarima: numTarima,
                        cantidadRollos: int.parse(_conteoMaterial1.text), metraje: double.parse(_conteoMaterial2.text),
                        unidadMedida: unidadMedida));
                    _conteoMaterial1.text = "";
                    _conteoMaterial2.text = "";
                    setState((){});
                  }
                },),
              ],),),
              const SizedBox(height: 15,),
              Container(height: 200, width: 350,
                decoration: BoxDecoration(
                    color: ColorPalette.backgroundSecondaryColor,
                    borderRadius: BorderRadius.circular(10)
                ),
                child: SingleChildScrollView(
                 child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  child: Column(mainAxisAlignment: MainAxisAlignment.start,children: [
                  for(int i = 0; i < listConteoTarima.length; i++)...[
                    Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                      Text(listConteoTarima[i].cantidadRollos.toString()),
                      const Text("X"),
                      Text(listConteoTarima[i].metraje.toString()),
                      Text(listConteoTarima[i].unidadMedida),
                    ],),
                    if(i+1 != listConteoTarima.length)...[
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
            text: "Continuar",
            onPressed: ()async {
              if(listConteoTarima.isNotEmpty) {
                saveMaterial(
                    listConteoTarima,
                    numTarima,
                    nombreMaterial,
                    colorMaterial,
                    listConteoTarima.length.toString(),
                    selectItem
                );
                    nombreMaterial="";
                    colorMaterial = "";
                    _conteoMaterial1.text = "";
                    _conteoMaterial2.text = "";
                    _nombreMaterial.text = "";
                    listConteoTarima = [];
                Navigator.pop(context);
                await showDialog(context: context,
                    barrierDismissible: false,
                    builder: (BuildContext context) {
                      return StatefulBuilder(
                          builder: (BuildContext context, StateSetter setState) {
                            return ScaffoldMessenger(child: Builder(
                              builder: (context) => Scaffold(
                                      backgroundColor: Colors.transparent,
                                      body: alertDialogConfirmacionMaterial(setState, context)
                                  ),
                            )
                            );
                          }
                      );
                    });
              }else{
                CustomSnackBar.showInfoSnackBar(context, "Ingresa  el conteo para continuar");
              }
            }
        )
      ],
    );
  }
  Widget alertDialogConfirmacionMaterial(StateSetter setState, BuildContext context){
    return CustomAlertDialog(
      title: '¿Deseas registrar en la misma''\n'
             'tarima un material diferente?',
      content: Padding(
        padding: const EdgeInsets.all(1),
      ),
      actions: [
        OutlinedButtonIVRA(
            text: Texts.no,
            onPressed: () {
              numTarima++;

              Navigator.of(context).pop();
              /*Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => RegistroMaterial()),
                //MaterialPageRoute(builder: (context) => InventoryRecords()),
              );
               */
            }),
        ElevatedButtonIVRA(
            text: Texts.yes,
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
                                body: alertDialogNombreMaterial(setState, context)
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

  Future<dynamic> alertEditMaterial(ListaRegistroMaterial registroMaterial) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState1) {
            return CustomAlertDialog(
              title: 'Editar registro',
              content: Column(
                children: [
                  Row(
                    children: [
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Text('Tarima', style: TextStyle(fontSize: 16, color: ColorPalette.primaryColor)),
                            Text('1', style: const TextStyle(fontSize: 16)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: MyTextfieldIcon(
                          labelText: 'Material',
                          labelStyle: const TextStyle(color: ColorPalette.primaryColor),
                          textStyle: const TextStyle(fontSize: 14, color: ColorPalette.primaryColor),
                          textController: inputMaterialEditPrimary,
                          colorLine: ColorPalette.buttonColorOutilined,
                          enabled: true,
                          toUpperCase: true,
                          keyboardType: TextInputType.text,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: MyTextfieldIcon(
                          labelText: 'Color',
                          labelStyle: const TextStyle(color: ColorPalette.primaryColor),
                          textStyle: const TextStyle(fontSize: 14, color: ColorPalette.primaryColor),
                          textController: inputColorEditPrimary,
                          colorLine: ColorPalette.buttonColorOutilined,
                          enabled: true,
                          toUpperCase: true,
                          keyboardType: TextInputType.text,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    height: 200,
                    width: 350,
                    decoration: BoxDecoration(
                      color: ColorPalette.backgroundSecondaryColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: registroMaterial.listConteo.map((ConteoTarima conteo) {
                            return MySwipeTileCard(
                                colorBasico: ColorPalette.backgroundSecondaryColor,
                                colorLR: ColorPalette.yellowColor,
                                colorRL: ColorPalette.redColor,
                                colorFondo: ColorPalette.backgroundSecondaryColor,
                                containerB: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 9,vertical: 10),
                                child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                 children: [
                                   Text(conteo.cantidadRollos.toString()),
                                  const Text("X"),
                                  Text(conteo.metraje.toString()),
                                  Text(conteo.unidadMedida),
                                 ],
                                  ),
                                ),
                                onTapLR: (){
                                },
                                onTapRL: (){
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
                          );
                        }).toList(),
                      ),
                    ),
                  ),),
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
                    // Actualizar la interfaz de usuario
                    setState(() {});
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
  void saveMaterial(
      List<ConteoTarima> listConteoTarima, int tarima, String material, String color,
      String bultosTotales, String unidadMedida
      ) async {
    ListaRegistroMaterial listaRegistroMaterial =  ListaRegistroMaterial(
        tarima: tarima,
        material: material,
        color: color,
        listConteo: listConteoTarima,
        bultos_totales: bultosTotales,
        unidad_medida: unidadMedida
    );
    registrosMateriales.add(listaRegistroMaterial);
    setState(() { });
  }

  Future<void> _getProducto() async {
    try{
      final productoProv = ProductoProvider();
      List<Producto>?  productsFetched = await productoProv.getProducto();
      if(!mounted) return;
      setState(() {
        listProducto = productsFetched;
        productoString = productsFetched
            .map((e) => e.nombre)
            .where((nombre)=> nombre.isNotEmpty)
            .toList()
            ..sort((a,b) => a.length.compareTo(b.length))
            ..remove("");
      });
    } catch (e, stackTrace) {
      debugPrint("Error en getProductos: $e\n$stackTrace");
      ConnectionExceptionHandler().handleConnectionException(context, e);
    }
  }
  
  Future<void> _getColorProducto() async {
    final colorProducto = ColorProductoProvider();
    List<ColorProducto> colorsFetched = await colorProducto.getColorProducto();
    setState(() {
      listColorProducto = colorsFetched;
      productoColorString = colorsFetched
      .map((c)=> c.nombre)
      .where((colorNombre) => colorNombre.isNotEmpty)
      .toList()
      ..sort((a,b) => a.length.compareTo(b.length))
      ..remove(" ");
    });
  }
}