import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_signaturepad/signaturepad.dart';
import 'dart:ui' as ui;
import '../../../utils/color_palette.dart';

class ConsultaHPage extends StatefulWidget {
  const ConsultaHPage({super.key});

  @override
  State<ConsultaHPage> createState() => _ConsultaHPageState();
}
class _ConsultaHPageState extends State<ConsultaHPage> {
  late Size size;

  bool yesCheck = false;
  bool noCheck = false;


  @override
  Widget build(BuildContext context) {
    size = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: true,
        backgroundColor: ColorPalette.primaryColor,centerTitle: true,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(10))
        ),
        title: const Text('Incidencias de contenedor', style: TextStyle( ),),
      ),
      body: SingleChildScrollView(
          child: _body()
      ),
    );
  }

  
  Widget _body(){
    return Column(
      children: [
        _headerText( title:'Contenedor' ),
        _header(),
        _contenedorConteo(),
        _headerText( title:'Evidencias Fotograficas' ),
        _evidenciaContainer(),
        _headerText( title:'Firma de Verificación' ),
        _singsVerification(),
      ],
    );
  }
  Widget _header(){
    return Container(
      margin: const EdgeInsets.only(
          left: 10,
          right: 10,
          bottom: 5
      ),
      width:  double.infinity,
      height: size.height*.1,
      decoration: const BoxDecoration(
        color: ColorPalette.secondaryColor,
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _headText('Material', widthContainer: 0.1, borderBR: 4, borderTR: 4),
          _headText('Color', widthContainer: 0.1,borderTR: 4, borderTL: 4, borderBR: 4, borderBL: 4 ),
          _headText('Conteo', widthContainer: 0.2,borderTR: 4, borderTL: 4, borderBR: 4, borderBL: 4),
          _headText('Incidencia', widthContainer: .1,borderTR: 4, borderTL: 4, borderBR: 4, borderBL: 4),
          _headText('Acción', widthContainer: 0.12,borderTR: 4, borderTL: 4, borderBR: 4, borderBL: 4),
          _headText('Analisis de Calidad', widthContainer: 0.12,borderTR: 4, borderTL: 4, borderBR: 4, borderBL: 4),
          _headText('Comentarios', widthContainer: 0.14, borderTL: 4, borderBL: 4),
        ],
      ),
    );
  }

  Widget _headerText({String title = '...'}){
    return Container(
      margin: const EdgeInsets.all(10),
      width: double.infinity,
      height: 35,
      decoration: BoxDecoration(
        color: ColorPalette.primaryColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(child: Text(
        title,
        style: const TextStyle(
            color: ColorPalette.backgroundColor,
            fontWeight: FontWeight.normal,
            fontSize: 18
        ),
      )
      ),
    );
  }

  Widget _rowText(String text,{
    double widthContainer = 0.1,
    double heightContainer = .15,
    double borderTL = 10,
    double borderTR = 10,
    double borderBL = 10,
    double borderBR = 10,
  }){
    return Container(
        width: size.width*widthContainer,
        height: size.width*heightContainer,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(borderTL),
            topRight: Radius.circular(borderTR),
            bottomLeft: Radius.circular(borderBL),
            bottomRight: Radius.circular(borderBR),
          ),
          color: Colors.blue,
        ),
        child: Center(
          child: Text( text,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 16),),
        ));
  }
  Widget _headText(String text,{
    double widthContainer = 0.1,
    double borderTL = 10,
    double borderTR = 10,
    double borderBL = 10,
    double borderBR = 10,
  }){
    return Container(
      //margin: const EdgeInsets.only(left: 10,  right: 10),
        width: size.width*widthContainer,
        height: 40,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(borderTL),
            topRight: Radius.circular(borderTR),
            bottomLeft: Radius.circular(borderBL),
            bottomRight: Radius.circular(borderBR),
          ),
          color: Colors.blue,
        ),
        child: Center(
          child: Text( text,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 16),),
        ));
  }

  Widget _contenedorConteo(){
    return Container(
      margin: const EdgeInsets.only(
          left: 10,
          right: 10,
          bottom: 5
      ),
      width: double.infinity,
      height: size.height*.25,
      decoration: const BoxDecoration(
        color: ColorPalette.secondaryColor,
        borderRadius: BorderRadius.all(Radius.circular(10)
        ),
      ),
      child: ListView(
        children: [
          _cardConteo(   ),
        ],
      ),
    );
  }

  Widget _cardConteo(  ){
    return Container(
      margin: const EdgeInsets.all(5),
      width: double.infinity,
      height: size.height*.13,
      decoration: const BoxDecoration(
        color: Color(0xc5ffffff),
        borderRadius: BorderRadius.all(Radius.circular(10)
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Container(
            margin: const EdgeInsets.only(right: 5),
            width: size.width*.1,

            child: const Center(child:  Text('Material')),
          ),
          Container(
            margin: const EdgeInsets.only(right: 6),
            width: size.width*.1,

            child: const Center(child:  Text('Color')),
          ),
          Container(
            margin: const EdgeInsets.only(right: 6),
            width: size.width*.2,
            child: Column(
              children: [
                _conteoRow( size1: '59', size2: '59'),
                _conteoRow( size1: '59', size2: '59'),
                _conteoRow( size1: '59', size2: '59'),
              ],
            ),
          ),
          Container(
            width: size.width*.1,
            margin: const EdgeInsets.only(right: 5),
            child: const Center(child:  Text('Incidencia')),
          ),
          Container(
            width: size.width*.12,
            margin: const EdgeInsets.only(right: 5),

            child: const Center(child:  Text('Acción')),
          ),
          Container(
            margin: const EdgeInsets.only(right: 5),
            width: size.width*.12,
            child: checkWidget(),
          ),
          Container(
            padding: const EdgeInsets.all(5),
            width: size.width*.14,
            child: const Center(child:  Text('Comentarios')),
          )

        ],
      ),
    );
  }

  Widget _conteoRow({String size1 = '...', String size2 = '...'}){
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Container(
          padding: const EdgeInsets.all(5),
          width: size.width*.05,
          child:  Text(size1),
        ),
        SizedBox( width: size.width*.03,  child: const Text('X')),
        Container(
          padding: const EdgeInsets.all(5),
          width: size.width*.05,
          child:  Text(size2),
        ),

        const Text('M'),


      ],
    );
  }

  Widget checkWidget(){
    return Container(
      padding: const EdgeInsets.all(5),
      width: double.infinity,
      height: double.infinity,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Si'),
              Checkbox(value: yesCheck, onChanged: (value){
                setState(() {
                  if( noCheck){
                    noCheck = false;
                yesCheck = value!;
                  } else {
                yesCheck = value!;
                  }
                });
              }),
            ],
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('No'),
              Checkbox(value: noCheck, onChanged: (value){
                setState(() {
                  if( yesCheck){
                    yesCheck = false;
                noCheck = value!;
                  } else {
                noCheck = value!;
                  }
                });
              }),
            ],
          )

        ],
      ) ,
    );
  }
  Widget _evidenciaContainer(){
    return Container(
      margin: const EdgeInsets.only(
        left: 10, right: 10, bottom: 5
      ),
      height: size.height*.2,
      width: double.infinity,
      decoration:const BoxDecoration(
        color: ColorPalette.secondaryColor,
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      child: GridView.builder(
        itemCount: 7,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 10),
          itemBuilder: (context, index){
            return Container(
              margin: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(child: Text('Imagen')),
            );
          }
      )
    );
  }

  Widget _singsVerification({ String title = 'Titulo de cuadro'}){
    return Container(
      margin: const EdgeInsets.only(
          bottom: 5
      ),
      width: size.width*.5,
      height: size.height*.3,
      decoration: BoxDecoration(
        color: ColorPalette.secondaryColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
               Text(title,style:  const TextStyle(color: Colors.white,fontWeight: FontWeight.w100
              ),),
              Container(
                padding: const EdgeInsets.all(5),
                width: size.width*.2,
                height: size.height*.22,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.all(Radius.circular(5)),
                ),
                child: SfSignaturePad(
                  key: _signaturePadKey2,
                  backgroundColor: Colors.white,
                  strokeColor: Colors.black,
                  minimumStrokeWidth: 1.0,
                  maximumStrokeWidth: 4.0,
                ),
              ),
              Expanded(
                child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      ElevatedButton(
                        onPressed: _handleSaveButtonPressed2,
                        child: const Text('Revisar Firma'),
                      ),
                      ElevatedButton(
                        onPressed: _handleClearButtonPressed2,
                        child: const Text('Limpiar Firma'),
                      )
                    ]
                ),
              ),
            ],
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              const Text("Quien verifica: Lider Calidad.", style:TextStyle(color: Colors.white, fontWeight: FontWeight.w100),),
              Container(
                padding: const EdgeInsets.all(5),
                width: size.width*.2,
                height: size.height*.22,
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(5)),
                  color: Colors.white
                ),
                child: SfSignaturePad(
                  key: _signaturePadKey,
                  backgroundColor: Colors.white,
                  strokeColor: Colors.black,
                  minimumStrokeWidth: 1.0,
                  maximumStrokeWidth: 4.0,
                ),
              ),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                  ElevatedButton(
                     onPressed: _handleSaveButtonPressed,
                     child: const Text('Revisar Firma'),
                  ),
                  ElevatedButton(
                    onPressed: _handleClearButtonPressed,
                    child: const Text('Limpiar Firma'),
                  )
                ]
                ),
              ),
            ],),
        ],
      ),
    );
  }

  final GlobalKey<SfSignaturePadState> _signaturePadKey = GlobalKey<SfSignaturePadState>();
  final GlobalKey<SfSignaturePadState> _signaturePadKey2 = GlobalKey<SfSignaturePadState>();

  void _handleSaveButtonPressed() async {
    final data = await _signaturePadKey.currentState!.toImage(pixelRatio: 3.0);
    final bytes = await data.toByteData(format: ui.ImageByteFormat.png);
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (context) => Scaffold(
        appBar: AppBar(
          backgroundColor: ColorPalette.primaryColor,
          title: const Text('Verificar firma'),
        ),
        body: Center(
          child: Container(
            padding: const EdgeInsets.all(3),
            color: Colors.grey,
            child: Image.memory(bytes!.buffer.asUint8List()),
          ),
        ),
      ),
    ));
  }
  void _handleSaveButtonPressed2() async {
    final data = await _signaturePadKey2.currentState!.toImage(pixelRatio: 3.0);
    final bytes = await data.toByteData(format: ui.ImageByteFormat.png);
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (context) => Scaffold(
        appBar: AppBar(
          backgroundColor: ColorPalette.primaryColor,
          title: const Text('Verificar firma'),
        ),
        body: Center(
          child: Container(
            padding: const EdgeInsets.all(3),
            color: Colors.grey,
            child: Image.memory(bytes!.buffer.asUint8List()),
          ),
        ),
      ),
    ));
  }


  void _handleClearButtonPressed(){
    _signaturePadKey.currentState!.clear();
  }
  void _handleClearButtonPressed2(){
    _signaturePadKey2.currentState!.clear();
  }
}
