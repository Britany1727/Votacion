enum ActaStatus { borrador, firmada, sincronizada }

class Acta {
  final String? id;
  final String jrvId;
  final String veedorId;
  final Map<String, int> votos;
  final int nulos;
  final int blanco;
  final String? fotoPath;
  final String? firmaHash;
  final String? deviceHash;
  final ActaStatus status;
  final DateTime createdAt;
  final DateTime? syncedAt;

  Acta({
    this.id,
    required this.jrvId,
    required this.veedorId,
    required this.votos,
    required this.nulos,
    required this.blanco,
    this.fotoPath,
    this.firmaHash,
    this.deviceHash,
    this.status = ActaStatus.borrador,
    DateTime? createdAt,
    this.syncedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory Acta.fromJson(Map<String, dynamic> json) {
    return Acta(
      id: json['\$id'] ?? json['id'],
      jrvId: json['jrvId'] ?? '',
      veedorId: json['veedorId'] ?? '',
      votos: (json['votos'] as Map<String, dynamic>?)
              ?.map((k, v) => MapEntry(k, (v as num).toInt())) ??
          {},
      nulos: (json['nulos'] as num?)?.toInt() ?? 0,
      blanco: (json['blanco'] as num?)?.toInt() ?? 0,
      fotoPath: json['fotoPath'],
      firmaHash: json['firmaHash'],
      deviceHash: json['deviceHash'],
      status: ActaStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => ActaStatus.borrador,
      ),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      syncedAt: json['syncedAt'] != null
          ? DateTime.parse(json['syncedAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) '\$id': id,
      'jrvId': jrvId,
      'veedorId': veedorId,
      'votos': votos,
      'nulos': nulos,
      'blanco': blanco,
      'fotoPath': fotoPath,
      'firmaHash': firmaHash,
      'deviceHash': deviceHash,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'syncedAt': syncedAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toLocalMap() {
    return {
      'id': id,
      'jrvId': jrvId,
      'veedorId': veedorId,
      'votosJson': _votosToJson(votos),
      'nulos': nulos,
      'blanco': blanco,
      'fotoPath': fotoPath,
      'firmaHash': firmaHash,
      'deviceHash': deviceHash,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'syncedAt': syncedAt?.toIso8601String(),
    };
  }

  factory Acta.fromLocalMap(Map<String, dynamic> map) {
    return Acta(
      id: map['id'] as String?,
      jrvId: map['jrvId'] as String,
      veedorId: map['veedorId'] as String,
      votos: _votosFromJson(map['votosJson'] as String?),
      nulos: map['nulos'] as int,
      blanco: map['blanco'] as int,
      fotoPath: map['fotoPath'] as String?,
      firmaHash: map['firmaHash'] as String?,
      deviceHash: map['deviceHash'] as String?,
      status: ActaStatus.values.firstWhere(
        (s) => s.name == map['status'],
        orElse: () => ActaStatus.borrador,
      ),
      createdAt: DateTime.parse(map['createdAt'] as String),
      syncedAt: map['syncedAt'] != null
          ? DateTime.parse(map['syncedAt'] as String)
          : null,
    );
  }

  Acta copyWith({
    String? id,
    String? jrvId,
    String? veedorId,
    Map<String, int>? votos,
    int? nulos,
    int? blanco,
    String? fotoPath,
    String? firmaHash,
    String? deviceHash,
    ActaStatus? status,
    DateTime? createdAt,
    DateTime? syncedAt,
  }) {
    return Acta(
      id: id ?? this.id,
      jrvId: jrvId ?? this.jrvId,
      veedorId: veedorId ?? this.veedorId,
      votos: votos ?? this.votos,
      nulos: nulos ?? this.nulos,
      blanco: blanco ?? this.blanco,
      fotoPath: fotoPath ?? this.fotoPath,
      firmaHash: firmaHash ?? this.firmaHash,
      deviceHash: deviceHash ?? this.deviceHash,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      syncedAt: syncedAt ?? this.syncedAt,
    );
  }

  static String _votosToJson(Map<String, int> votos) {
    return votos.entries.map((e) => '${e.key}:${e.value}').join(',');
  }

  static Map<String, int> _votosFromJson(String? json) {
    if (json == null || json.isEmpty) return {};
    final map = <String, int>{};
    for (final entry in json.split(',')) {
      final parts = entry.split(':');
      if (parts.length == 2) {
        map[parts[0]] = int.tryParse(parts[1]) ?? 0;
      }
    }
    return map;
  }
}
