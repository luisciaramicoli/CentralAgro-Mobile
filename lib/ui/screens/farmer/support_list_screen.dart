import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';

class SupportListScreen extends StatelessWidget {
  const SupportListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    // Stub data for now, since provider doesn't exist yet
    final tickets = [
      {'id': 'TKT-1001', 'title': 'Dúvida sobre sensor de umidade', 'status': 'Aberto', 'date': '24/05/2026'},
      {'id': 'TKT-0982', 'title': 'Problema no pagamento', 'status': 'Fechado', 'date': '10/05/2026'},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('SUPORTE E AJUDA'),
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () => context.pop(),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/support/create'),
        backgroundColor: theme.primaryColor,
        child: const Icon(LucideIcons.plus, color: Colors.white),
      ),
      body: tickets.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(LucideIcons.lifeBuoy, size: 64, color: theme.primaryColor.withOpacity(0.2)),
                  const SizedBox(height: 16),
                  const Text('Nenhum chamado aberto.', style: TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: tickets.length,
              itemBuilder: (context, index) {
                final ticket = tickets[index];
                final isOpen = ticket['status'] == 'Aberto';
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: Icon(
                      LucideIcons.ticket,
                      color: isOpen ? theme.primaryColor : Colors.grey,
                    ),
                    title: Text(ticket['title']!),
                    subtitle: Text('${ticket['id']} • ${ticket['date']}'),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isOpen ? theme.primaryColor.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        ticket['status']!,
                        style: TextStyle(
                          fontSize: 12,
                          color: isOpen ? theme.primaryColor : Colors.grey,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    onTap: () => context.push('/support/ticket/${ticket['id']}'),
                  ),
                );
              },
            ),
    );
  }
}
