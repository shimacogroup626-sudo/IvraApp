import 'package:flutter/material.dart';

import '../../../utils/color_palette.dart';

class DictaminarCalidad extends StatefulWidget {
  const DictaminarCalidad({super.key});

  @override
  State<DictaminarCalidad> createState() => _DictaminarCalidadState();
}

class _DictaminarCalidadState extends State<DictaminarCalidad> {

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
        SizedBox(height: 300, child: _tabla()),

      ],
    );
  }

Widget _tabla(){
    return Row(
      children: [
        _button(),
        _containerTable(),
      ],
    );
}

Widget _button(){
    return Container(
      margin: const EdgeInsets.only(
        left: 10,
        right: 10,
      ),
      width: size.width*.2,
      color: Colors.red,
    );
}
Widget _containerTable(){
    return Container(
      margin: const EdgeInsets.only(
        right: 10
      ),
      width: size.width*.7779,
      color: Colors.amber,
      child: Container(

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
  } ){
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
}
