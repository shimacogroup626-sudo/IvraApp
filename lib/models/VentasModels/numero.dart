import 'dart:convert';

List<Numero> numeroFromJson(String str) => List<Numero>.from(json.decode(str).map((x) => Numero.fromJson(x)));

String numeroToJson(List<Numero> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class Numero {
  int numero;

  Numero({
    required this.numero,
  });

  factory Numero.fromJson(Map<String, dynamic> json) => Numero(
    numero: json["numero"],
  );

  Map<String, dynamic> toJson() => {
    "numero": numero,
  };
}
