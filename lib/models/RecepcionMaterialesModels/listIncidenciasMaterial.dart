import 'package:ivra_app/models/RecepcionMaterialesModels/conteoIncidencias.dart';

class ListaIncidenciaMaterial {
  String material;
  String color;
  List<ConteoIncidencias> listConteo;
  List<String> listIncidencias;
  List<String> listAccionRealizar;
  String se_entrega_calidad;

  ListaIncidenciaMaterial({
    required this.material,
    required this.color,
    required this.listConteo,
    required this.listIncidencias,
    required this.listAccionRealizar,
    required this.se_entrega_calidad,
  });

  Map<String, dynamic> toMap() {
    return {
      'material':material,
      'color':color,
      'listConteo': listConteo.map((conteo) => conteo.toMap()).toList(),
      'incidencias': listIncidencias,
      'accion_realizar': listAccionRealizar,
      'se_entrega_calidad': se_entrega_calidad,
    };
  }
}
