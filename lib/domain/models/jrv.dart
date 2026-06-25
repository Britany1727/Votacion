class JRV {
  final String id;
  final String codigo;
  final double latitud;
  final double longitud;
  final double radioMetros;

  JRV({
    required this.id,
    required this.codigo,
    required this.latitud,
    required this.longitud,
    this.radioMetros = 50,
  });

  factory JRV.fromJson(Map<String, dynamic> json) {
    return JRV(
      id: json['\$id'] ?? json['id'] ?? '',
      codigo: json['codigo'] ?? '',
      latitud: (json['latitud'] as num).toDouble(),
      longitud: (json['longitud'] as num).toDouble(),
      radioMetros: (json['radioMetros'] as num?)?.toDouble() ?? 50,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'codigo': codigo,
      'latitud': latitud,
      'longitud': longitud,
      'radioMetros': radioMetros,
    };
  }
}
