import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../logic/providers/auth_provider.dart';
import '../widgets/kpi_card.dart';
import '../widgets/agro_map.dart';
import '../widgets/analysis_control_panel.dart';
import '../../logic/providers/analysis_provider.dart';
import '../widgets/custom_drawer.dart';
import '../widgets/asset_manager.dart';
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final analysisProvider = context.watch<AnalysisProvider>();
    final user = authProvider.user;
    final theme = Theme.of(context);

    // Dynamic data from provider
    final hasData = analysisProvider.csvData != null;
    final ndvi = hasData ? analysisProvider.currentNdvi.toStringAsFixed(3) : '--';
    final rain = hasData ? analysisProvider.currentRain.toStringAsFixed(1) : '--';
    final soil = hasData ? analysisProvider.currentSoilMoist.toStringAsFixed(1) : '--';

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Olá, ${user?.nome ?? 'Produtor'}',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            Text(
              'Monitoramento em tempo real',
              style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.6)),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => context.push('/notifications'),
            icon: const Icon(LucideIcons.bell),
          ),
          IconButton(
            onPressed: () => context.push('/cart'),
            icon: const Icon(LucideIcons.shoppingCart),
          ),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: theme.primaryColor.withOpacity(0.1),
              backgroundImage: user?.avatar != null ? NetworkImage(user!.avatar!) : null,
              child: user?.avatar == null ? Icon(LucideIcons.user, size: 20, color: theme.primaryColor) : null,
            ),
          ),
        ],
      ),
      drawer: const CustomDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // KPI Horizontal List
            SizedBox(
              height: 140,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                children: [
                  KpiCard(
                    title: 'VIGOR FOLIAR (NDVI)',
                    value: ndvi,
                    unit: 'idx',
                    trend: hasData ? 2.5 : null,
                    icon: LucideIcons.activity,
                    color: Colors.green,
                    description: 'Saúde da vegetação',
                  ),
                  const SizedBox(width: 16),
                  KpiCard(
                    title: 'PRECIPITAÇÃO',
                    value: rain,
                    unit: 'mm',
                    trend: hasData ? -5.2 : null,
                    icon: LucideIcons.cloudRain,
                    color: Colors.blue,
                    description: 'Volume total de chuva',
                  ),
                  const SizedBox(width: 16),
                  KpiCard(
                    title: 'UMIDADE DO SOLO',
                    value: soil,
                    unit: '%',
                    trend: hasData ? 1.2 : null,
                    icon: LucideIcons.droplets,
                    color: Colors.cyan,
                    description: 'Água disponível',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Analysis Controls
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: AnalysisControlPanel(),
            ),

            const SizedBox(height: 32),

            // Map Placeholder
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'MAPA DE MONITORAMENTO',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1),
                  ),
                  const SizedBox(height: 16),
                  const SizedBox(
                    height: 350,
                    width: double.infinity,
                    child: AgroMap(),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            const AssetManager(),
            
            const SizedBox(height: 32),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        selectedItemColor: theme.primaryColor,
        unselectedItemColor: theme.textTheme.bodySmall?.color,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(LucideIcons.layoutDashboard), label: 'Início'),
          BottomNavigationBarItem(icon: Icon(LucideIcons.shoppingBag), label: 'Loja'),
          BottomNavigationBarItem(icon: Icon(LucideIcons.messageSquare), label: 'Chat'),
          BottomNavigationBarItem(icon: Icon(LucideIcons.user), label: 'Perfil'),
        ],
        onTap: (index) {
          if (index == 1) context.push('/marketplace');
          if (index == 2) context.push('/chat');
          if (index == 3) context.push('/profile');
        },
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _DrawerItem({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, size: 22),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
      onTap: onTap,
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickAction({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.cardTheme.color,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
              ),
              child: Icon(icon, color: theme.primaryColor),
            ),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
