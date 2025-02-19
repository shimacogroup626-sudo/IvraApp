class ProductoEscaneado {
  String codigo;
  int cantidad;
  double longitud;
  String ubicacion;
  String estatus;
  String detalles;
  String ubicacionID;

  ProductoEscaneado({
    required this.codigo,
    required this.cantidad,
    required this.longitud,
    required this.ubicacion,
    required this.estatus,
    required this.detalles,
    required this.ubicacionID
  });

  Map<String, dynamic> toMap() {
    return {
      'codigo': codigo,
      'cantidad': cantidad,
      'longitud':longitud,
      'ubicacion':ubicacion,
      'estatus': estatus,
      'detalles': detalles,
      'ubicacionID': ubicacionID,
    };
  }
}
