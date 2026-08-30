import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../logic/providers/analysis_provider.dart';

class PestPredictionScreen extends StatefulWidget {
  const PestPredictionScreen({super.key});

  @override
  State<PestPredictionScreen> createState() => _PestPredictionScreenState();
}

class _PestPredictionScreenState extends State<PestPredictionScreen> {
  final Map<String, bool?> fieldAnswers = {
    'standingWater': null,
    'exposedWaste': null,
    'denseWeeds': null,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final analysisProvider = context.watch<AnalysisProvider>();
    final hasData = analysisProvider.csvData != null;

    // Calculate dynamic risk based on analysis + field answers
    double baseRisk = analysisProvider.pestRisk;
    final yesCount = fieldAnswers.values.where((v) => v == true).length;
    double globalRisk = (baseRisk + (yesCount * 15)).clamp(0, 100);

    return Scaffold(
      appBar: AppBar(title: const Text('RISCO DE PRAGAS')),
      body: !hasData
          ? const Center(child: _OfflineCard(message: 'Realize uma análise no Dashboard para ativar a predição fitossanitária.'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // Global Risk Circle
                  _GlobalRiskCircle(risk: globalRisk),

                  const SizedBox(height: 32),

                  // 7-Day Forecast
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('FORECAST 7 DIAS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1)),
                  ),
                  const SizedBox(height: 16),
                  _PestForecastChart(baseRisk: globalRisk, theme: theme),

                  const SizedBox(height: 32),

                  // Field Refinement
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('REFINO LOCAL (VISTORIA)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1)),
                  ),
                  const SizedBox(height: 16),
                  _DiagnosticQuestion(
                    label: 'Lâmina d\'água parada na área?',
                    value: fieldAnswers['standingWater'],
                    onChanged: (val) => setState(() => fieldAnswers['standingWater'] = val),
                  ),
                  _DiagnosticQuestion(
                    label: 'Resíduos culturais densos?',
                    value: fieldAnswers['exposedWaste'],
                    onChanged: (val) => setState(() => fieldAnswers['exposedWaste'] = val),
                  ),
                  _DiagnosticQuestion(
                    label: 'Infestação de plantas daninhas?',
                    value: fieldAnswers['denseWeeds'],
                    onChanged: (val) => setState(() => fieldAnswers['denseWeeds'] = val),
                  ),

                  const SizedBox(height: 32),

                  // Active Threats
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('AMEAÇAS PRIORITÁRIAS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1)),
                  ),
                  const SizedBox(height: 16),
                  _PestTile(name: 'Ferrugem da Soja', risk: globalRisk.toInt(), impact: 'ALTO', theme: theme),
                  _PestTile(name: 'Lagarta do Cartucho', risk: (globalRisk * 0.6).toInt(), impact: 'MÉDIO', theme: theme),
                ],
              ),
            ),
    );
  }
}

class _GlobalRiskCircle extends StatelessWidget {
  final double risk;
  const _GlobalRiskCircle({required this.risk});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = risk > 70 ? Colors.red : (risk > 40 ? Colors.amber : Colors.green);
    final status = risk > 70 ? 'CRÍTICO' : (risk > 40 ? 'MODERADO' : 'BAIXO');

    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Text('STATUS FITOSSANITÁRIO GERAL', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10, color: theme.textTheme.bodyMedium?.color?.withOpacity(0.6))),
          const SizedBox(height: 20),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 140,
                height: 140,
                child: CircularProgressIndicator(
                  value: risk / 100,
                  strokeWidth: 14,
                  backgroundColor: color.withOpacity(0.1),
                  color: color,
                ),
              ),
              Column(
                children: [
                  Text('${risk.toInt()}%', style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: color)),
                  Text(status, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color, letterSpacing: 1)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PestForecastChart extends StatelessWidget {
  final double baseRisk;
  final ThemeData theme;

  const _PestForecastChart({required this.baseRisk, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
      ),
      child: BarChart(
        BarChartData(
          gridData: const FlGridData(show: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (val, meta) {
                  const days = ['S', 'T', 'Q', 'Q', 'S', 'S', 'D'];
                  return Text(days[val.toInt() % 7], style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey));
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(7, (i) {
            final dayRisk = (baseRisk + (i * 2) - 5).clamp(0.0, 100.0);
            final color = dayRisk > 70 ? Colors.red : (dayRisk > 40 ? Colors.amber : Colors.green);
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: dayRisk,
                  color: color,
                  width: 16,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

class _OfflineCard extends StatelessWidget {
  final String message;
  const _OfflineCard({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(LucideIcons.radio, color: Colors.grey, size: 64),
          const SizedBox(height: 24),
          Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _DiagnosticQuestion extends StatelessWidget {
  final String label;
  final bool? value;
  final Function(bool) onChanged;

  const _DiagnosticQuestion({required this.label, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
          Row(
            children: [
              _ChoiceBtn(label: 'SIM', isSelected: value == true, onTap: () => onChanged(true)),
              const SizedBox(width: 8),
              _ChoiceBtn(label: 'NÃO', isSelected: value == false, onTap: () => onChanged(false)),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChoiceBtn extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ChoiceBtn({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? theme.primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isSelected ? theme.primaryColor : Colors.grey.withOpacity(0.3)),
        ),
        child: Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: isSelected ? Colors.white : Colors.grey)),
      ),
    );
  }
}

class _PestTile extends StatelessWidget {
  final String name;
  final int risk;
  final String impact;
  final ThemeData theme;

  const _PestTile({required this.name, required this.risk, required this.impact, required this.theme});

  @override
  Widget build(BuildContext context) {
    final color = risk > 70 ? Colors.red : Colors.amber;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
          child: Icon(LucideIcons.bug, color: color, size: 20),
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Text('Impacto: $impact', style: const TextStyle(fontSize: 11)),
        trailing: Text('$risk%', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: color)),
      ),
    );
  }
}
