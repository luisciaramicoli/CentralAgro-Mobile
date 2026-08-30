import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class PricingScreen extends StatelessWidget {
  const PricingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('NOSSOS PLANOS')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 16),
            Text(
              'Escolha o plano ideal para sua lavoura',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 32),
            _PlanCard(
              title: 'GRATUITO',
              price: 'R\$ 0',
              subtitle: 'Para pequenos produtores que estão começando agora.',
              features: ['Monitoramento básico', 'Acesso ao marketplace de insumos', 'Visualização básica do mapa'],
              buttonText: 'COMEÇAR GRÁTIS',
              theme: theme,
            ),
            const SizedBox(height: 24),
            _PlanCard(
              title: 'ENTERPRISE',
              price: 'Personalizado',
              subtitle: 'Precisa de IA preditiva, detecção de pragas e histórico completo? Entre em contato para mais funções.',
              features: ['Análises de solo ilimitadas', 'Histórico vitalício', 'IA Avançada e Predição', 'Relatórios avançados PDF', 'Suporte prioritário 24/7'],
              buttonText: 'FALAR COM CONSULTOR',
              isPopular: true,
              theme: theme,
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final String title;
  final String price;
  final String subtitle;
  final List<String> features;
  final String buttonText;
  final bool isPopular;
  final ThemeData theme;

  const _PlanCard({
    required this.title,
    required this.price,
    required this.subtitle,
    required this.features,
    required this.buttonText,
    this.isPopular = false,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(40),
        border: Border.all(
          color: isPopular ? theme.primaryColor : theme.dividerColor.withOpacity(0.1),
          width: isPopular ? 2 : 1,
        ),
        boxShadow: isPopular ? [BoxShadow(color: theme.primaryColor.withOpacity(0.1), blurRadius: 30, offset: const Offset(0, 10))] : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isPopular)
            Center(
              child: Container(
                margin: const EdgeInsets.only(bottom: 24),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(color: theme.primaryColor, borderRadius: BorderRadius.circular(20)),
                child: const Text('RECOMENDADO', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
              ),
            ),
          Center(
            child: Text(title, style: TextStyle(color: theme.textTheme.bodyLarge?.color, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: -0.5)),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(subtitle, textAlign: TextAlign.center, style: TextStyle(color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7), fontSize: 13, fontWeight: FontWeight.w600)),
          ),
          const SizedBox(height: 24),
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(price, style: TextStyle(color: theme.primaryColor, fontSize: 36, fontWeight: FontWeight.w900, letterSpacing: -1)),
              ],
            ),
          ),
          const SizedBox(height: 32),
          ...features.map((f) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 2),
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: isPopular ? theme.primaryColor.withOpacity(0.2) : Colors.grey.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(LucideIcons.check, size: 14, color: isPopular ? theme.primaryColor : Colors.grey),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(f, style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontWeight: FontWeight.bold))),
              ],
            ),
          )),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () {
                // Se for Enterprise, o ideal é abrir o e-mail ou WhatsApp
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isPopular ? theme.primaryColor : theme.cardTheme.color,
              foregroundColor: isPopular ? Colors.white : theme.textTheme.bodyLarge?.color,
              minimumSize: const Size(double.infinity, 56),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: isPopular ? BorderSide.none : BorderSide(color: theme.dividerColor.withOpacity(0.2)),
              ),
              elevation: isPopular ? 4 : 0,
            ),
            child: Text(buttonText, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 1)),
          ),
        ],
      ),
    );
  }
}
