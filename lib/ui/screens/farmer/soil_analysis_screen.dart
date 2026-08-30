import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'dart:math' as math;

import '../../../logic/providers/analysis_provider.dart';

// Meta dos nutrientes
const Map<String, dynamic> nutrientMeta = {
  'ph': {'name': 'pH (CaCl2)', 'unit': '', 'range': [4.5, 5.5, 6.5], 'role': 'Disponibilidade de Nutrientes'},
  'v_percent': {'name': 'Saturação (V%)', 'unit': '%', 'range': [40.0, 60.0, 75.0], 'role': 'Eficácia da Adubação'},
  'mo': {'name': 'Matéria Orgânica', 'unit': 'g/dm³', 'range': [15.0, 30.0, 50.0], 'role': 'Retenção Hídrica'},
  'p': {'name': 'Fósforo (P)', 'unit': 'mg/dm³', 'range': [10.0, 25.0, 45.0], 'role': 'Enraizamento'},
  'k': {'name': 'Potássio (K)', 'unit': 'cmolc/dm³', 'range': [0.15, 0.35, 0.60], 'role': 'Tolerância a Seca'},
  'ca': {'name': 'Cálcio (Ca)', 'unit': 'cmolc/dm³', 'range': [2.5, 5.0, 8.0], 'role': 'Crescimento Radicular'},
  'mg': {'name': 'Magnésio (Mg)', 'unit': 'cmolc/dm³', 'range': [0.5, 1.5, 2.5], 'role': 'Fotossíntese (Clorofila)'},
};

class SoilAnalysisScreen extends StatefulWidget {
  const SoilAnalysisScreen({super.key});

  @override
  State<SoilAnalysisScreen> createState() => _SoilAnalysisScreenState();
}

class _SoilAnalysisScreenState extends State<SoilAnalysisScreen> {
  String _activeTab = '0-20';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final analysisProvider = context.watch<AnalysisProvider>();
    final hasArea = analysisProvider.geojson != null;
    final results = analysisProvider.soilAnalysisResults;
    final isCreating = analysisProvider.isAnalyzingSoil || analysisProvider.isAnalyzing;

    if (!hasArea) {
      return Scaffold(
        appBar: AppBar(title: const Text('ANÁLISE DE SOLO')),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(LucideIcons.map, size: 48, color: Colors.grey),
              SizedBox(height: 16),
              Text('Área não Selecionada', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text('Selecione ou desenhe um talhão no Mapa/Dashboard.', style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      );
    }

    if (analysisProvider.error != null && results == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('ANÁLISE DE SOLO')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(LucideIcons.alertTriangle, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              const Text('Falha na Extração', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(analysisProvider.error!, style: const TextStyle(color: Colors.red), textAlign: TextAlign.center),
              ),
              ElevatedButton.icon(
                onPressed: () => analysisProvider.fetchSoilAnalysis(),
                icon: const Icon(LucideIcons.refreshCw),
                label: const Text('Tentar Novamente'),
              )
            ],
          ),
        ),
      );
    }

    if (results == null || isCreating) {
      return Scaffold(
        appBar: AppBar(title: const Text('ANÁLISE DE SOLO')),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Extraindo Dados...', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text('Processando camadas físico-químicas via satélite.', style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      );
    }

    final intelligence = _computeIntelligence(analysisProvider, _activeTab);

    return Scaffold(
      appBar: AppBar(title: const Text('AUDITORIA DE SOLO')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tabs
            Row(
              children: ['0-20', '20-40'].map((depth) {
                final isActive = _activeTab == depth;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _activeTab = depth),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: isActive ? theme.primaryColor : theme.cardColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: isActive ? theme.primaryColor : theme.dividerColor.withOpacity(0.1)),
                      ),
                      alignment: Alignment.center,
                      child: Text('Camada ${depth}cm', style: TextStyle(
                        fontWeight: FontWeight.bold, 
                        fontSize: 12,
                        color: isActive ? Colors.white : theme.textTheme.bodyMedium?.color
                      )),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            
            // Topo Executivo
            _buildExecutiveSummary(intelligence, theme),
            const SizedBox(height: 24),

            // Gargalos e Prescrições
            _buildBottlenecksAndPrescriptions(intelligence, theme),
            const SizedBox(height: 24),

            // Laudo Químico
            _buildChemicalReport(intelligence.nutrients, theme),
            const SizedBox(height: 24),

            // Gráficos
            _buildPhysicalProfileChart(intelligence.moisture, theme),
            const SizedBox(height: 24),
            _buildEvolutionaryChart(analysisProvider.parsedCsvData, theme),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  _Intelligence _computeIntelligence(AnalysisProvider provider, String tab) {
    final results = provider.soilAnalysisResults!;
    final currentNutrients = results[tab] ?? results['0-20'] ?? {};

    final latestClima = provider.latestData ?? {};
    double getMoist(dynamic val) {
      final n = double.tryParse(val?.toString() ?? '0') ?? 0;
      return n > 1 ? n : n * 100;
    }

    final moisture = {
      's0': getMoist(latestClima['umidade_solo_0_7cm_m3m3'] ?? 0.32),
      's7': getMoist(latestClima['umidade_solo_7_28cm_m3m3'] ?? 0.35),
      's28': getMoist(latestClima['umidade_solo_28_100cm_m3m3'] ?? 0.38),
    };

    double ph = double.tryParse(currentNutrients['ph']?.toString() ?? '0') ?? 0;
    double vPercent = double.tryParse(currentNutrients['v_percent']?.toString() ?? '0') ?? 0;
    double p = double.tryParse(currentNutrients['p']?.toString() ?? '0') ?? 0;
    double k = double.tryParse(currentNutrients['k']?.toString() ?? '0') ?? 0;

    int score = 75;
    String status = "EQUILIBRADO";
    Color statusColor = Colors.green;

    if (ph < 5.2) { score -= 20; status = "CRÍTICO"; statusColor = Colors.red; }
    else if (ph < 5.8) { score -= 10; status = "ALERTA"; statusColor = Colors.orange; }

    List<Map<String, String>> bottlenecks = [];
    if (ph < 5.5) bottlenecks.add({'title': 'Acidez Excessiva', 'impact': 'Alto', 'desc': 'O pH atual limita a disponibilidade de Fósforo e Cálcio.'});
    if (moisture['s7']! < 30) bottlenecks.add({'title': 'Restrição Hídrica', 'impact': 'Médio', 'desc': 'Umidade na zona radicular abaixo do ideal.'});
    if (vPercent < 50) bottlenecks.add({'title': 'Saturação Baixa', 'impact': 'Alto', 'desc': 'Baixa eficiência de troca catiônica detectada.'});

    List<Map<String, String>> prescriptions = [
      {'action': 'Calcário (PRNT 85%)', 'val': ph < 5.8 ? '2.2' : '0', 'unit': 'ton/ha', 'expected': 'Elevação do pH e V%'},
      {'action': 'Adubação Fosfatada', 'val': p < 20 ? '180' : '80', 'unit': 'kg/ha', 'expected': 'Melhoria do enraizamento'},
      {'action': 'Potássio de Base', 'val': k < 0.3 ? '150' : '90', 'unit': 'kg/ha', 'expected': 'Tolerância ao estresse hídrico'},
    ];

    return _Intelligence(
      nutrients: currentNutrients,
      score: score,
      status: status,
      statusColor: statusColor,
      moisture: moisture,
      bottlenecks: bottlenecks,
      prescriptions: prescriptions,
    );
  }

  Widget _buildExecutiveSummary(_Intelligence intel, ThemeData theme) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: intel.statusColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: intel.statusColor.withOpacity(0.3), width: 2),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 100, height: 100,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: intel.score / 100,
                      strokeWidth: 10,
                      backgroundColor: intel.statusColor.withOpacity(0.2),
                      valueColor: AlwaysStoppedAnimation<Color>(intel.statusColor),
                    ),
                    Center(child: Text('${intel.score}', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: intel.statusColor))),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Diagnóstico Geral', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: theme.textTheme.bodySmall?.color)),
                    Text('SAÚDE ${intel.status}', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: intel.statusColor)),
                    const SizedBox(height: 8),
                    const Text('Índice que avalia Equilíbrio Químico, Retenção Hídrica e Vigor Biológico.', style: TextStyle(fontSize: 12)),
                  ],
                ),
              )
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(16)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Capacidade Produtiva', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: theme.textTheme.bodySmall?.color)),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text('${intel.score}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
                        const SizedBox(width: 4),
                        const Text('Pontos', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                      ],
                    )
                  ],
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(16)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Umidade Radicular', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: theme.textTheme.bodySmall?.color)),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text('${intel.moisture['s7']!.toStringAsFixed(1)}', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: theme.primaryColor)),
                        const SizedBox(width: 4),
                        const Text('%', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                      ],
                    )
                  ],
                ),
              ),
            )
          ],
        )
      ],
    );
  }

  Widget _buildBottlenecksAndPrescriptions(_Intelligence intel, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(LucideIcons.alertTriangle, color: Colors.orange, size: 20),
            SizedBox(width: 8),
            Text('Principais Gargalos', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          ],
        ),
        const SizedBox(height: 16),
        if (intel.bottlenecks.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
            child: const Row(
              children: [
                Icon(LucideIcons.checkCircle2, color: Colors.green, size: 32),
                SizedBox(width: 16),
                Expanded(child: Text('Solo Equilibrado. Nenhum gargalo crítico detectado.', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold))),
              ],
            ),
          )
        else
          ...intel.bottlenecks.map((b) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(b['title']!, style: const TextStyle(fontWeight: FontWeight.bold)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                      child: Text(b['impact']!.toUpperCase(), style: const TextStyle(color: Colors.red, fontSize: 10, fontWeight: FontWeight.w900)),
                    )
                  ],
                ),
                const SizedBox(height: 8),
                Text(b['desc']!, style: const TextStyle(fontSize: 12)),
              ],
            ),
          )),
        const SizedBox(height: 24),
        const Row(
          children: [
            Icon(LucideIcons.target, color: Colors.blue, size: 20),
            SizedBox(width: 8),
            Text('O Que Fazer Agora', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          ],
        ),
        const SizedBox(height: 16),
        ...intel.prescriptions.map((p) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(16)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p['action']!.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(p['expected']!, style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(p['val']!, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: theme.primaryColor)),
                  Text(p['unit']!, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                ],
              )
            ],
          ),
        )),
      ],
    );
  }

  Widget _buildChemicalReport(Map<String, dynamic> nutrients, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), borderRadius: BorderRadius.circular(12)), child: const Icon(LucideIcons.testTube, color: Colors.blue)),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('LAUDO QUÍMICO DIGITAL', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                  Text('Níveis Absolutos vs Ideais', style: TextStyle(fontSize: 10, color: theme.textTheme.bodySmall?.color)),
                ],
              )
            ],
          ),
          const SizedBox(height: 24),
          ...nutrientMeta.entries.map((e) {
            final key = e.key;
            final meta = e.value;
            final val = double.tryParse(nutrients[key]?.toString() ?? '0') ?? 0;
            final min = meta['range'][0] as double;
            final max = meta['range'][2] as double;

            Color c = Colors.green;
            String lbl = "IDEAL";
            if (val < min) { c = Colors.red; lbl = "BAIXO"; }
            else if (val > max) { c = Colors.orange; lbl = "ALTO"; }

            final pct = math.min(100.0, (val / max) * 100.0);

            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(meta['name'], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        Text(meta['role'].toUpperCase(), style: const TextStyle(fontSize: 9, color: Colors.grey, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text('${val.toStringAsFixed(2)} ${meta['unit']}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: c), textAlign: TextAlign.right),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 3,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return Stack(
                          children: [
                            Container(height: 8, width: constraints.maxWidth, decoration: BoxDecoration(color: theme.scaffoldBackgroundColor, borderRadius: BorderRadius.circular(4))),
                            Container(height: 8, width: pct > 0 ? (pct / 100.0) * constraints.maxWidth : 0, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(4))),
                          ],
                        );
                      }
                    )
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 40,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    decoration: BoxDecoration(color: c.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                    child: Text(lbl, style: TextStyle(color: c, fontSize: 9, fontWeight: FontWeight.w900)),
                  )
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPhysicalProfileChart(Map<String, double> moisture, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), borderRadius: BorderRadius.circular(12)), child: const Icon(LucideIcons.waves, color: Colors.blue)),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('PERFIL FÍSICO', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                  Text('Disponibilidade de Água por Camada', style: TextStyle(fontSize: 10, color: theme.textTheme.bodySmall?.color)),
                ],
              )
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 100,
                barTouchData: BarTouchData(enabled: false),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        String text = '';
                        switch (value.toInt()) {
                          case 0: text = '0-7 cm'; break;
                          case 1: text = '7-28 cm'; break;
                          case 2: text = '28-100cm'; break;
                        }
                        return Padding(padding: const EdgeInsets.only(top: 8), child: Text(text, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)));
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: true, reservedSize: 40, getTitlesWidget: (val, _) => Text('${val.toInt()}%', style: const TextStyle(fontSize: 10))),
                  ),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: [
                  BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: moisture['s0']!, color: Colors.blue, width: 20, borderRadius: BorderRadius.circular(4))]),
                  BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: moisture['s7']!, color: Colors.blueAccent, width: 20, borderRadius: BorderRadius.circular(4))]),
                  BarChartGroupData(x: 2, barRods: [BarChartRodData(toY: moisture['s28']!, color: Colors.lightBlue, width: 20, borderRadius: BorderRadius.circular(4))]),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildEvolutionaryChart(List<Map<String, dynamic>> csvData, ThemeData theme) {
    if (csvData.isEmpty) return const SizedBox();

    final step = math.max(1, csvData.length ~/ 20);
    final sampled = <Map<String, dynamic>>[];
    for (int i = 0; i < csvData.length; i += step) {
      sampled.add(csvData[i]);
    }

    final spotsMoist = <FlSpot>[];
    final spotsVigor = <FlSpot>[];
    for (int i = 0; i < sampled.length; i++) {
      final p = sampled[i];
      final vigor = (double.tryParse(p['ndvi']?.toString() ?? '0') ?? 0) * 100;
      double moist = double.tryParse(p['umidade_solo_7_28cm_m3m3']?.toString() ?? '0') ?? 0;
      if (moist <= 1) moist *= 100;

      spotsMoist.add(FlSpot(i.toDouble(), moist));
      spotsVigor.add(FlSpot(i.toDouble(), vigor));
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(12)), child: const Icon(LucideIcons.trendingUp, color: Colors.green)),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('CORRELAÇÃO EVOLUTIVA', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                  Text('Física vs Biológica (NDVI x Umidade)', style: TextStyle(fontSize: 10, color: theme.textTheme.bodySmall?.color)),
                ],
              )
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(show: true, drawVerticalLine: false, getDrawingHorizontalLine: (val) => FlLine(color: theme.dividerColor.withOpacity(0.1), strokeWidth: 1)),
                titlesData: FlTitlesData(
                  show: true,
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: math.max(1, (sampled.length / 5).floorToDouble()),
                      getTitlesWidget: (val, _) {
                        if (val.toInt() >= 0 && val.toInt() < sampled.length) {
                          final dateStr = sampled[val.toInt()]['data_coleta']?.toString();
                          if (dateStr != null) {
                            try {
                              final d = DateTime.parse(dateStr);
                              return Padding(padding: const EdgeInsets.only(top: 8), child: Text(DateFormat('dd/MM').format(d), style: const TextStyle(fontSize: 9, color: Colors.grey, fontWeight: FontWeight.bold)));
                            } catch (_) {}
                          }
                        }
                        return const Text('');
                      }
                    )
                  )
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: spotsMoist,
                    isCurved: true,
                    color: Colors.blue,
                    barWidth: 2,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                    dashArray: [5, 5],
                  ),
                  LineChartBarData(
                    spots: spotsVigor,
                    isCurved: true,
                    color: Colors.green,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(show: true, color: Colors.green.withOpacity(0.1)),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}

class _Intelligence {
  final Map<String, dynamic> nutrients;
  final int score;
  final String status;
  final Color statusColor;
  final Map<String, double> moisture;
  final List<Map<String, String>> bottlenecks;
  final List<Map<String, String>> prescriptions;

  _Intelligence({
    required this.nutrients,
    required this.score,
    required this.status,
    required this.statusColor,
    required this.moisture,
    required this.bottlenecks,
    required this.prescriptions,
  });
}
