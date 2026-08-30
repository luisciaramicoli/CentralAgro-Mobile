import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../logic/providers/auth_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('MEU PERFIL')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundImage: user?.avatar != null ? NetworkImage(user!.avatar!) : null,
                    child: user?.avatar == null ? const Icon(LucideIcons.user, size: 50) : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(color: theme.primaryColor, shape: BoxShape.circle),
                      child: const Icon(LucideIcons.camera, color: Colors.white, size: 16),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(user?.nome ?? 'Produtor', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text(user?.email ?? '', style: TextStyle(color: theme.textTheme.bodySmall?.color)),
            const SizedBox(height: 32),
            _ProfileItem(icon: LucideIcons.user, label: 'Dados Pessoais', onTap: () => context.push('/personal-data')),
            _ProfileItem(icon: LucideIcons.map, label: 'Minhas Áreas', onTap: () => context.push('/my-areas')),
            _ProfileItem(icon: LucideIcons.shoppingBag, label: 'Meus Pedidos', onTap: () => context.push('/my-orders')),
            _ProfileItem(icon: LucideIcons.settings, label: 'Configurações', onTap: () => context.push('/settings')),
            const SizedBox(height: 32),
            ListTile(
              leading: const Icon(LucideIcons.logOut, color: Colors.red),
              title: const Text('Sair da Conta', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
              onTap: () {
                authProvider.logout();
                context.go('/login');
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ProfileItem({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, size: 20),
      title: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
      trailing: const Icon(LucideIcons.chevronRight, size: 16),
      onTap: onTap,
    );
  }
}
