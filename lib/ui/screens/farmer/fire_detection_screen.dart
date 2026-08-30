import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:provider/provider.dart';
import '../../../logic/providers/analysis_provider.dart';
import '../../widgets/agro_map.dart';

class FireDetectionScreen extends StatefulWidget {
  const FireDetectionScreen({super.key});

  @override
  State<FireDetectionScreen> createState() => _FireDetectionScreenState();
}

class _FireDetectionScreenState extends State<FireDetectionScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final analysisProvider = context.watch<AnalysisProvider>();
    final hotspots = analysisProvider.fireHotspots;
    final hasHotspots = hotspots.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('DETECÇÃO DE FOGO')),
      body: Column(
        children: [
          Expanded(
            flex: 2,
            child: const AgroMap(),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.cardTheme.color,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -10)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('ALERTAS ATIVOS', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: hasHotspots ? Colors.red.withOpacity(0.1) : Colors.green.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Icon(hasHotspots ? LucideIcons.alertTriangle : LucideIcons.shieldCheck, color: hasHotspots ? Colors.red : Colors.green, size: 14),
                            const SizedBox(width: 8),
                            Text(
                              hasHotspots ? 'RISCO ALTO' : 'SEGURO',
                              style: TextStyle(color: hasHotspots ? Colors.red : Colors.green, fontWeight: FontWeight.bold, fontSize: 10),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: hasHotspots
                        ? ListView.builder(
                            itemCount: hotspots.length,
                            itemBuilder: (context, index) {
                              final h = hotspots[index];
                              return _FireAlertTile(
                                location: h['location'],
                                time: h['time'],
                                intensity: h['intensity'],
                              );
                            },
                          )
                        : Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(LucideIcons.checkCircle2, color: Colors.green.withOpacity(0.3), size: 48),
                                const SizedBox(height: 16),
                                const Text('Nenhum foco de incêndio detectado.', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                                const Text('Monitoramento GEE ativo.', style: TextStyle(color: Colors.grey, fontSize: 10)),
                              ],
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FireAlertTile extends StatelessWidget {
  final String location;
  final String time;
  final String intensity;

  const _FireAlertTile({required this.location, required this.time, required this.intensity});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: theme.primaryColor.withOpacity(0.02),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.red.withOpacity(0.1)),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), shape: BoxShape.circle),
          child: const Icon(LucideIcons.flame, color: Colors.red, size: 20),
        ),
        title: Text(location, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Text('Detectado às $time', style: const TextStyle(fontSize: 12)),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(6)),
          child: Text(intensity, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 10)),
        ),
      ),
    );
  }
}
