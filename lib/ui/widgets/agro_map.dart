import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../logic/providers/analysis_provider.dart';
import '../../logic/providers/auth_provider.dart';

class AgroMap extends StatefulWidget {
  final LatLng? initialCenter;
  final double initialZoom;

  const AgroMap({
    super.key,
    this.initialCenter,
    this.initialZoom = 13.0,
  });

  @override
  State<AgroMap> createState() => _AgroMapState();
}

class _AgroMapState extends State<AgroMap> {
  final MapController _mapController = MapController();
  bool _isSatellite = true;

  final List<LatLng> _points = [];
  bool _isDrawing = false;

  void _showSavedAreas(BuildContext context) {
    final analysisProvider = context.read<AnalysisProvider>();
    final authProvider = context.read<AuthProvider>();
    if (authProvider.user?.id == null) return;
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        return FutureBuilder(
          future: analysisProvider.fetchSavedGeometries(authProvider.user!.id!.toString()),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()));
            }
            if (analysisProvider.savedGeometries.isEmpty) {
              return const SizedBox(
                height: 200,
                child: Center(child: Text('Nenhuma área salva na nuvem.')),
              );
            }
            return Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text('MEUS TALHÕES', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: analysisProvider.savedGeometries.length,
                    itemBuilder: (context, index) {
                      final geom = analysisProvider.savedGeometries[index];
                      return Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: ListTile(
                          leading: Icon(LucideIcons.map, color: Theme.of(context).primaryColor),
                          title: Text(geom['name'] ?? 'Área ${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          subtitle: Text('Área: ${(geom['area_ha'] ?? 0).toStringAsFixed(1)} ha', style: const TextStyle(fontSize: 12)),
                          onTap: () {
                            if (geom['geometry'] != null) {
                              var geometryData = geom['geometry'];
                              Map<String, dynamic> featureCollection;
                              
                              if (geometryData['type'] == 'FeatureCollection') {
                                featureCollection = geometryData;
                              } else if (geometryData['type'] == 'Feature') {
                                featureCollection = {
                                  "type": "FeatureCollection",
                                  "features": [geometryData]
                                };
                              } else {
                                featureCollection = {
                                  "type": "FeatureCollection",
                                  "features": [
                                    {
                                      "type": "Feature",
                                      "properties": {},
                                      "geometry": geometryData
                                    }
                                  ]
                                };
                              }

                              analysisProvider.setGeojson(featureCollection);
                              try {
                                final points = featureCollection['features'][0]['geometry']['coordinates'][0];
                                _mapController.move(LatLng(points[0][1], points[0][0]), 14.0);
                              } catch (e) {
                                debugPrint("Erro ao mover mapa: $e");
                              }
                            }
                            Navigator.pop(ctx);
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          }
        );
      },
    );
  }

  void _toggleDrawing() {
    setState(() {
      _isDrawing = !_isDrawing;
      if (!_isDrawing && _points.length >= 3) {
        _finishDrawing();
      } else if (_isDrawing) {
        _points.clear();
      }
    });
  }

  void _finishDrawing() {
    if (_points.isEmpty) return;

    // Ensure polygon is closed for GeoJSON
    final List<LatLng> closedPoints = List.from(_points);
    if (closedPoints.first != closedPoints.last) {
      closedPoints.add(closedPoints.first);
    }

    final geojson = {
      "type": "FeatureCollection",
      "features": [
        {
          "type": "Feature",
          "properties": {},
          "geometry": {
            "type": "Polygon",
            "coordinates": [
              closedPoints.map((p) => [p.longitude, p.latitude]).toList()
            ]
          }
        }
      ]
    };
    context.read<AnalysisProvider>().setGeojson(geojson);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Área demarcada! Iniciando análise GEE...')),
    );
    setState(() {
      _isDrawing = false;
      _points.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final analysisProvider = context.watch<AnalysisProvider>();
    final center = widget.initialCenter ?? const LatLng(-23.5505, -46.6333);

    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: center,
              initialZoom: widget.initialZoom,
              onTap: (tapPosition, point) {
                if (_isDrawing) {
                  setState(() => _points.add(point));
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate: _isSatellite
                    ? 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}'
                    : 'https://{s}.tile.openstreetmap.org/{z}/{y}/{x}.png',
                subdomains: const ['a', 'b', 'c'],
                userAgentPackageName: 'com.centralagro.mobile',
              ),
              if (_isSatellite)
                Opacity(
                  opacity: 0.8,
                  child: TileLayer(
                    urlTemplate: 'https://services.arcgisonline.com/ArcGIS/rest/services/Reference/World_Boundaries_and_Places/MapServer/tile/{z}/{y}/{x}',
                  ),
                ),

              // Active Analysis Polygon
              if (analysisProvider.geojson != null)
                PolygonLayer(
                  polygons: [
                    Polygon(
                      points: (analysisProvider.geojson!['features'][0]['geometry']['coordinates'][0] as List)
                          .map((coord) => LatLng(coord[1], coord[0]))
                          .toList(),
                      color: theme.primaryColor.withOpacity(0.2),
                      borderColor: theme.primaryColor,
                      borderStrokeWidth: 3,
                      isFilled: true,
                    ),
                  ],
                ),

              // Currently Drawing Visuals
              if (_isDrawing && _points.isNotEmpty) ...[
                 PolylineLayer(
                  polylines: [
                    Polyline(
                      points: _points,
                      color: Colors.white,
                      strokeWidth: 4,
                    ),
                    Polyline(
                      points: _points,
                      color: theme.primaryColor,
                      strokeWidth: 2,
                    ),
                  ],
                ),
                MarkerLayer(
                  markers: _points.map((p) => Marker(
                    point: p,
                    width: 12,
                    height: 12,
                    child: Container(
                      decoration: BoxDecoration(
                        color: theme.primaryColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4)],
                      ),
                    ),
                  )).toList(),
                ),
              ]
            ],
          ),
        ),

        if (analysisProvider.isAnalyzing)
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.3),
              child: const Center(child: CircularProgressIndicator()),
            ),
          ),

        if (_isDrawing)
          Positioned(
            top: 16,
            right: 16,
            child: GestureDetector(
              onTap: _finishDrawing,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: theme.primaryColor,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [BoxShadow(color: theme.primaryColor.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: const Row(
                  children: [
                    Icon(LucideIcons.check, color: Colors.white, size: 16),
                    SizedBox(width: 8),
                    Text('CONCLUIR', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
                  ],
                ),
              ),
            ),
          ),

        // Toolbar
        Positioned(
          top: 16,
          left: 16,
          child: Column(
            children: [
              _MapToolButton(
                icon: _isSatellite ? LucideIcons.map : LucideIcons.layers,
                onPressed: () => setState(() => _isSatellite = !_isSatellite),
                isActive: true,
              ),
              const SizedBox(height: 8),
              _MapToolButton(
                icon: LucideIcons.pencil,
                onPressed: _toggleDrawing,
                isActive: _isDrawing,
              ),
              const SizedBox(height: 8),
              _MapToolButton(
                icon: LucideIcons.trash2,
                onPressed: () {
                  setState(() => _points.clear());
                  analysisProvider.clearAnalysis();
                },
                isDelete: true,
              ),
              const SizedBox(height: 8),
              _MapToolButton(
                icon: LucideIcons.cloudDownload,
                onPressed: () => _showSavedAreas(context),
              ),
            ],
          ),
        ),

        // Zoom Controls
        Positioned(
          bottom: 16,
          right: 16,
          child: Column(
            children: [
              _MapToolButton(
                icon: LucideIcons.plus,
                onPressed: () => _mapController.move(_mapController.camera.center, _mapController.camera.zoom + 1),
              ),
              const SizedBox(height: 8),
              _MapToolButton(
                icon: LucideIcons.minus,
                onPressed: () => _mapController.move(_mapController.camera.center, _mapController.camera.zoom - 1),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MapToolButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final bool isActive;
  final bool isDelete;

  const _MapToolButton({
    required this.icon,
    required this.onPressed,
    this.isActive = false,
    this.isDelete = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.cardTheme.color?.withOpacity(0.9) ?? Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: isActive ? theme.primaryColor : theme.dividerColor.withOpacity(0.1)),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 2)),
          ],
        ),
        child: Icon(
          icon,
          size: 20,
          color: isDelete ? Colors.red : (isActive ? theme.primaryColor : theme.iconTheme.color),
        ),
      ),
    );
  }
}
