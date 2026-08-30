import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';

class VendorOverviewScreen extends StatelessWidget {
  const VendorOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('PORTAL DO PARCEIRO')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _VendorKpi(label: 'Vendas no Mês', value: 'R\$ 12.450', theme: theme),
            const SizedBox(height: 24),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              children: [
                _VendorTool(icon: LucideIcons.shoppingBag, label: 'Produtos', onTap: () => context.push('/vendor-catalog')),
                _VendorTool(icon: LucideIcons.listChecks, label: 'Pedidos', onTap: () => context.push('/vendor-orders')),
                _VendorTool(icon: LucideIcons.wallet, label: 'Carteira', onTap: () => context.push('/vendor-wallet')),
                _VendorTool(icon: LucideIcons.users, label: 'CRM Clientes', onTap: () => context.push('/vendor-crm')),
                _VendorTool(icon: LucideIcons.mail, label: 'Marketing', onTap: () => context.push('/vendor-marketing')),
                _VendorTool(icon: LucideIcons.boxes, label: 'Estoque', onTap: () => context.push('/vendor-inventory')),
                _VendorTool(icon: LucideIcons.calendar, label: 'Agenda', onTap: () => context.push('/vendor-calendar')),
                _VendorTool(icon: LucideIcons.layoutPanelTop, label: 'Vitrine', onTap: () => context.push('/vendor-storefront')),
                _VendorTool(icon: LucideIcons.helpCircle, label: 'Suporte', onTap: () => context.push('/vendor-support')),
                _VendorTool(icon: LucideIcons.settings, label: 'Ajustes', onTap: () => context.push('/settings')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _VendorKpi extends StatelessWidget {
  final String label;
  final String value;
  final ThemeData theme;

  const _VendorKpi({required this.label, required this.value, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.primaryColor.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: theme.primaryColor)),
        ],
      ),
    );
  }
}

class _VendorTool extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _VendorTool({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: theme.primaryColor, size: 32),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
