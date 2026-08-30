import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';

class MyAreasScreen extends StatelessWidget {
  const MyAreasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(LucideIcons.arrowLeft),
        ),
        title: const Text('MINHAS ÁREAS'),
        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Adicionar nova área em breve!')));
            },
            icon: const Icon(LucideIcons.plusCircle),
          )
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildAreaCard(context, theme, 'Fazenda Boa Vista', 'Soja, Milho', '120 hectares', true),
          _buildAreaCard(context, theme, 'Sítio Santa Rita', 'Café', '45 hectares', false),
        ],
      ),
    );
  }

  Widget _buildAreaCard(BuildContext context, ThemeData theme, String title, String cultures, String size, bool isPrimary) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: isPrimary ? theme.primaryColor : theme.dividerColor.withOpacity(0.1), width: isPrimary ? 2 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(LucideIcons.map, color: theme.primaryColor, size: 24),
                      const SizedBox(width: 12),
                      Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ],
                  ),
                  if (isPrimary)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: theme.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('PRINCIPAL', style: TextStyle(color: theme.primaryColor, fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(LucideIcons.leaf, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text(cultures, style: const TextStyle(color: Colors.grey)),
                  const SizedBox(width: 16),
                  const Icon(LucideIcons.expand, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text(size, style: const TextStyle(color: Colors.grey)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
