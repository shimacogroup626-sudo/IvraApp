class ConteoIncidencias {
  int cantidadRollos;
  int metraje;
  String unidadMedida;

  ConteoIncidencias({
    required this.cantidadRollos,
    required this.metraje,
    required this.unidadMedida,
  });

  Map<String, dynamic> toMap() {
    return {
      'cantidadRollos':cantidadRollos,
      'metraje': metraje,
      'unidadMedida': unidadMedida,
    };
  }
}
