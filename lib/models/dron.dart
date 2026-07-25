class Dron {
  final String id;
  final String aliasPiloto;
  final double velocidadMaxKm;
  final double frecuenciaRadioGhz;
  final String tipoChasis;

  Dron({
    required this.id,
    required this.aliasPiloto,
    required this.velocidadMaxKm,
    required this.frecuenciaRadioGhz,
    required this.tipoChasis,
  });

  factory Dron.fromJson(Map<String, dynamic> json) {
    return Dron(
      id: json['id'],
      aliasPiloto: json['alias_piloto'] ?? 'Anónimo',
      velocidadMaxKm: double.tryParse(json['namevelocidad_max_km'].toString()) ?? 0.0,
      frecuenciaRadioGhz: double.tryParse(json['frecuencia_radio_ghz'].toString()) ?? 0.0,
      tipoChasis: json['tipo_chasis'] ?? 'Estándar',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'alias_piloto': aliasPiloto,
      'namevelocidad_max_km': velocidadMaxKm,
      'frecuencia_radio_ghz': frecuenciaRadioGhz,
      'tipo_chasis': tipoChasis,
    };
  }
}