import 'package:ivra_app/models/RecepcionMaterialesModels/conteoIncidencias.dart';

import 'conteoTarima.dart';

class ListaIncidenciaMaterial {
  String material;
  String color;
  List<ConteoTarima> listConteo;
  List<String> listIncidencias;
  List<String> listAccionRealizar;
  String seEntregaCalidad;

  ListaIncidenciaMaterial({
    required this.material,
    required this.color,
    required this.listConteo,
    required this.listIncidencias,
    required this.listAccionRealizar,
    required this.seEntregaCalidad,
  });

  Map<String, dynamic> toMap() {
    return {
      'material':material,
      'color':color,
      'listConteo': listConteo.map((conteo) => conteo.toMap()).toList(),
      'incidencias': listIncidencias,
      'accion_realizar': listAccionRealizar,
      'se_entrega_calidad': seEntregaCalidad,
    };
  }
}
