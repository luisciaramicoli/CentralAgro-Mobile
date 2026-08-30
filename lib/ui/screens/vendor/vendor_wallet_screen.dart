import 'package:flutter/material.dart';

class VendorWalletScreen extends StatelessWidget {
  const VendorWalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MINHA CARTEIRA')),
      body: const Center(child: Text('Financeiro do parceiro')),
    );
  }
}
