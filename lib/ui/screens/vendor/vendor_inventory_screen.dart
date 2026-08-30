import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class VendorInventoryScreen extends StatelessWidget {
  const VendorInventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('ESTOQUE & LOGÍSTICA')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _InventoryCard(title: 'Esgotados', value: '2', color: Colors.red, icon: LucideIcons.packageX),
          const SizedBox(height: 16),
          _InventoryCard(title: 'Estoque Baixo', value: '5', color: Colors.orange, icon: LucideIcons.alertTriangle),
          const SizedBox(height: 16),
          _InventoryCard(title: 'Saudável', value: '42', color: Colors.green, icon: LucideIcons.checkCircle2),
        ],
      ),
    );
  }
}

class _InventoryCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  final IconData icon;

  const _InventoryCard({required this.title, required this.value, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(width: 16),
              Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: color)),
            ],
          ),
          Text(value, style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: color)),
        ],
      ),
    );
  }
}
