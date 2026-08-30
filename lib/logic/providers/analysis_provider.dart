import 'package:flutter/material.dart';
import '../../core/api/api_client.dart';
import '../../core/constants/variables.dart';

class AnalysisProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  Map<String, dynamic>? _geojson;
  String? _csvData;
  bool _isAnalyzing = false;
  String? _error;

  List<dynamic> _savedGeometries = [];
  List<dynamic> _savedAnalyses = [];
  Map<String, dynamic>? _productivityData;
  bool _isPredicting = false;
  List<dynamic> _fireHotspots = [];

  int _timeRange = 1;
  final Map<String, bool> _selectedVariables = {
    for (var v in climateVariables) v.key: v.defaultEnabled
  };

  Map<String, dynamic>? _soilAnalysisResults;
  bool _isAnalyzingSoil = false;

  Map<String, dynamic>? get geojson => _geojson;
  String? get csvData => _csvData;
  bool get isAnalyzing => _isAnalyzing;
  String? get error => _error;
  
  List<dynamic> get savedGeometries => _savedGeometries;
  List<dynamic> get savedAnalyses => _savedAnalyses;
  Map<String, dynamic>? get productivityData => _productivityData;
  bool get isPredicting => _isPredicting;
  List<dynamic> get fireHotspots => _fireHotspots;
  int get timeRange => _timeRange;
  Map<String, bool> get selectedVariables => _selectedVariables;
  Map<String, dynamic>? get soilAnalysisResults => _soilAnalysisResults;
  bool get isAnalyzingSoil => _isAnalyzingSoil;

  void setTimeRange(int range) {
    _timeRange = range;
    notifyListeners();
  }

  void toggleVariable(String key) {
    _selectedVariables[key] = !(_selectedVariables[key] ?? false);
    notifyListeners();
  }

  // --- Computed Intelligence ---

  Map<String, dynamic>? get latestData => parsedCsvData.isNotEmpty ? parsedCsvData.last : null;

  double get currentNdvi => double.tryParse(latestData?['ndvi']?.toString() ?? '0.0') ?? 0.0;
  double get currentRain => double.tryParse(latestData?['precipitacao_era5_mm']?.toString() ?? '0.0') ?? 0.0;
  double get currentSoilTemp => double.tryParse(latestData?['temp_solo_0_7cm_C']?.toString() ?? '0.0') ?? 0.0;
  double get currentSoilMoist => (double.tryParse(latestData?['umidade_solo_7_28cm_m3m3']?.toString() ?? '0.0') ?? 0.0) * 100;

  // Simple Pest Risk Algorithm
  double get pestRisk {
    if (!parsedCsvData.isNotEmpty) return 0.0;
    final temp = double.tryParse(latestData?['temp_media_C']?.toString() ?? '25') ?? 25.0;
    final rh = double.tryParse(latestData?['umidade_relativa_%']?.toString() ?? '60') ?? 60.0;

    double risk = 0.3; // Base risk
    if (rh > 75) risk += 0.4;
    if (temp > 22 && temp < 28) risk += 0.2;
    return (risk * 100).clamp(0, 100);
  }

  // Hotspots are now fetched from API via fetchFireHotspots()

  List<Map<String, dynamic>> get parsedCsvData {
    if (_csvData == null) return [];
    final lines = _csvData!.split('\n');
    if (lines.isEmpty) return [];
    final headers = lines[0].split(',');
    return lines.skip(1).where((l) => l.isNotEmpty).map((line) {
      final values = line.split(',');
      final map = <String, dynamic>{};
      for (var i = 0; i < headers.length; i++) {
        if (i < values.length) {
          map[headers[i].trim()] = double.tryParse(values[i]) ?? values[i].trim();
        }
      }
      return map;
    }).toList();
  }

  void setGeojson(Map<String, dynamic> geojson) {
    _geojson = geojson;
    notifyListeners();
    performGeeAnalysis();
    fetchSoilAnalysis(); // Fetch soil analysis when geojson is set
  }

  // --- CLOUD FETCHING ---

  Future<void> fetchSavedGeometries(String userId) async {
    try {
      final response = await _apiClient.get('/geometry/farm/$userId');
      if (response.data['success'] == true) {
        _savedGeometries = response.data['data'] ?? [];
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> fetchSavedAnalyses(String userId) async {
    try {
      final response = await _apiClient.get('/api/analysis/$userId');
      if (response.data is Map && response.data['success'] == true) {
        _savedAnalyses = response.data['data'] ?? [];
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  void loadSavedAnalysis(String csvContent, Map<String, dynamic>? geometry) {
    _csvData = csvContent;
    if (geometry != null) {
      _geojson = geometry;
    }
    notifyListeners();
  }

  Future<void> fetchProductivityPrediction(String cropType) async {
    if (_geojson == null) return;
    _isPredicting = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiClient.post('/api/productivity/predictions', data: {
        'geometry': _geojson,
        'cropType': cropType,
      });

      if (response.data is Map && response.data['success'] == true) {
        _productivityData = response.data['data'];
      } else {
        if (response.data is Map) {
          _error = response.data['message'] ?? 'Erro ao prever safra';
        } else {
          _error = 'Erro no servidor: Resposta inválida';
        }
      }
    } catch (e) {
      _error = 'Erro de rede: $e';
    }
    
    _isPredicting = false;
    notifyListeners();
  }

  Future<void> fetchFireHotspots() async {
    if (_geojson == null) return;
    try {
      final response = await _apiClient.post('/api/detect-fire', data: {
        'geometry': _geojson,
      });
      if (response.data['success'] == true) {
        _fireHotspots = response.data['data']['hotspots'] ?? [];
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error fetching hotspots: $e');
    }
  }

  Future<void> fetchSoilAnalysis() async {
    if (_geojson == null) return;
    _isAnalyzingSoil = true;
    _error = null;
    notifyListeners();
    try {
      final response = await _apiClient.post('/api/analise-solo', data: {
        'geojson': _geojson,
      });
      if (response.data is Map && response.data['success'] == true) {
        _soilAnalysisResults = response.data['data'];
      } else {
        _error = "Erro na resposta da análise de solo. O servidor pode estar indisponível.";
        if (response.data is Map) {
            _error = response.data['error'] ?? _error;
        }
        debugPrint(_error);
      }
    } catch (e) {
      _error = 'Error fetching soil analysis: $e';
      debugPrint(_error!);
    }
    _isAnalyzingSoil = false;
    notifyListeners();
  }

  Future<void> performGeeAnalysis() async {
    if (_geojson == null) return;

    _isAnalyzing = true;
    _error = null;
    notifyListeners();

    try {
      final activeVars = _selectedVariables.entries
          .where((e) => e.value)
          .map((e) => e.key)
          .toList();

      final response = await _apiClient.post('/api/analise-gee', data: {
        'geojson': _geojson,
        'dataTypes': activeVars.isNotEmpty ? activeVars : ['temp_media_C'],
        'timeRange': _timeRange,
      });

      if (response.data['csv_data'] != null) {
        _csvData = response.data['csv_data'];
      }
    } catch (e) {
      _error = e.toString();
    }

    _isAnalyzing = false;
    notifyListeners();
  }

  void clearAnalysis() {
    _geojson = null;
    _csvData = null;
    _error = null;
    _soilAnalysisResults = null;
    notifyListeners();
  }
}
