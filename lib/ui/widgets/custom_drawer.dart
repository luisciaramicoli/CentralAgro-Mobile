import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../logic/providers/auth_provider.dart';

class CustomDrawer extends StatelessWidget {
  const CustomDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;
    final isCompany = user?.role?.toLowerCase() == 'company';

    return Drawer(
      backgroundColor: theme.scaffoldBackgroundColor,
      child: Column(
        children: [
          _buildHeader(context, theme, user),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(top: 8, bottom: 24),
              children: [
                _SectionTitle(title: 'PRINCIPAL'),
                if (!isCompany) ...[
                  _DrawerItem(icon: LucideIcons.layoutDashboard, label: 'Dashboard', onTap: () => Navigator.pop(context)),
                  _DrawerItem(icon: LucideIcons.bell, label: 'Notificações', onTap: () => context.push('/notifications')),
                ] else ...[
                  _DrawerItem(icon: LucideIcons.building, label: 'Painel da Empresa', onTap: () => Navigator.pop(context)),
                  _DrawerItem(icon: LucideIcons.list, label: 'Meu Catálogo', onTap: () => context.push('/vendor-catalog')),
                  _DrawerItem(icon: LucideIcons.shoppingCart, label: 'Pedidos', onTap: () => context.push('/vendor-orders')),
                ],

                const Divider(height: 32),

                if (!isCompany) ...[
                  _SectionTitle(title: 'INTELIGÊNCIA AGRONÔMICA'),
                  _DrawerItem(icon: LucideIcons.testTube, label: 'Análise de Solo', onTap: () => context.push('/soil-analysis')),
                  _DrawerItem(icon: LucideIcons.flame, label: 'Detecção de Fogo', onTap: () => context.push('/fire-detection')),
                  _DrawerItem(icon: LucideIcons.bug, label: 'Previsão de Pragas', onTap: () => context.push('/pest-prediction')),
                  _DrawerItem(icon: LucideIcons.lineChart, label: 'Análise Histórica', onTap: () => context.push('/historical-analysis')),
                  _DrawerItem(icon: LucideIcons.target, label: 'Projeção de Safra', onTap: () => context.push('/productivity-prediction')),
                  _DrawerItem(icon: LucideIcons.activity, label: 'Gráficos de Vigor', onTap: () => context.push('/productivity-charts')),
                  _DrawerItem(icon: LucideIcons.fileText, label: 'Relatórios', onTap: () => context.push('/reports')),
                  const Divider(height: 32),
                ],

                if (isCompany) ...[
                  _SectionTitle(title: 'MARKETING E VENDAS'),
                  _DrawerItem(icon: LucideIcons.users, label: 'Clientes (CRM)', onTap: () => context.push('/vendor-crm')),
                  _DrawerItem(icon: LucideIcons.megaphone, label: 'Patrocinar Produtos', onTap: () => context.push('/vendor-sponsor')),
                  _DrawerItem(icon: LucideIcons.tag, label: 'Cupons de Desconto', onTap: () => context.push('/vendor-coupons')),
                  _DrawerItem(icon: LucideIcons.wallet, label: 'Carteira Financeira', onTap: () => context.push('/vendor-wallet')),
                  const Divider(height: 32),
                ],

                if (!isCompany) ...[
                  _SectionTitle(title: 'ECOSSISTEMA'),
                  _DrawerItem(icon: LucideIcons.shoppingBag, label: 'Marketplace', onTap: () => context.push('/marketplace')),
                  _DrawerItem(icon: LucideIcons.tractor, label: 'Catálogo de Máquinas', onTap: () => context.push('/catalogo')),
                  _DrawerItem(icon: LucideIcons.shoppingCart, label: 'Meus Pedidos', onTap: () => context.push('/my-orders')),
                  const Divider(height: 32),
                ],

                _SectionTitle(title: 'CONTA E SUPORTE'),
                _DrawerItem(
                    icon: LucideIcons.user, 
                    label: isCompany ? 'Perfil da Loja' : 'Meu Perfil', 
                    onTap: () => context.push(isCompany ? '/vendor-settings' : '/profile')),
                _DrawerItem(
                    icon: LucideIcons.lifeBuoy, 
                    label: isCompany ? 'Ajuda para Parceiros' : 'Ajuda e Suporte', 
                    onTap: () => context.push(isCompany ? '/vendor-support' : '/support')),
                
                const SizedBox(height: 16),
              ],
            ),
          ),
          _buildFooter(context, authProvider),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ThemeData theme, user) {
    return Container(
      padding: const EdgeInsets.only(top: 60, bottom: 24, left: 24, right: 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [theme.primaryColor, theme.primaryColor.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(theme.brightness == Brightness.dark ? 0.6 : 0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: CircleAvatar(
              radius: 30,
              backgroundColor: Colors.white,
              backgroundImage: user?.avatar != null ? NetworkImage(user!.avatar!) : const AssetImage('assets/images/logo.png') as ImageProvider,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.nome ?? 'CentralAgro',
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    user?.email ?? 'app@centralagro.com',
                    style: const TextStyle(color: Colors.white, fontSize: 11),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context, AuthProvider authProvider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -2))],
      ),
      child: SafeArea(
        top: false,
        child: InkWell(
          onTap: () {
            authProvider.logout();
            context.go('/login');
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(LucideIcons.logOut, color: Colors.red, size: 20),
                SizedBox(width: 8),
                Text('Sair da Conta', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 24, bottom: 8, top: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
          color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.5),
        ),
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
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: Icon(icon, size: 22, color: theme.brightness == Brightness.dark ? theme.primaryColor.withOpacity(0.8) : theme.primaryColor),
        title: Text(label, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: theme.textTheme.bodyLarge?.color)),
        hoverColor: theme.primaryColor.withOpacity(0.1),
        onTap: onTap,
      ),
    );
  }
}
