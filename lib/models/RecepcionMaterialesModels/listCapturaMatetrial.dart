import 'package:ivra_app/models/RecepcionMaterialesModels/conteoTarima.dart';

class ListaRegistroMaterial {
  int tarima;
  String material;
  String color;
  List<ConteoTarima> listConteo;
  String bultos_totales;
  String unidad_medida;

  ListaRegistroMaterial({
    required this.tarima,
    required this.material,
    required this.color,
    required this.listConteo,
    required this.bultos_totales,
    required this.unidad_medida
  });

  // Método para calcular la cantidad total
  double get cantidadTotal {
    double total = 0;
    for (var conteo in listConteo) {
      total += conteo.cantidadRollos * conteo.metraje;
    }
    return total;
  }

  // Método para calcular los bultos totales
  int get bultosTotales {
    int total = 0;
    for (var conteo in listConteo) {
      total += conteo.cantidadRollos;
    }
    return total;
  }


  Map<String, dynamic> toMap() {
    return {
      'tarima': tarima,
      'material':material,
      'color':color,
      'listConteo': listConteo.map((conteo) => conteo.toMap()).toList(),
      'bultos_totales': bultosTotales,
      'cantidad_total': cantidadTotal,
      'unidad_medida': unidad_medida,
    };
  }
}
