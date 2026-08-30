import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../../../data/models/productivity_model.dart';
import '../../../logic/providers/analysis_provider.dart';

class ProductivityChartsScreen extends StatelessWidget {
  const ProductivityChartsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final analysisProvider = context.watch<AnalysisProvider>();
    final data = analysisProvider.parsedCsvData;
    final hasData = data.isNotEmpty;
    final productivityData = hasData
        ? ProductivityData.fromAnalysis(analysisProvider.currentNdvi)
        : ProductivityData.empty();

    return Scaffold(
      appBar: AppBar(title: const Text('ANÁLISE DE VIGOR')),
      body: !hasData
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(LucideIcons.barChart3, size: 64, color: theme.primaryColor.withOpacity(0.2)),
                  const SizedBox(height: 16),
                  const Text('Sem dados de vigor.', style: TextStyle(fontWeight: FontWeight.bold)),
                  const Text('Realize uma análise no Dashboard primeiro.', style: TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  _ChartCard(
                    title: 'EVOLUÇÃO DO RENDIMENTO (KG/HA)',
                    chart: LineChart(
                      LineChartData(
                        gridData: const FlGridData(show: false),
                        titlesData: const FlTitlesData(show: false),
                        borderData: FlBorderData(show: false),
                        lineBarsData: [
                          LineChartBarData(
                            spots: productivityData.chartPoints.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.real)).toList(),
                            isCurved: true,
                            color: Colors.blue,
                            barWidth: 4,
                            dotData: const FlDotData(show: false),
                          ),
                          LineChartBarData(
                            spots: productivityData.chartPoints.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.ideal)).toList(),
                            isCurved: true,
                            color: Colors.grey.withOpacity(0.3),
                            barWidth: 2,
                            dashArray: [5, 5],
                            dotData: const FlDotData(show: false),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _ChartCard(
                    title: 'ÍNDICE DE VIGOR VEGETATIVO (NDVI)',
                    chart: BarChart(
                      BarChartData(
                        gridData: const FlGridData(show: false),
                        titlesData: const FlTitlesData(show: false),
                        borderData: FlBorderData(show: false),
                        barGroups: data.asMap().entries.map((e) {
                          return BarChartGroupData(
                            x: e.key,
                            barRods: [
                              BarChartRodData(
                                toY: (double.tryParse(e.value['ndvi']?.toString() ?? '0') ?? 0.0).clamp(0, 1),
                                color: theme.primaryColor,
                                width: 8,
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  final String title;
  final Widget chart;

  const _ChartCard({required this.title, required this.chart});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
          const SizedBox(height: 24),
          SizedBox(height: 250, child: chart),
        ],
      ),
    );
  }
}
