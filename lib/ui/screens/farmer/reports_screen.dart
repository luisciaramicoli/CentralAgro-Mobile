import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../logic/providers/analysis_provider.dart';
import '../../../logic/providers/auth_provider.dart';
import '../../../core/utils/pdf_generator_service.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  bool _isExporting = false;

  Future<void> _exportPdf() async {
    setState(() => _isExporting = true);
    try {
      final analysisProvider = context.read<AnalysisProvider>();
      final authProvider = context.read<AuthProvider>();
      final userName = authProvider.user?.nome ?? 'CentralAgro User';
      
      final csvData = analysisProvider.parsedCsvData;
      if (csvData.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nenhum dado climático disponível. Carregue os dados do talhão primeiro.')));
        }
        setState(() => _isExporting = false);
        return;
      }

      // Simple mock calculations to mimic the React dashboard for the PDF
      final recentData = csvData.length > 14 ? csvData.sublist(csvData.length - 14) : csvData;
      final current = recentData.last;
      
      final t = double.tryParse(current['temp_max_C']?.toString() ?? current['temp_media_C']?.toString() ?? '0') ?? 0;
      final rh = double.tryParse(current['umidade_relativa_percent']?.toString() ?? '65') ?? 65;
      final wind = double.tryParse(current['vento_medio_ms']?.toString() ?? '0') ?? 0;
      
      // Delta T = Temp - WetBulbTemp (simplified formula for approximation)
      final deltaT = t - (t * (rh / 100)); // Highly simplified, just for the PDF layout logic
      
      final last7Days = recentData.length > 7 ? recentData.sublist(recentData.length - 7) : recentData;
      final sumRain = last7Days.fold(0.0, (acc, d) => acc + (double.tryParse(d['precipitacao_era5_mm']?.toString() ?? '0') ?? 0));
      // Fake ET for balance
      final sumET = last7Days.fold(0.0, (acc, d) => acc + 4.0); 
      final hydricBalance = sumRain - sumET;

      List<Map<String, dynamic>> insights = [];
      List<String> actions = [];

      if (hydricBalance < -10) {
        insights.add({'text': 'Déficit hídrico detectado nos últimos 7 dias.'});
        actions.add('Avaliar necessidade imediata de irrigação suplementar.');
      }
      if (deltaT > 8) {
        insights.add({'text': 'Delta T elevado. Evaporação acelerada.'});
        actions.add('Adicionar adjuvantes anti-evaporantes na calda de pulverização.');
      }
      if (insights.isEmpty) {
        insights.add({'text': 'Vegetação e clima estáveis.'});
        actions.add('Manter o planejamento de safra atual.');
      }

      await PdfGeneratorService.generateAndShareAuditoria(
        userName: userName,
        deltaT: deltaT,
        windSpeed: wind * 3.6, // ms to km/h
        hydricBalance: hydricBalance,
        insights: insights,
        actions: actions,
        recentData: recentData,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Relatório PDF gerado com sucesso!')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro ao gerar PDF: $e')));
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('CENTRAL DE LAUDOS'),
        actions: [
          if (_isExporting)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else
            IconButton(onPressed: _exportPdf, icon: const Icon(LucideIcons.download)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _ReportCard(
            title: 'Auditoria Estratégica',
            subtitle: 'Resumo executivo de campo',
            icon: LucideIcons.fileText,
            onTap: _exportPdf,
          ),
          _ReportCard(
            title: 'Mapa de Incêndios',
            subtitle: 'Análise geoespacial mensal',
            icon: LucideIcons.flame,
            onTap: _exportPdf,
          ),
          _ReportCard(
            title: 'Rendimento de Safra',
            subtitle: 'Projeção vs Realizado',
            icon: LucideIcons.target,
            onTap: _exportPdf,
          ),
        ],
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _ReportCard({required this.title, required this.subtitle, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: theme.primaryColor.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: theme.primaryColor, size: 24),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(LucideIcons.chevronRight, size: 16),
        onTap: onTap,
      ),
    );
  }
}
