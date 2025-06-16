import 'package:fading_edge_scrollview/fading_edge_scrollview.dart';
import 'package:flutter/material.dart';

import '../../../utils/color_palette.dart';

class DictaminarCalidad extends StatefulWidget {
  const DictaminarCalidad({super.key});

  @override
  State<DictaminarCalidad> createState() => _DictaminarCalidadState();
}

class _DictaminarCalidadState extends State<DictaminarCalidad> {

  bool yesCheck = false;
  bool noCheck = false;
  late Size size;

  @override
  Widget build(BuildContext context) {
    size = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: true,
        backgroundColor: ColorPalette.primaryColor,
        title: Text('Recepción y registro de mercancia por contenedor'),
        centerTitle: true,
      ),
      body: _body(),
    );
  }

  Widget _body(){
    return Column(
      children: [
        SizedBox( height: 10, ),
        SizedBox(height: 400,
            child: _tabla()
        ),

      ],
    );
  }

Widget _tabla(){
    return Row(
      children: [
        _button(),
        Flexible(
            child:
            _containerTable()),
      ],
    );
}

Widget _button(){
    return Container(
      margin: const EdgeInsets.only(
        left: 10,
        right: 10,
      ),
      width: size.width*.1,
      color: Colors.red,
    );
}
Widget _containerTable(){
    return Container(
      margin: const EdgeInsets.only(
        right: 10
      ),
      width: size.width*.9,
      color: Colors.amber,
      child: Column(
        children: [
          Flexible(child: _header()),
          _contenedorConteo(),
        ],
      ),
    );
}
Widget _headTable(){
    return Container(
      margin: const EdgeInsets.only( bottom: 10),
      height: size.height*.09,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: ColorPalette.primaryColor,

      ),
    );
}
Widget _table(){
    return Flexible(
      child: Container(
        margin: const EdgeInsets.only( bottom: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: ColorPalette.primaryColor,

        ),
      ),
    );
}
  Widget _rowText(String text, {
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

  Widget _headText(String text,{
    double widthContainer = 0.1,
    double borderTL = 10,
    double borderTR = 10,
    double borderBL = 10,
    double borderBR = 10,
  }){
    return Flexible(
      child: Container(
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
          )),
    );
  }
  Widget _contenedorConteo(){
    return Container(
      margin: const EdgeInsets.only(
          left: 10,
          right: 10,
          bottom: 5
      ),
      width: double.infinity,
      height: size.height*.38,
      decoration: const BoxDecoration(
        color: ColorPalette.secondaryColor,
        borderRadius: BorderRadius.all(Radius.circular(10)
        ),
      ),
      child: ListView(
        children: [
          Flexible(child: _cardConteo(   )),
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
            width: size.width*.08,

            child: const Center(child:  Text('Material')),
          ),
          Container(
            margin: const EdgeInsets.only(right: 6),
            width: size.width*.08,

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
}
