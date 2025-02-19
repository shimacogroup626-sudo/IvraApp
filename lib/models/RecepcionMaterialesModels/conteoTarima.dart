class ConteoTarima {
  int idConteo;
  int numTarima;
  int cantidadRollos;
  double metraje;
  String unidadMedida;

  ConteoTarima({
    required this.idConteo,
    required this.numTarima,
    required this.cantidadRollos,
    required this.metraje,
    required this.unidadMedida,
  });

  Map<String, dynamic> toMap() {
    return {
      'idConteo': idConteo,
      'numTarima':numTarima,
      'cantidadRollos':cantidadRollos,
      'metraje': metraje,
      'unidadMedida': unidadMedida,
    };
  }
}
