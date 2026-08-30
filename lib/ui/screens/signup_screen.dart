import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../logic/providers/auth_provider.dart';

import '../../../core/utils/toast_helper.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  int _currentStep = 1;
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  String _role = 'customer';
  bool _showPassword = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep == 1) {
      if (_nameController.text.isEmpty || _emailController.text.isEmpty || _phoneController.text.isEmpty) {
        AppToast.error(context, 'Preencha todos os campos');
        return;
      }
      setState(() => _currentStep = 2);
    } else {
      _handleSignup();
    }
  }

  Future<void> _handleSignup() async {
    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.register({
      'nome': _nameController.text,
      'email': _emailController.text,
      'senha': _passwordController.text,
      'telefone': _phoneController.text,
      'role': _role == 'company_user' ? 'company' : 'user',
    });

    if (success && mounted) {
      AppToast.success(context, 'Conta criada! Bem-vindo à CentralAgro.');
      context.go('/login');
    } else if (mounted) {
      AppToast.error(context, 'Falha ao realizar cadastro.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: () => context.pop(), icon: const Icon(LucideIcons.arrowLeft)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 24),
            child: Center(child: Text('Passo $_currentStep/2', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _currentStep == 1 ? 'Comece sua jornada.' : 'Sua segurança.',
              style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            Text(
              _currentStep == 1
                  ? 'Junte-se ao ecossistema de inteligência geoespacial que está transformando o campo.'
                  : 'Configure suas credenciais de acesso para entrar no dashboard.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 40),
            if (_currentStep == 1) ...[
              _BuildField(label: 'NOME COMPLETO', controller: _nameController, icon: LucideIcons.user),
              const SizedBox(height: 20),
              _BuildField(label: 'E-MAIL PROFISSIONAL', controller: _emailController, icon: LucideIcons.mail, type: TextInputType.emailAddress),
              const SizedBox(height: 20),
              _BuildField(label: 'TELEFONE', controller: _phoneController, icon: LucideIcons.phone, type: TextInputType.phone),
            ] else ...[
              _BuildField(
                label: 'SENHA',
                controller: _passwordController,
                icon: LucideIcons.lock,
                isPassword: true,
                obscureText: !_showPassword,
                onTogglePassword: () => setState(() => _showPassword = !_showPassword),
              ),
              const SizedBox(height: 20),
              const Text('PERFIL', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: theme.cardTheme.color,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _role,
                    isExpanded: true,
                    items: const [
                      DropdownMenuItem(value: 'customer', child: Text('Produtor / Agrônomo')),
                      DropdownMenuItem(value: 'company_user', child: Text('Empresa / Cooperativa')),
                    ],
                    onChanged: (val) => setState(() => _role = val!),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 40),
            ElevatedButton.icon(
              onPressed: _nextStep,
              icon: Icon(_currentStep == 1 ? LucideIcons.chevronRight : LucideIcons.checkCircle2, size: 20),
              label: Text(_currentStep == 1 ? 'PRÓXIMO' : 'CONCLUIR', style: const TextStyle(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.primaryColor,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
            if (_currentStep == 2)
              Center(
                child: TextButton(
                  onPressed: () => setState(() => _currentStep = 1),
                  child: const Text('VOLTAR', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BuildField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final IconData icon;
  final TextInputType type;
  final bool isPassword;
  final bool obscureText;
  final VoidCallback? onTogglePassword;

  const _BuildField({
    required this.label,
    required this.controller,
    required this.icon,
    this.type = TextInputType.text,
    this.isPassword = false,
    this.obscureText = false,
    this.onTogglePassword,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: type,
          obscureText: obscureText,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, size: 20),
            suffixIcon: isPassword
                ? IconButton(onPressed: onTogglePassword, icon: Icon(obscureText ? LucideIcons.eyeOff : LucideIcons.eye, size: 20))
                : null,
          ),
        ),
      ],
    );
  }
}
