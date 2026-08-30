class ClimateVariable {
  final String key;
  final String name;
  final bool defaultEnabled;

  const ClimateVariable({
    required this.key,
    required this.name,
    this.defaultEnabled = false,
  });
}

const List<ClimateVariable> climateVariables = [
  ClimateVariable(key: 'temp_media_C', name: 'Temperatura Média', defaultEnabled: true),
  ClimateVariable(key: 'umidade_relativa_%', name: 'Umidade Relativa', defaultEnabled: true),
  ClimateVariable(key: 'precipitacao_chirps_mm', name: 'Precipitação (CHIRPS)', defaultEnabled: true),
  ClimateVariable(key: 'ndvi', name: 'Índice NDVI', defaultEnabled: true),
  ClimateVariable(key: 'radiacao_total_MJ_m2_dia', name: 'Radiação Solar', defaultEnabled: true),
  ClimateVariable(key: 'evapo_total_mm', name: 'Evapotranspiração', defaultEnabled: true),
  ClimateVariable(key: 'temp_min_C', name: 'Temperatura Mínima'),
  ClimateVariable(key: 'temp_max_C', name: 'Temperatura Máxima'),
  ClimateVariable(key: 'temp_superficie_C', name: 'Temp. da Superfície'),
  ClimateVariable(key: 'ponto_orvalho_C', name: 'Ponto de Orvalho'),
  ClimateVariable(key: 'vento_medio_ms', name: 'Velocidade do Vento'),
  ClimateVariable(key: 'vento_u_ms', name: 'Vento (Componente U)'),
  ClimateVariable(key: 'vento_v_ms', name: 'Vento (Componente V)'),
  ClimateVariable(key: 'temp_solo_0_7cm_C', name: 'Temp. do Solo (0-7cm)'),
  ClimateVariable(key: 'umidade_solo_0_7cm_m3m3', name: 'Umidade do Solo (0-7cm)'),
  ClimateVariable(key: 'umidade_solo_7_28cm_m3m3', name: 'Umidade do Solo (7-28cm)'),
  ClimateVariable(key: 'umidade_solo_28_100cm_m3m3', name: 'Umidade do Solo (28-100cm)'),
  ClimateVariable(key: 'pressao_hPa', name: 'Pressão Atmosférica'),
  ClimateVariable(key: 'precipitacao_era5_mm', name: 'Precipitação (ERA5)'),
  ClimateVariable(key: 'escoamento_superficial_mm', name: 'Escoamento Superficial'),
];
