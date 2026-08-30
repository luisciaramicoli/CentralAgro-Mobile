import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';

class PdfGeneratorService {
  static Future<void> generateAndShareAuditoria({
    required String userName,
    required double deltaT,
    required double windSpeed,
    required double hydricBalance,
    required List<Map<String, dynamic>> insights,
    required List<String> actions,
    required List<Map<String, dynamic>> recentData,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // Cabeçalho
            pw.Text('Auditoria Estratégica - CentralAgro', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.black)),
            pw.SizedBox(height: 8),
            pw.Text('Produtor: $userName', style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
            pw.Text('Data de Geração: ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}', style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
            pw.SizedBox(height: 24),

            // Resumo Executivo
            pw.Text('1. Resumo Executivo', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: PdfColors.black)),
            pw.SizedBox(height: 8),
            pw.Text('Delta T Atual: ${deltaT.toStringAsFixed(1)} °C', style: const pw.TextStyle(fontSize: 12)),
            pw.Text('Velocidade do Vento: ${windSpeed.toStringAsFixed(1)} km/h', style: const pw.TextStyle(fontSize: 12)),
            pw.Text('Balanço Hídrico (7 dias): ${hydricBalance.toStringAsFixed(1)} mm', style: const pw.TextStyle(fontSize: 12)),
            pw.SizedBox(height: 24),

            // Insights
            pw.Text('2. Insights Técnicos', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: PdfColors.black)),
            pw.SizedBox(height: 8),
            if (insights.isEmpty)
              pw.Text('Nenhum insight crítico no momento.', style: const pw.TextStyle(fontSize: 12))
            else
              ...insights.map((insight) => pw.Padding(
                    padding: const pw.EdgeInsets.only(bottom: 6),
                    child: pw.Text('- ${insight['text']}', style: const pw.TextStyle(fontSize: 12)),
                  )),
            pw.SizedBox(height: 24),

            // Ações Recomendadas
            pw.Text('3. Ações Recomendadas', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: PdfColors.black)),
            pw.SizedBox(height: 8),
            if (actions.isEmpty)
              pw.Text('- Nenhuma ação necessária.', style: const pw.TextStyle(fontSize: 12))
            else
              ...actions.map((action) => pw.Padding(
                    padding: const pw.EdgeInsets.only(bottom: 6),
                    child: pw.Text('- $action', style: const pw.TextStyle(fontSize: 12)),
                  )),
            pw.SizedBox(height: 32),

            // Tabela
            pw.Text('4. Tabela de Dados (Últimos 14 dias)', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: PdfColors.black)),
            pw.SizedBox(height: 12),
            pw.TableHelper.fromTextArray(
              headers: ['Data', 'Temp. (°C)', 'Chuva (mm)', 'NDVI'],
              data: recentData.map((d) {
                final date = d['originalDate'] != null ? DateFormat('dd/MM').format(DateTime.parse(d['originalDate'].toString())) : '--';
                final temp = double.tryParse(d['temp_max_C']?.toString() ?? d['temp_media_C']?.toString() ?? '0') ?? 0;
                final rain = double.tryParse(d['precipitacao_era5_mm']?.toString() ?? '0') ?? 0;
                final ndvi = double.tryParse(d['ndvi']?.toString() ?? '0') ?? 0;

                return [
                  date,
                  temp.toStringAsFixed(1),
                  rain.toStringAsFixed(1),
                  ndvi.toStringAsFixed(3),
                ];
              }).toList(),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.green700),
              cellStyle: const pw.TextStyle(fontSize: 10),
              rowDecoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300))),
            ),
          ];
        },
      ),
    );

    final Uint8List bytes = await pdf.save();

    await Printing.sharePdf(
      bytes: bytes,
      filename: 'Auditoria_Estrategica_CentralAgro.pdf',
    );
  }
}
