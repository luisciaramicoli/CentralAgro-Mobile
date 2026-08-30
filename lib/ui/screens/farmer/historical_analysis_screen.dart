import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../../../logic/providers/analysis_provider.dart';
import '../../../logic/providers/auth_provider.dart';
import '../../../logic/providers/chat_provider.dart';
import 'package:go_router/go_router.dart';

class HistoricalAnalysisScreen extends StatefulWidget {
  const HistoricalAnalysisScreen({super.key});

  @override
  State<HistoricalAnalysisScreen> createState() => _HistoricalAnalysisScreenState();
}

class _HistoricalAnalysisScreenState extends State<HistoricalAnalysisScreen> {
  Map<String, bool> visibleVars = {
    'ndvi': true,
    'soil': true,
    'precip': true,
    'et': true,
  };

  void _showSavedAnalyses(BuildContext context) {
    final analysisProvider = context.read<AnalysisProvider>();
    final authProvider = context.read<AuthProvider>();
    if (authProvider.user?.id == null) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        return FutureBuilder(
          future: analysisProvider.fetchSavedAnalyses(authProvider.user!.id!.toString()),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()));
            }
            if (analysisProvider.savedAnalyses.isEmpty) {
              return const SizedBox(
                height: 200,
                child: Center(child: Text('Nenhum histórico salvo.')),
              );
            }
            return Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text('HISTÓRICO NA NUVEM', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: analysisProvider.savedAnalyses.length,
                    itemBuilder: (context, index) {
                      final item = analysisProvider.savedAnalyses[index];
                      return Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: ListTile(
                          leading: Icon(LucideIcons.lineChart, color: Theme.of(context).primaryColor),
                          title: Text(item['name'] ?? 'Análise ${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          subtitle: Text('ID: ${item['id']}', style: const TextStyle(fontSize: 12)),
                          onTap: () {
                            if (item['csv_data'] != null) {
                              analysisProvider.loadSavedAnalysis(item['csv_data'], item['geojson']);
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final analysisProvider = context.watch<AnalysisProvider>();
    final data = analysisProvider.parsedCsvData;
    final hasData = data.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ANÁLISE ESTRATÉGICA'),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.cloudDownload),
            onPressed: () => _showSavedAnalyses(context),
            tooltip: 'Carregar Histórico Salvo',
          ),
        ],
      ),
      floatingActionButton: hasData ? FloatingActionButton.extended(
        onPressed: () async {
          final authProvider = context.read<AuthProvider>();
          final chatProvider = context.read<ChatProvider>();
          final userId = authProvider.user?.id;
          if (userId == null) return;
          
          final summary = 'Gere um relatório analítico e de risco integrado usando a CentralAgro IA para os seguintes dados do meu talhão:\n'
                          'NDVI Médio: ${analysisProvider.currentNdvi.toStringAsFixed(2)}\n'
                          'Temperatura: ${analysisProvider.latestData?['temp_media_C']}°C\n'
                          'Precipitação: ${analysisProvider.latestData?['precip_total_mm']}mm';
          
          // Abre a tela de chat imediatamente e envia a requisição no background
          context.push('/chat');
          await chatProvider.createSession(userId);
          chatProvider.sendMessage(summary);
        },
        backgroundColor: theme.primaryColor,
        icon: const Icon(LucideIcons.bot, color: Colors.white),
        label: const Text('Relatório de IA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ) : null,
      body: !hasData
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(LucideIcons.barChart4, size: 64, color: theme.primaryColor.withOpacity(0.2)),
                  const SizedBox(height: 16),
                  const Text('Sem dados históricos disponíveis.', style: TextStyle(fontWeight: FontWeight.bold)),
                  const Text('Demarque uma área no Início para processar.', style: TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // executive KPIs
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 1.6,
                    children: [
                      _ExecutiveKpi(title: 'Prob. Estresse', value: '12%', color: Colors.orange, icon: LucideIcons.droplets, theme: theme),
                      _ExecutiveKpi(title: 'Score Operação', value: '85', color: Colors.green, icon: LucideIcons.navigation, theme: theme),
                      _ExecutiveKpi(title: 'VPD (kPa)', value: '1.45', color: Colors.blue, icon: LucideIcons.wind, theme: theme),
                      _ExecutiveKpi(title: 'Vigor Atual', value: '0.84', color: Colors.teal, icon: LucideIcons.activity, theme: theme),
                    ],
                  ),

                  const SizedBox(height: 32),

                  // Toggles
                  const Text('FILTROS DE CAMADA', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.grey)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _VarChip(label: 'NDVI', color: Colors.green, isActive: visibleVars['ndvi']!, onTap: () => setState(() => visibleVars['ndvi'] = !visibleVars['ndvi']!)),
                      _VarChip(label: 'Solo', color: Colors.blue, isActive: visibleVars['soil']!, onTap: () => setState(() => visibleVars['soil'] = !visibleVars['soil']!)),
                      _VarChip(label: 'Chuva', color: Colors.cyan, isActive: visibleVars['precip']!, onTap: () => setState(() => visibleVars['precip'] = !visibleVars['precip']!)),
                      _VarChip(label: 'Evapo', color: Colors.orange, isActive: visibleVars['et']!, onTap: () => setState(() => visibleVars['et'] = !visibleVars['et']!)),
                    ],
                  ),

                  const SizedBox(height: 32),

                  // Main Chart
                  Text('DINÂMICA VEGETATIVA x RECURSOS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: theme.textTheme.bodyMedium?.color?.withOpacity(0.6))),
                  const SizedBox(height: 12),
                  Container(
                    height: 300,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.cardTheme.color,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
                    ),
                    child: LineChart(
                      LineChartData(
                        gridData: const FlGridData(show: false),
                        titlesData: const FlTitlesData(show: false),
                        borderData: FlBorderData(show: false),
                        lineBarsData: [
                          if (visibleVars['ndvi']!)
                            LineChartBarData(
                              spots: data.asMap().entries.map((e) => FlSpot(e.key.toDouble(), double.tryParse(e.value['ndvi']?.toString() ?? '0') ?? 0.0)).toList(),
                              color: Colors.green,
                              barWidth: 4,
                              isCurved: true,
                              dotData: const FlDotData(show: false),
                            ),
                          if (visibleVars['soil']!)
                            LineChartBarData(
                              spots: data.asMap().entries.map((e) => FlSpot(e.key.toDouble(), (double.tryParse(e.value['umidade_solo_7_28cm_m3m3']?.toString() ?? '0') ?? 0.0) * 100)).toList(),
                              color: Colors.blue,
                              barWidth: 2,
                              dashArray: [5, 5],
                              isCurved: true,
                              dotData: const FlDotData(show: false),
                            ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Soil Depth Heatmap (Stacked Bars)
                  Text('HEATMAP DE UMIDADE (PROFUNDIDADE)', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: theme.textTheme.bodyMedium?.color?.withOpacity(0.6))),
                  const SizedBox(height: 12),
                  Container(
                    height: 250,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: theme.cardTheme.color,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
                    ),
                    child: BarChart(
                      BarChartData(
                        gridData: const FlGridData(show: false),
                        titlesData: const FlTitlesData(show: false),
                        borderData: FlBorderData(show: false),
                        barGroups: data.asMap().entries.map((e) {
                          final l1 = (double.tryParse(e.value['umidade_solo_0_7cm_m3m3']?.toString() ?? '0.3') ?? 0.3) * 10;
                          final l2 = (double.tryParse(e.value['umidade_solo_7_28cm_m3m3']?.toString() ?? '0.4') ?? 0.4) * 10;
                          final l3 = (double.tryParse(e.value['umidade_solo_28_100cm_m3m3']?.toString() ?? '0.5') ?? 0.5) * 10;
                          return BarChartGroupData(
                            x: e.key,
                            barRods: [
                              BarChartRodData(
                                toY: l1 + l2 + l3,
                                rodStackItems: [
                                  BarChartRodStackItem(0, l1, Colors.blue.shade200),
                                  BarChartRodStackItem(l1, l1 + l2, Colors.blue.shade500),
                                  BarChartRodStackItem(l1 + l2, l1 + l2 + l3, Colors.blue.shade900),
                                ],
                                width: 8,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _Legend(label: '0-7cm', color: Colors.blue.shade200),
                      const SizedBox(width: 16),
                      _Legend(label: '7-28cm', color: Colors.blue.shade500),
                      const SizedBox(width: 16),
                      _Legend(label: '28-100cm', color: Colors.blue.shade900),
                    ],
                  ),

                  const SizedBox(height: 32),

                  // Distribuição de Frequência NDVI
                  Text('EVOLUÇÃO DO ÍNDICE VEGETATIVO (NDVI)', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: theme.textTheme.bodyMedium?.color?.withOpacity(0.6))),
                  const SizedBox(height: 12),
                  Container(
                    height: 200,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: theme.cardTheme.color,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
                    ),
                    child: BarChart(
                      BarChartData(
                        gridData: const FlGridData(show: false),
                        titlesData: const FlTitlesData(show: false),
                        borderData: FlBorderData(show: false),
                        barGroups: data.asMap().entries.map((e) {
                          final ndvi = double.tryParse(e.value['ndvi']?.toString() ?? '0') ?? 0.0;
                          return BarChartGroupData(
                            x: e.key,
                            barRods: [
                              BarChartRodData(
                                toY: ndvi,
                                color: ndvi > 0.5 ? Colors.green : Colors.orange,
                                width: 8,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }
}

class _ExecutiveKpi extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  final IconData icon;
  final ThemeData theme;

  const _ExecutiveKpi({required this.title, required this.value, required this.color, required this.icon, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(height: 8),
          Text(title, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: theme.textTheme.bodyMedium?.color?.withOpacity(0.6))),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}

class _VarChip extends StatelessWidget {
  final String label;
  final Color color;
  final bool isActive;
  final VoidCallback onTap;

  const _VarChip({required this.label, required this.color, required this.isActive, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? color.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isActive ? color : Colors.grey.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(isActive ? LucideIcons.eye : LucideIcons.eyeOff, size: 14, color: isActive ? color : Colors.grey),
            const SizedBox(width: 8),
            Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: isActive ? color : Colors.grey)),
          ],
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final String label;
  final Color color;
  const _Legend({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.grey)),
      ],
    );
  }
}
