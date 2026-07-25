class Circuito {
  final String id;
  final String nombrePista;
  final String ubicacionSecreta;
  final int nivelDificultad;
  final bool operativa;
  final DateTime fechaInauguracion;

  Circuito({
    required this.id,
    required this.nombrePista,
    required this.ubicacionSecreta,
    required this.nivelDificultad,
    required this.operativa,
    required this.fechaInauguracion,
  });

  factory Circuito.fromJson(Map<String, dynamic> json) {
    return Circuito(
      id: json['id'],
      nombrePista: json['nombre_pista'] ?? 'Sin nombre',
      ubicacionSecreta: json['ubicacion_secreta'] ?? 'Desconocida',
      nivelDificultad: int.tryParse(json['nivel_dificultad'].toString()) ?? 1,
      operativa: json['operativa'] ?? false,
      fechaInauguracion: DateTime.tryParse(json['fecha_inauguracion'].toString()) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nombre_pista': nombrePista,
      'ubicacion_secreta': ubicacionSecreta,
      'nivel_dificultad': nivelDificultad,
      'operativa': operativa,
      'fecha_inauguracion': fechaInauguracion.toIso8601String(),
    };
  }
}