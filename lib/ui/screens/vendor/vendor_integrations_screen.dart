import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class VendorIntegrationsScreen extends StatelessWidget {
  const VendorIntegrationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('HUB DE INTEGRAÇÕES')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: const [
          _IntegrationTile(name: 'ERP Totvs', status: 'Conectado', icon: LucideIcons.layers),
          _IntegrationTile(name: 'Google Analytics', status: 'Desconectado', icon: LucideIcons.barChart3),
          _IntegrationTile(name: 'WhatsApp Business', status: 'Conectado', icon: LucideIcons.messageCircle),
        ],
      ),
    );
  }
}

class _IntegrationTile extends StatelessWidget {
  final String name;
  final String status;
  final IconData icon;

  const _IntegrationTile({required this.name, required this.status, required this.icon});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isConnected = status == 'Conectado';

    return ListTile(
      leading: Icon(icon),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(status, style: TextStyle(color: isConnected ? Colors.green : Colors.grey)),
      trailing: Switch(value: isConnected, onChanged: (val) {}),
    );
  }
}
