import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../logic/providers/cart_provider.dart';
import 'package:intl/intl.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _currentStep = 0;
  String _paymentMethod = 'pix';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cartProvider = context.watch<CartProvider>();
    final currencyFormat = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

    return Scaffold(
      appBar: AppBar(title: const Text('CHECKOUT')),
      body: Stepper(
        currentStep: _currentStep,
        onStepContinue: () {
          if (_currentStep < 2) {
            setState(() => _currentStep++);
          } else {
            _handleFinish();
          }
        },
        onStepCancel: () {
          if (_currentStep > 0) {
            setState(() => _currentStep--);
          }
        },
        controlsBuilder: (context, details) {
          return Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: details.onStepContinue,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(_currentStep == 2 ? 'FINALIZAR' : 'PRÓXIMO', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                if (_currentStep > 0) ...[
                  const SizedBox(width: 12),
                  TextButton(onPressed: details.onStepCancel, child: const Text('VOLTAR')),
                ],
              ],
            ),
          );
        },
        steps: [
          Step(
            title: const Text('Endereço', style: TextStyle(fontWeight: FontWeight.bold)),
            content: const Column(
              children: [
                TextField(decoration: InputDecoration(labelText: 'CEP', hintText: '00000-000')),
                SizedBox(height: 12),
                TextField(decoration: InputDecoration(labelText: 'Logradouro')),
              ],
            ),
            isActive: _currentStep >= 0,
          ),
          Step(
            title: const Text('Pagamento', style: TextStyle(fontWeight: FontWeight.bold)),
            content: Column(
              children: [
                _PaymentTile(
                  label: 'PIX (Aprovação Imediata)',
                  icon: LucideIcons.zap,
                  isSelected: _paymentMethod == 'pix',
                  onTap: () => setState(() => _paymentMethod = 'pix'),
                  theme: theme,
                ),
                _PaymentTile(
                  label: 'Cartão de Crédito',
                  icon: LucideIcons.creditCard,
                  isSelected: _paymentMethod == 'card',
                  onTap: () => setState(() => _paymentMethod = 'card'),
                  theme: theme,
                ),
              ],
            ),
            isActive: _currentStep >= 1,
          ),
          Step(
            title: const Text('Resumo', style: TextStyle(fontWeight: FontWeight.bold)),
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...cartProvider.items.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(item.name, style: const TextStyle(fontSize: 12)),
                      Text(currencyFormat.format(item.price), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    ],
                  ),
                )),
                const Divider(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('TOTAL A PAGAR', style: TextStyle(fontWeight: FontWeight.w900)),
                    Text(currencyFormat.format(cartProvider.total), style: TextStyle(color: theme.primaryColor, fontSize: 18, fontWeight: FontWeight.w900)),
                  ],
                ),
              ],
            ),
            isActive: _currentStep >= 2,
          ),
        ],
      ),
    );
  }

  void _handleFinish() {
    context.read<CartProvider>().clear();
    context.go('/success');
  }
}

class _PaymentTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;
  final ThemeData theme;

  const _PaymentTile({required this.label, required this.icon, required this.isSelected, required this.onTap, required this.theme});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? theme.primaryColor.withOpacity(0.05) : theme.cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isSelected ? theme.primaryColor : theme.dividerColor.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? theme.primaryColor : Colors.grey),
            const SizedBox(width: 16),
            Text(label, style: TextStyle(fontWeight: FontWeight.bold, color: isSelected ? theme.primaryColor : null)),
            const Spacer(),
            if (isSelected) Icon(LucideIcons.checkCircle2, color: theme.primaryColor, size: 20),
          ],
        ),
      ),
    );
  }
}
