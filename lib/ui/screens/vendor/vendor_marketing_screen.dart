import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class VendorMarketingScreen extends StatelessWidget {
  const VendorMarketingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('CAMPANHAS (CRM)')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('SEGMENTO ALVO', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: theme.cardTheme.color,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: 'all',
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(value: 'all', child: Text('Todos os Clientes')),
                    DropdownMenuItem(value: 'new', child: Text('Novos Clientes')),
                  ],
                  onChanged: (val) {},
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text('ASSUNTO', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
            const SizedBox(height: 8),
            const TextField(decoration: InputDecoration(hintText: 'Ex: Oferta Especial!')),
            const SizedBox(height: 24),
            const Text('MENSAGEM', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
            const SizedBox(height: 8),
            const TextField(maxLines: 5, decoration: InputDecoration(hintText: 'Escreva sua mensagem aqui...')),
            const SizedBox(height: 40),
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(LucideIcons.send, size: 20),
              label: const Text('DISPARAR CAMPANHA', style: TextStyle(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.primaryColor,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
