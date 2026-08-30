import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../logic/providers/analysis_provider.dart';
import '../../core/constants/variables.dart';

class AnalysisControlPanel extends StatefulWidget {
  const AnalysisControlPanel({super.key});

  @override
  State<AnalysisControlPanel> createState() => _AnalysisControlPanelState();
}

class _AnalysisControlPanelState extends State<AnalysisControlPanel> {
  bool _isOpen = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final analysisProvider = context.watch<AnalysisProvider>();
    final activeCount = analysisProvider.selectedVariables.values.where((v) => v).length;

    return Container(
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20),
        ],
      ),
      child: Column(
        children: [
          // Header
          GestureDetector(
            onTap: () => setState(() => _isOpen = !_isOpen),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _isOpen ? theme.primaryColor : theme.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      LucideIcons.slidersHorizontal,
                      color: _isOpen ? Colors.white : theme.primaryColor,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'PARÂMETROS DE INTELIGÊNCIA',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                        ),
                        Text(
                          '$activeCount Sensores Ativos | Janela de ${analysisProvider.timeRange}Y',
                          style: TextStyle(fontSize: 9, color: theme.textTheme.bodySmall?.color, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _isOpen ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                    color: _isOpen ? theme.primaryColor : Colors.grey,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),

          // Content
          if (_isOpen)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: theme.dividerColor.withOpacity(0.1))),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Time Range
                  Text('PERÍODO DE ANÁLISE', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: theme.textTheme.bodyMedium?.color?.withOpacity(0.6))),
                  const SizedBox(height: 12),
                  Row(
                    children: [1, 2, 5, 10].map((y) {
                      final isSelected = analysisProvider.timeRange == y;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: GestureDetector(
                            onTap: () => analysisProvider.setTimeRange(y),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: isSelected ? theme.primaryColor : theme.cardTheme.color,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: isSelected ? theme.primaryColor : theme.dividerColor.withOpacity(0.1)),
                              ),
                              child: Center(
                                child: Text(
                                  '${y}Y',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                    color: isSelected ? Colors.white : null,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 24),

                  // Variables Grid
                  Text('MATRIZ DE SENSORES', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: theme.textTheme.bodyMedium?.color?.withOpacity(0.6))),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 3.5,
                    ),
                    itemCount: climateVariables.length,
                    itemBuilder: (context, index) {
                      final v = climateVariables[index];
                      final isSelected = analysisProvider.selectedVariables[v.key] ?? false;
                      return GestureDetector(
                        onTap: () => analysisProvider.toggleVariable(v.key),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: isSelected ? theme.primaryColor.withOpacity(0.05) : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: isSelected ? theme.primaryColor : theme.dividerColor.withOpacity(0.1)),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                isSelected ? LucideIcons.checkCircle2 : LucideIcons.circle,
                                size: 12,
                                color: isSelected ? theme.primaryColor : Colors.grey,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  v.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    color: isSelected ? theme.primaryColor : null,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 24),

                  // Footer Actions
                  ElevatedButton.icon(
                    onPressed: () {
                      analysisProvider.performGeeAnalysis();
                      setState(() => _isOpen = false);
                    },
                    icon: const Icon(LucideIcons.play, size: 16),
                    label: const Text('APLICAR E ANALISAR', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 10)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.primaryColor,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
