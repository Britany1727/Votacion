class Veedor {
  final String id;
  final String cedula;
  final String nombre;
  final String jrvId;

  Veedor({
    required this.id,
    required this.cedula,
    required this.nombre,
    required this.jrvId,
  });

  factory Veedor.fromJson(Map<String, dynamic> json) {
    return Veedor(
      id: json['\$id'] ?? json['id'] ?? '',
      cedula: json['cedula'] ?? '',
      nombre: json['nombre'] ?? '',
      jrvId: json['jrvId'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cedula': cedula,
      'nombre': nombre,
      'jrvId': jrvId,
    };
  }
}
