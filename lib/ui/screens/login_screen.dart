import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../logic/providers/auth_provider.dart';

import '../../core/utils/toast_helper.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _showPassword = false;
  bool _rememberMe = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      AppToast.error(context, 'Por favor, preencha todos os campos.');
      return;
    }

    final success = await context.read<AuthProvider>().login(email, password);
    if (success && mounted) {
      AppToast.success(context, 'Acesso autorizado. Bem-vindo!');
      context.go('/dashboard');
    } else if (mounted) {
      AppToast.error(context, 'Falha no login. Verifique suas credenciais.');
    }
  }

  Future<void> _handleGoogleLogin() async {
    // This is a stub for the Google Sign In flow
    // In a real app, you would use google_sign_in package here
    final success = await context.read<AuthProvider>().googleLogin('mock_token');
    if (success && mounted) {
      AppToast.success(context, 'Autenticação via Google realizada.');
      context.go('/dashboard');
    } else if (mounted) {
      AppToast.error(context, 'Falha na autenticação com Google.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              Row(
                children: [
                  Image.network(
                    'https://www.central-llm.com/logo4.png',
                    height: 40,
                    errorBuilder: (context, error, stackTrace) => const Icon(LucideIcons.leaf, color: Colors.green),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'CENTRALAGRO',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Text(
                'Bem-vindo de volta.',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Acesse sua conta para gerenciar suas análises geoespaciais e otimizar sua safra.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 40),

              // Social Login Button (Stub)
              OutlinedButton.icon(
                onPressed: _handleGoogleLogin,
                icon: const Icon(LucideIcons.globe, size: 20),
                label: const Text('Entrar com Google'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),

              const SizedBox(height: 24),
              const Row(
                children: [
                  Expanded(child: Divider()),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text('OU', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                  Expanded(child: Divider()),
                ],
              ),
              const SizedBox(height: 24),

              // Form
              Text(
                'E-MAIL CORPORATIVO',
                style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  hintText: 'seu@email.com',
                  prefixIcon: Icon(LucideIcons.mail, size: 20),
                ),
              ),
              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'SENHA',
                    style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w900),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: const Text('Esqueceu?', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
              TextField(
                controller: _passwordController,
                obscureText: !_showPassword,
                decoration: InputDecoration(
                  hintText: '••••••••',
                  prefixIcon: const Icon(LucideIcons.lock, size: 20),
                  suffixIcon: IconButton(
                    onPressed: () => setState(() => _showPassword = !_showPassword),
                    icon: Icon(_showPassword ? LucideIcons.eyeOff : LucideIcons.eye, size: 20),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Checkbox(
                    value: _rememberMe,
                    onChanged: (val) => setState(() => _rememberMe = val ?? false),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  ),
                  const Text('Mantenha-me conectado', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),

              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: authProvider.isLoading ? null : _handleLogin,
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.primaryColor,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: authProvider.isLoading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('ENTRAR NA PLATAFORMA', style: TextStyle(fontWeight: FontWeight.w900)),
                          SizedBox(width: 8),
                          Icon(LucideIcons.shieldCheck, size: 18),
                        ],
                      ),
              ),

              const SizedBox(height: 32),
              Center(
                child: GestureDetector(
                  onTap: () => context.push('/signup'),
                  child: RichText(
                    text: TextSpan(
                      text: 'Novo por aqui? ',
                      style: theme.textTheme.bodyMedium,
                      children: [
                        TextSpan(
                          text: 'Criar conta',
                          style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
