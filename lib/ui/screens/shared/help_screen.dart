import 'package:flutter/material.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AJUDA & SUPORTE')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: const [
          ExpansionTile(
            title: Text('Como funciona o monitoramento?'),
            children: [Padding(padding: EdgeInsets.all(16), child: Text('Utilizamos satélites Sentinel-2 para analisar a biomassa...'))],
          ),
          ExpansionTile(
            title: Text('Quais são as formas de pagamento?'),
            children: [Padding(padding: EdgeInsets.all(16), child: Text('Aceitamos cartões de crédito, PIX e boleto bancário.'))],
          ),
        ],
      ),
    );
  }
}
