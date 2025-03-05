import 'package:fading_edge_scrollview/fading_edge_scrollview.dart';
import 'package:flutter/material.dart';
import 'package:ivra_app/views/RecepcionMateriales/calidad_screen/table_page.dart';

import '../../../utils/color_palette.dart';
import '../history_screen/consular_h.dart';

class ProcesoCalidad extends StatefulWidget {
  const ProcesoCalidad({super.key});

  @override
  State<ProcesoCalidad> createState() => _ProcesoCalidadState();
}

class _ProcesoCalidadState extends State<ProcesoCalidad> {
  late Size size;
  @override
  Widget build(BuildContext context) {
    size = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: true,
        backgroundColor: ColorPalette.primaryColor,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(10))
        ),
        title: const Text('Recepción y registro de mercancia por contenedor'),
      ),
      body: _body(),
    );
  }

  Widget _body(){
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all( 10),
          decoration: BoxDecoration(
            color: const Color(0x343d3434),
            border: Border.all(color: Colors.white),
            borderRadius: const BorderRadius.horizontal(right: Radius.circular(20)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _headTable(),
              _table(),

            ],),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.max,
            children: [
              SizedBox(
                height: size.height * 0.09,
                width: size.width * 0.19,
                child: ElevatedButton(
                  style: ButtonStyle(
                    elevation: MaterialStateProperty.all<double>(10.0),
                    backgroundColor: MaterialStateProperty.all<Color>(ColorPalette.primaryColor),
                    shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                        RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20.0),
                            side: const BorderSide(color: ColorPalette.primaryColor)
                        )
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(context,MaterialPageRoute(builder: (context)=> const DictaminarCalidad()));
                  },
                  child:   const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.settings_ethernet),
                      SizedBox(width: 30,),
                      Text('Consultar', style: TextStyle(fontSize: 18),),
                    ],
                  ),),

              ),
              SizedBox(height: 10,),
              SizedBox(
                height: size.height * 0.09,
                width: size.width * 0.19,
                child: ElevatedButton(
                  style: ButtonStyle(
                    elevation: MaterialStateProperty.all<double>(10.0),
                    backgroundColor: MaterialStateProperty.all<Color>(ColorPalette.primaryColor),
                    shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                        RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20.0),
                            side: const BorderSide(color: ColorPalette.primaryColor)
                        )
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(context,MaterialPageRoute(builder: (context)=> const DictaminarCalidad()));
                  },
                  child:   const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.settings_ethernet),
                      SizedBox(width: 30,),
                      Text('Dictaminar', style: TextStyle(fontSize: 18),),
                    ],
                  ),),

              ),
            ],
          ),
        ),
      ],);
  }
  Widget _headTable(){
    return Container(
      margin: const EdgeInsets.only(left: 20,top: 20),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(15)),
        color: ColorPalette.primaryColor,
      ),
      width: size.width*0.70,
      height: size.height * 0.1,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _headText('ID', widthContainer: 0.09, borderBR: 4, borderTR: 4),
          _headText('Nombre', widthContainer: 0.35,borderTR: 4, borderTL: 4, borderBR: 4, borderBL: 4),
          _headText('Fecha',borderTR: 4, borderTL: 4, borderBR: 4, borderBL: 4),
          _headText('Estatus', borderBL: 4, borderTL: 4),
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
    return Container(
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

  Widget _table(){
    return Container(
      margin: const EdgeInsets.only(left: 20,top: 15),
      decoration: const BoxDecoration(
        border: Border.fromBorderSide(BorderSide(color: Colors.blueGrey)),
        borderRadius: BorderRadius.all(Radius.circular(15)),
        color: ColorPalette.primaryColor,
      ),
      width: size.width*0.7,
      height: size.height * 0.7,
      child: FadingEdgeScrollView.fromScrollView(
        gradientFractionOnStart: 0.3,
        gradientFractionOnEnd: 0.13,
        child: ListView.builder(
          controller: ScrollController(),
          itemCount: 10,
          itemBuilder: (context, index){
            return _rowTable();
          },
        ),
      ),
    );
  }

  Widget _rowTable(){
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration:  const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(15)),
        color: ColorPalette.primaryColor,
      ),
      width: size.width*0.65,
      height: size.height * 0.1,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _rowText('23423', widthContainer: 0.09,borderBR: 4, borderTR: 4 ),
          _rowText('PLE891 ', widthContainer: 0.35,borderTR: 4, borderTL: 4, borderBR: 4, borderBL: 4),
          _rowText('07/10/2025',borderTR: 4, borderTL: 4, borderBR: 4, borderBL: 4),
          _rowText('En Captiura/Proceso', borderBL: 4, borderTL: 4),
        ],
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
