import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../logic/providers/analysis_provider.dart';
import '../../../logic/providers/auth_provider.dart';
import '../../../logic/providers/chat_provider.dart';
import 'dart:math' as math;

class ProductivityPredictionScreen extends StatefulWidget {
  const ProductivityPredictionScreen({super.key});

  @override
  State<ProductivityPredictionScreen> createState() => _ProductivityPredictionScreenState();
}

class _ProductivityPredictionScreenState extends State<ProductivityPredictionScreen> {
  String _selectedCrop = 'soybean';

  final List<Map<String, dynamic>> crops = [
    {'id': 'soybean', 'label': 'Soja', 'icon': LucideIcons.leaf, 'desc': 'Cultura sensível ao fotoperíodo e exigente em fósforo.'},
    {'id': 'corn', 'label': 'Milho', 'icon': LucideIcons.sprout, 'desc': 'Alta exigência em nitrogênio e sensível a veranicos.'},
    {'id': 'wheat', 'label': 'Trigo', 'icon': LucideIcons.trendingUp, 'desc': 'Cultura de inverno com teto dependente de acúmulo térmico.'},
    {'id': 'cotton', 'label': 'Algodão', 'icon': LucideIcons.target, 'desc': 'Ciclo longo e complexo. O vigor é crucial.'},
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final analysisProvider = context.watch<AnalysisProvider>();
    final hasArea = analysisProvider.geojson != null;
    final isPredicting = analysisProvider.isPredicting;
    final data = analysisProvider.productivityData;

    return Scaffold(
      appBar: AppBar(title: const Text('PROJEÇÃO DE SAFRA (GEE)')),
      floatingActionButton: (data != null && !isPredicting) ? FloatingActionButton.extended(
        onPressed: () async {
          final authProvider = context.read<AuthProvider>();
          final chatProvider = context.read<ChatProvider>();
          final userId = authProvider.user?.id;
          if (userId == null) return;
          
          final summary = 'Analise minha previsão de safra e me dê recomendações. Cultura: $_selectedCrop.\n'
                          'Produtividade Estimada: ${(data['productivity'] ?? 0).toInt()} kg/ha\n'
                          'Volume Total: ${(data['totalVolume'] ?? 0).toStringAsFixed(1)} ton\n'
                          'Receita Estimada: R\$ ${(data['marketValue'] ?? 0).toInt()}';
          
          context.push('/chat');
          await chatProvider.createSession(userId);
          chatProvider.sendMessage(summary);
        },
        backgroundColor: theme.primaryColor,
        icon: const Icon(LucideIcons.bot, color: Colors.white),
        label: const Text('Relatório de IA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ) : null,
      body: !hasArea
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(LucideIcons.target, size: 64, color: theme.primaryColor.withOpacity(0.2)),
                  const SizedBox(height: 16),
                  const Text('Área não demarcada.', style: TextStyle(fontWeight: FontWeight.bold)),
                  const Text('Demarque um talhão no Mapa primeiro.', style: TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Crop Selector
                  const Text('SELECIONE A CULTURA', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.grey)),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: crops.map((c) => _CropChip(
                        label: c['label'], 
                        value: c['id'], 
                        icon: c['icon'],
                        groupValue: _selectedCrop, 
                        onChanged: (v) => setState(() => _selectedCrop = v)
                      )).toList(),
                    ),
                  ),

                  const SizedBox(height: 24),

                  if (analysisProvider.error != null && data == null) ...[
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 40),
                          const Icon(LucideIcons.alertTriangle, size: 48, color: Colors.red),
                          const SizedBox(height: 16),
                          const Text('Falha na Extração', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Text(analysisProvider.error!, style: const TextStyle(color: Colors.red), textAlign: TextAlign.center),
                          ),
                          ElevatedButton.icon(
                            onPressed: () => analysisProvider.fetchProductivityPrediction(_selectedCrop),
                            icon: const Icon(LucideIcons.refreshCw),
                            label: const Text('Tentar Novamente'),
                          )
                        ],
                      ),
                    ),
                  ] else if (data == null || isPredicting) ...[
                    Center(
                      child: Column(
                        children: [
                          const SizedBox(height: 40),
                          if (isPredicting) ...[
                            const CircularProgressIndicator(),
                            const SizedBox(height: 16),
                            const Text('Processando satélite...', style: TextStyle(fontWeight: FontWeight.bold)),
                            const Text('Isso pode levar de 15 a 30 segundos', style: TextStyle(fontSize: 12, color: Colors.grey)),
                          ] else ...[
                            Icon(LucideIcons.cloud, size: 64, color: theme.primaryColor.withOpacity(0.3)),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: () => analysisProvider.fetchProductivityPrediction(_selectedCrop),
                              icon: const Icon(LucideIcons.activity),
                              label: const Text('Processar Safra na Nuvem'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: theme.primaryColor,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ] else ...[
                    // Intelligence Computed
                    Builder(
                      builder: (context) {
                        final intel = _computeIntelligence(data, analysisProvider.parsedCsvData);
                        
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // KPIs
                            GridView.count(
                              crossAxisCount: 2,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              mainAxisSpacing: 16,
                              crossAxisSpacing: 16,
                              childAspectRatio: 1.5,
                              children: [
                                _KpiSmall(label: 'Status da Safra', value: intel.status, theme: theme, color: intel.statusColor),
                                _KpiSmall(label: 'Produtividade Est.', value: '${(data['productivity'] ?? 0).toInt()} kg/ha', theme: theme),
                                _KpiSmall(label: 'Volume Total', value: '${(data['totalVolume'] ?? 0).toStringAsFixed(1)} ton', theme: theme),
                                _KpiSmall(label: 'Receita Est.', value: 'R\$ ${(data['marketValue'] ?? 0).toInt()}', theme: theme, color: theme.primaryColor),
                              ],
                            ),

                            const SizedBox(height: 32),

                            // Gap Analysis
                            _buildGapAnalysis(intel, theme),
                            
                            const SizedBox(height: 24),
                            
                            // Causes
                            _buildCausalAnalysis(intel, theme),

                            const SizedBox(height: 32),

                            // Yield Curve
                            const Text('CURVA DE RENDIMENTO (GEE)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1)),
                            const SizedBox(height: 16),
                            _buildYieldCurveChart(data, theme),

                            const SizedBox(height: 32),

                            // Phenological Phases
                            const Text('ESTÁGIO FENOLÓGICO', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1)),
                            const SizedBox(height: 16),
                            _buildPhenologyTimeline(data, theme),

                            const SizedBox(height: 32),

                            // Drivers & Actions
                            _buildDriversAndActions(intel, theme),

                            const SizedBox(height: 32),
                            
                            Center(
                              child: ElevatedButton.icon(
                                onPressed: () => analysisProvider.fetchProductivityPrediction(_selectedCrop),
                                icon: const Icon(LucideIcons.refreshCw),
                                label: const Text('Recalcular'),
                              ),
                            ),
                            const SizedBox(height: 60),
                          ],
                        );
                      }
                    )
                  ],
                ],
              ),
            ),
    );
  }

  _Intelligence _computeIntelligence(Map<String, dynamic> yieldData, List<Map<String, dynamic>> csvData) {
    final chartPoints = yieldData['chartPoints'] as List<dynamic>? ?? [];
    double gapKg = 0;
    double gapPercent = 0;
    double gapMoney = 0;
    
    if (chartPoints.isNotEmpty) {
      final lastPoint = chartPoints.last;
      double ideal = double.tryParse(lastPoint['ideal']?.toString() ?? '0') ?? 0;
      double real = double.tryParse(lastPoint['real']?.toString() ?? '0') ?? 0;
      gapKg = math.max(0, ideal - real);
      gapPercent = ideal > 0 ? (gapKg / ideal) * 100 : 0;
      
      double bagPrice = double.tryParse(yieldData['marketValue']?.toString() ?? '0') ?? 0;
      gapMoney = gapPercent > 0 ? (gapPercent / 100) * bagPrice : 0; 
    }
    
    String status = gapPercent < 5 ? 'DENTRO DO POTENCIAL' : gapPercent < 15 ? 'ATENÇÃO' : 'ABAIXO DO POTENCIAL';
    Color statusColor = gapPercent < 5 ? Colors.green : gapPercent < 15 ? Colors.orange : Colors.red;

    List<Map<String, dynamic>> causes = [];
    List<String> actions = [];
    
    if (csvData.isNotEmpty) {
      final recentData = csvData.length > 60 ? csvData.sublist(csvData.length - 60) : csvData;
      int droughtDays = 0;
      int heatDays = 0;
      
      for (var d in recentData) {
        double soil7 = double.tryParse(d['umidade_solo_7_28cm_m3m3']?.toString() ?? d['umidade_solo_7_28cm']?.toString() ?? '0') ?? 0;
        if (soil7 <= 1 && soil7 > 0) soil7 *= 100;
        
        double tempMax = double.tryParse(d['temp_max_C']?.toString() ?? d['temp_media_C']?.toString() ?? '0') ?? 0;
        
        if (soil7 > 0 && soil7 < 20) droughtDays++;
        if (tempMax > 32) heatDays++;
      }
      
      if (droughtDays > 10) {
        causes.add({'icon': LucideIcons.droplets, 'title': 'Déficit Hídrico', 'desc': 'Solo permaneceu crítico por $droughtDays dias.'});
        actions.add('Ajustar lâmina de irrigação urgente ou antecipar dessecação.');
      }
      if (heatDays > 7) {
        causes.add({'icon': LucideIcons.thermometerSun, 'title': 'Estresse Térmico', 'desc': 'Temperaturas > 32°C por $heatDays dias causaram abortamento floral.'});
        actions.add('Revisar época de plantio para a próxima safra.');
      }
      
      if (causes.isEmpty && gapPercent > 10) {
        causes.add({'icon': LucideIcons.shieldAlert, 'title': 'Queda de Vigor', 'desc': 'Queda de NDVI sem correlação climática direta (pragas/doenças?).'});
        actions.add('Realizar vistoria in-loco imediata (nematoides/lagartas).');
      } else if (causes.isEmpty) {
        causes.add({'icon': LucideIcons.checkCircle2, 'title': 'Estável', 'desc': 'Desenvolvimento respondendo bem ao clima atual.'});
        actions.add('Manter os tratos culturais planejados.');
      }
    } else {
      if (gapPercent > 15) {
        causes.add({'icon': LucideIcons.alertTriangle, 'title': 'Queda Severa', 'desc': 'O índice NDVI descolou do potencial genético.'});
        actions.add('Verifique o histórico climático para causas exatas.');
      } else {
        causes.add({'icon': LucideIcons.checkCircle2, 'title': 'Safra no Trilho', 'desc': 'Desenvolvimento compatível com a média histórica.'});
        actions.add('Manter plano de manejo atual.');
      }
    }

    double prod = double.tryParse(yieldData['productivity']?.toString() ?? '0') ?? 0;
    
    List<Map<String, dynamic>> drivers = [
      {'name': 'Vigor (NDVI)', 'impact': prod > 0 ? '+ Elevado' : 'Crítico', 'positive': true},
      {'name': 'Acúmulo Térmico', 'impact': 'Estável', 'positive': true},
      {'name': 'Água Disponível', 'impact': causes.any((c) => c['title'].toString().contains('Hídrico')) ? '- Risco' : 'Adequado', 'positive': !causes.any((c) => c['title'].toString().contains('Hídrico'))},
    ];

    return _Intelligence(
      gapKg: gapKg,
      gapPercent: gapPercent,
      gapMoney: gapMoney,
      status: status,
      statusColor: statusColor,
      causes: causes,
      actions: actions,
      drivers: drivers,
    );
  }

  Widget _buildGapAnalysis(_Intelligence intel, ThemeData theme) {
    final isCritical = intel.gapPercent > 10;
    final color = isCritical ? Colors.red : Colors.green;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        border: Border.all(color: color.withOpacity(0.3), width: 2),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.arrowDownRight, color: color, size: 24),
              const SizedBox(width: 8),
              Text('Lacuna de Produtividade', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color)),
            ],
          ),
          const SizedBox(height: 24),
          const Text('Perda Estimada (Volume)', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
          Text('${intel.gapKg.toStringAsFixed(0)} kg/ha', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900)),
          const SizedBox(height: 16),
          const Text('Faturamento Deixado na Mesa', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
          Text('- R\$ ${intel.gapMoney.toStringAsFixed(0)}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.grey)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(12)),
            child: Text(
              'Você está produzindo ${intel.gapPercent.toStringAsFixed(1)}% abaixo do teto produtivo (potencial genético da cultivar).',
              style: const TextStyle(fontSize: 12),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildCausalAnalysis(_Intelligence intel, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(LucideIcons.zap, color: Colors.orange, size: 24),
            const SizedBox(width: 8),
            const Expanded(child: Text('O que impactou sua produtividade?', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900))),
          ],
        ),
        const SizedBox(height: 4),
        const Text('Diagnóstico Causal Gerado por IA Climática', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, 
            childAspectRatio: 0.8,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12
          ),
          itemCount: intel.causes.length,
          itemBuilder: (ctx, i) {
            final c = intel.causes[i];
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(c['icon'], color: theme.primaryColor, size: 28),
                  const SizedBox(height: 12),
                  Text(c['title'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 8),
                  Expanded(child: Text(c['desc'], style: const TextStyle(fontSize: 10, color: Colors.grey))),
                ],
              ),
            );
          },
        )
      ],
    );
  }

  Widget _buildYieldCurveChart(Map<String, dynamic> data, ThemeData theme) {
    return Container(
      height: 300,
      padding: const EdgeInsets.only(top: 24, right: 24, bottom: 16, left: 16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
      ),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true, 
            drawVerticalLine: false,
            getDrawingHorizontalLine: (val) => FlLine(color: theme.dividerColor.withOpacity(0.1), strokeWidth: 1),
          ),
          titlesData: FlTitlesData(
            show: true,
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 22,
                getTitlesWidget: (val, _) => Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text('S${val.toInt() + 1}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
                ),
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: _getIdealSpots(data['chartPoints']),
              isCurved: true,
              color: Colors.grey.withOpacity(0.5),
              barWidth: 2,
              dashArray: [5, 5],
              dotData: const FlDotData(show: false),
            ),
            LineChartBarData(
              spots: _getRealSpots(data['chartPoints']),
              isCurved: true,
              color: theme.primaryColor,
              barWidth: 4,
              belowBarData: BarAreaData(
                show: true,
                color: theme.primaryColor.withOpacity(0.1),
              ),
              dotData: const FlDotData(show: false),
            ),
          ],
          betweenBarsData: [
            BetweenBarsData(
              fromIndex: 0,
              toIndex: 1,
              color: Colors.red.withOpacity(0.1),
            )
          ]
        ),
      ),
    );
  }

  Widget _buildPhenologyTimeline(Map<String, dynamic> data, ThemeData theme) {
    final phases = data['phases'] as List<dynamic>? ?? [];
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Evolução Fenológica', style: TextStyle(fontWeight: FontWeight.bold)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: theme.primaryColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: Text('Colheita: ${data['harvestDate'] ?? '--'}', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: theme.primaryColor)),
              )
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 100,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  top: 24,
                  left: 20,
                  right: 20,
                  child: Container(height: 2, color: theme.dividerColor.withOpacity(0.2)),
                ),
                ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: phases.length,
                  itemBuilder: (context, index) {
                    final phase = phases[index];
                    final status = phase['status'] ?? 'upcoming';
                    final isCurrent = status == 'current';
                    final isCompleted = status == 'completed';

                    return Container(
                      width: 80,
                      alignment: Alignment.topCenter,
                      child: Column(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            margin: const EdgeInsets.only(top: 4),
                            decoration: BoxDecoration(
                              color: isCompleted ? Colors.green : (isCurrent ? theme.primaryColor : theme.cardColor),
                              shape: BoxShape.circle,
                              border: Border.all(color: isCurrent ? Colors.white : theme.dividerColor.withOpacity(0.2), width: 2),
                              boxShadow: isCurrent ? [BoxShadow(color: theme.primaryColor.withOpacity(0.4), blurRadius: 8, spreadRadius: 2)] : null,
                            ),
                            child: Icon(
                              isCompleted ? LucideIcons.check : LucideIcons.sprout,
                              size: 16,
                              color: isCompleted || isCurrent ? Colors.white : theme.textTheme.bodySmall?.color,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            phase['name'] ?? '',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: isCurrent ? theme.primaryColor : Colors.grey),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildDriversAndActions(_Intelligence intel, ThemeData theme) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Drivers da Safra', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
              const Divider(height: 24),
              ...intel.drivers.map((d) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(d['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: d['positive'] ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(d['impact'], style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: d['positive'] ? Colors.green : Colors.red)),
                    )
                  ],
                ),
              )),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: theme.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: theme.primaryColor.withOpacity(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(LucideIcons.target, color: theme.primaryColor, size: 20),
                  const SizedBox(width: 8),
                  const Text('O que fazer agora', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 16),
              ...intel.actions.map((a) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(LucideIcons.chevronRight, color: theme.primaryColor, size: 16),
                    const SizedBox(width: 8),
                    Expanded(child: Text(a, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                  ],
                ),
              )),
            ],
          ),
        ),
      ],
    );
  }

  List<FlSpot> _getIdealSpots(List<dynamic>? points) {
    if (points == null) return [];
    List<FlSpot> spots = [];
    for (int i = 0; i < points.length; i++) {
      spots.add(FlSpot(i.toDouble(), double.tryParse(points[i]['ideal'].toString()) ?? 0));
    }
    return spots;
  }

  List<FlSpot> _getRealSpots(List<dynamic>? points) {
    if (points == null) return [];
    List<FlSpot> spots = [];
    for (int i = 0; i < points.length; i++) {
      spots.add(FlSpot(i.toDouble(), double.tryParse(points[i]['real'].toString()) ?? 0));
    }
    return spots;
  }
}

class _CropChip extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final String groupValue;
  final Function(String) onChanged;

  const _CropChip({required this.label, required this.value, required this.icon, required this.groupValue, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSelected = value == groupValue;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        avatar: Icon(icon, color: isSelected ? Colors.white : theme.textTheme.bodyMedium?.color, size: 16),
        label: Text(label, style: TextStyle(fontWeight: FontWeight.bold, color: isSelected ? Colors.white : theme.textTheme.bodyMedium?.color)),
        selected: isSelected,
        selectedColor: theme.primaryColor,
        onSelected: (b) { if (b) onChanged(value); },
      ),
    );
  }
}

class _KpiSmall extends StatelessWidget {
  final String label;
  final String value;
  final ThemeData theme;
  final Color? color;

  const _KpiSmall({required this.label, required this.value, required this.theme, this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: theme.textTheme.bodyMedium?.color?.withOpacity(0.6))),
          const SizedBox(height: 4),
          FittedBox(
             fit: BoxFit.scaleDown,
             child: Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: color)),
          )
        ],
      ),
    );
  }
}

class _Intelligence {
  final double gapKg;
  final double gapPercent;
  final double gapMoney;
  final String status;
  final Color statusColor;
  final List<Map<String, dynamic>> causes;
  final List<String> actions;
  final List<Map<String, dynamic>> drivers;

  _Intelligence({
    required this.gapKg,
    required this.gapPercent,
    required this.gapMoney,
    required this.status,
    required this.statusColor,
    required this.causes,
    required this.actions,
    required this.drivers,
  });
}
