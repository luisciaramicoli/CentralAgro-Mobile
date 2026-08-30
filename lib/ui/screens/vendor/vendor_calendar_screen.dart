import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class VendorCalendarScreen extends StatelessWidget {
  const VendorCalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('AGENDA DE SERVIÇOS')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text('JULHO 2026', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, letterSpacing: 2)),
            const SizedBox(height: 24),
            // Simple Grid Mock
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, mainAxisSpacing: 8, crossAxisSpacing: 8),
              itemCount: 31,
              itemBuilder: (context, index) {
                final hasEvent = index == 14 || index == 22;
                return Container(
                  decoration: BoxDecoration(
                    color: hasEvent ? theme.primaryColor : theme.cardTheme.color,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
                  ),
                  child: Center(
                    child: Text('${index + 1}', style: TextStyle(color: hasEvent ? Colors.white : null, fontWeight: hasEvent ? FontWeight.bold : null)),
                  ),
                );
              },
            ),
            const SizedBox(height: 32),
            const _EventItem(title: 'Consultoria: Fazenda Sol', time: '14:00'),
            const _EventItem(title: 'Entrega: Trator 6115J', time: '16:30'),
          ],
        ),
      ),
    );
  }
}

class _EventItem extends StatelessWidget {
  final String title;
  final String time;

  const _EventItem({required this.title, required this.time});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: const Icon(LucideIcons.clock, size: 16),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      subtitle: Text('Agendado para às $time'),
      trailing: const Icon(LucideIcons.chevronRight, size: 14),
    );
  }
}
