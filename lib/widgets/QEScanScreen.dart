/*
@autor: Esmeralda Velazquez
@contacto: sistemas02@shimaco.com.mx
@fecha creación: 18-10-2023

 */
import 'package:flutter/material.dart';
import 'package:ivra_app/utils/color_palette.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';

class QRScanScreen extends StatefulWidget {
  String? title;
  Widget? floatingIcon;
  QRScanScreen({Key? key, this.title, this.floatingIcon
  }) : super(key:key);
  @override
  _QRScanScreenState createState() => _QRScanScreenState();
}

class _QRScanScreenState extends State<QRScanScreen> {
  GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  QRViewController? controller;
  bool popCalled = false;

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }
//Codigo de barras Code-128_ con inicial NI
  void _onQRViewCreated(QRViewController controller) {
    this.controller = controller;
    controller.scannedDataStream.listen((scanData) {

      if (!popCalled) {
        //print('Scanned QR Code: ${scanData.code}');
        String? code = scanData.code.toString();
        //print('Codigo string*****: $code');
        Navigator.pop(context, code);
        popCalled = true;
      }
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.title != null? AppBar(
        title: Text(widget.title!),
        backgroundColor: ColorPalette.primaryColor,
      ): null,
      floatingActionButton: widget.floatingIcon,
      body: QRView(
        key: qrKey,
        onQRViewCreated: _onQRViewCreated,
        overlay: QrScannerOverlayShape(
          borderColor: Colors.red,
          borderRadius: 10,
          borderLength: 30,
          borderWidth: 10,
          cutOutSize: 300,
        ),
      ),
    );
  }
}
