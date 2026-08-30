import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';

class VendorSettingsScreen extends StatelessWidget {
  const VendorSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('CONFIGURAÇÕES DA LOJA'),
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Geral', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(LucideIcons.store),
            title: const Text('Perfil da Loja'),
            subtitle: const Text('Nome, logo, descrição e CNPJ'),
            trailing: const Icon(LucideIcons.chevronRight),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(LucideIcons.truck),
            title: const Text('Frete e Logística'),
            subtitle: const Text('Opções de entrega e prazos'),
            trailing: const Icon(LucideIcons.chevronRight),
            onTap: () {},
          ),
          const Divider(height: 32),
          const Text('Avançado', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(LucideIcons.bell),
            title: const Text('Notificações de Venda'),
            trailing: Switch(value: true, onChanged: (v) {}, activeColor: theme.primaryColor),
          ),
          ListTile(
            leading: const Icon(LucideIcons.shieldCheck),
            title: const Text('Termos e Políticas'),
            trailing: const Icon(LucideIcons.chevronRight),
            onTap: () {},
          ),
        ],
      ),
    );
  }
}
