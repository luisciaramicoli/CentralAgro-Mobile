import 'package:flutter/material.dart';

class VendorOrdersScreen extends StatelessWidget {
  const VendorOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PEDIDOS RECEBIDOS')),
      body: const Center(child: Text('Gestão de pedidos do parceiro')),
    );
  }
}
